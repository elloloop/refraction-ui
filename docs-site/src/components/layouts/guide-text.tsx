import { Fragment, type ReactNode } from 'react'
import Link from 'next/link'
import { lexer, type Token, type Tokens } from 'marked'
import { componentLink, guideOf, hrefOf } from '@/app/layouts/guides'
import { CodeBlock } from '../code-block'
import { Icon } from '../icons'

export interface GuideSection {
  id: string
  heading: string
  tokens: Token[]
}

/** Where an inline name stands, which decides what it is a link to. */
interface Place {
  guide: string
  heading: string
}

const INSTEAD = 'Use something else when'

export const anchorOf = (text: string) =>
  text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')

/** The text of a guide under each of its headings. */
export function sectionsOf(text: string): GuideSection[] {
  const sections: GuideSection[] = []
  for (const token of lexer(text)) {
    if (token.type === 'heading' && token.depth === 2) {
      sections.push({ id: anchorOf(token.text), heading: token.text, tokens: [] })
    } else {
      sections.at(-1)?.tokens.push(token)
    }
  }
  return sections
}

const codeClass = 'rounded-[4px] bg-muted px-1 py-0.5 text-[0.8125em] text-foreground [overflow-wrap:anywhere]'
const linkClass =
  'rounded-[4px] underline decoration-border decoration-1 underline-offset-[3px] transition-colors hover:decoration-current'

/**
 * A guide calls another guide and a component by its id. Some ids are a word of
 * the code as well, such as `actions`, and stay code.
 */
function targetOf(name: string, { guide: here, heading }: Place) {
  const guide = guideOf(name)
  const component = componentLink(name)
  const isGuide = guide && guide.id !== here && (heading === INSTEAD || (!component && (guide.kind === 'layout' || name.includes('-'))))
  if (isGuide) return { name: guide.title, href: hrefOf(guide), isGuide }
  return component && { ...component, isGuide: false }
}

function Code({ name, place }: { name: string; place: Place }) {
  const target = targetOf(name, place)
  if (!target) return <code className={codeClass}>{name}</code>
  if (target.isGuide) {
    return (
      <Link href={target.href} prefetch={false} className={`${linkClass} font-medium text-foreground`}>
        {target.name}
      </Link>
    )
  }
  return (
    <Link href={target.href} prefetch={false} className={linkClass}>
      <code className={codeClass}>{name}</code>
    </Link>
  )
}

/** Marked escapes a text for HTML. React does that itself, so it gets the text as it is written. */
function Words({ tokens, place }: { tokens: Token[]; place: Place }): ReactNode {
  return tokens.map((token, i) => {
    switch (token.type) {
      case 'text':
        return <Fragment key={i}>{'tokens' in token && token.tokens ? <Words tokens={token.tokens} place={place} /> : token.raw}</Fragment>
      case 'escape':
        return <Fragment key={i}>{token.raw.slice(1)}</Fragment>
      case 'codespan':
        return <Code key={i} name={token.raw.replace(/^`+ ?| ?`+$/g, '')} place={place} />
      case 'strong':
        return (
          <strong key={i} className="font-semibold">
            <Words tokens={token.tokens ?? []} place={place} />
          </strong>
        )
      case 'em':
        return (
          <em key={i}>
            <Words tokens={token.tokens ?? []} place={place} />
          </em>
        )
      case 'link':
        return (
          <a key={i} href={token.href} className={`${linkClass} text-primary-text`}>
            <Words tokens={token.tokens ?? []} place={place} />
          </a>
        )
      default:
        throw new Error(`The guide ${place.guide} has ${token.type} in its text, which the site does not draw: ${token.raw}`)
    }
  })
}

function Table({ token, place }: { token: Tokens.Table; place: Place }) {
  const cell = 'px-4 py-3 text-left align-top font-normal max-md:block max-md:p-0'
  return (
    <div className="overflow-x-auto rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      {/* On a phone each row is a block of its own, as the columns do not fit. */}
      <table className="w-full text-sm leading-relaxed max-md:block">
        <thead className="border-b border-border max-md:sr-only">
          <tr>
            {token.header.map(({ tokens, align }, i) => (
              <th key={i} scope="col" align={align ?? undefined} className="px-4 py-2.5 text-left text-xs font-medium text-muted-foreground">
                <Words tokens={tokens} place={place} />
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y divide-border max-md:block">
          {token.rows.map(([first, ...rest], i) => (
            <tr key={i} className="max-md:block max-md:space-y-2 max-md:px-4 max-md:py-3.5">
              <th scope="row" className={`${cell} max-md:font-medium`}>
                <Words tokens={first.tokens} place={place} />
              </th>
              {rest.map(({ tokens }, column) => (
                <td key={column} className={`${cell} ${tokens.length ? '' : 'max-md:hidden'}`}>
                  <span className="block text-xs text-muted-foreground md:hidden">
                    <Words tokens={token.header[column + 1].tokens} place={place} />
                  </span>
                  <Words tokens={tokens} place={place} />
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

/** The inline tokens before and after the first place where a text has the mark. */
function splitAt(tokens: Token[], mark: string): [Token[], Token[]] | undefined {
  const at = tokens.findIndex((token) => token.type === 'text' && token.raw.includes(mark))
  if (at < 0) return undefined
  const [before, ...after] = tokens[at].raw.split(mark)
  const text = (raw: string): Token[] => (raw ? [{ type: 'text', raw, text: raw }] : [])
  return [
    [...tokens.slice(0, at), ...text(before)],
    [...text(after.join(mark)), ...tokens.slice(at + 1)],
  ]
}

/** What an item says is wrong and right, when it is written as "wrong → right" or "Wrong: … Right: …". */
function pairOf({ tokens }: Tokens.ListItem): [Token[], Token[]] | undefined {
  const [line, ...more] = tokens
  // `Token` also stands for the tokens of extensions, so its `type` does not tell one from another.
  const parts = line?.type === 'text' ? (line as Tokens.Text).tokens : undefined
  if (more.length || !parts) return undefined
  const [first, ...rest] = parts
  if (first?.type === 'text' && first.raw.startsWith('Wrong: ')) {
    const raw = first.raw.slice('Wrong: '.length)
    return splitAt([{ ...first, raw, text: raw } as Token, ...rest], ' Right: ')
  }
  return splitAt(parts, ' → ')
}

function Side({ right, children }: { right?: boolean; children: ReactNode }) {
  return (
    <div className={`flex gap-2.5 ${right ? 'text-foreground' : 'text-muted-foreground'}`}>
      <span className={`flex h-[1.6em] shrink-0 items-center ${right ? 'text-success-text' : 'text-destructive-text'}`}>
        <Icon name={right ? 'check' : 'close'} width={15} height={15} />
      </span>
      <p className="min-w-0">
        <span className="sr-only">{right ? 'Right: ' : 'Wrong: '}</span>
        {children}
      </p>
    </div>
  )
}

function Pairs({ pairs, place }: { pairs: [Token[], Token[]][]; place: Place }) {
  return (
    <ul className="divide-y divide-border border-y border-border">
      {pairs.map(([wrong, right], i) => (
        <li key={i} className="grid gap-x-8 gap-y-1.5 py-3.5 md:grid-cols-2">
          <Side>
            <Words tokens={wrong} place={place} />
          </Side>
          <Side right>
            <Words tokens={right} place={place} />
          </Side>
        </li>
      ))}
    </ul>
  )
}

function Items({ token, place }: { token: Tokens.List; place: Place }) {
  const List = token.ordered ? 'ol' : 'ul'
  return (
    <List
      start={token.ordered && token.start !== 1 && token.start !== '' ? token.start : undefined}
      className={`space-y-2 pl-5 marker:text-muted-foreground ${token.ordered ? 'list-decimal marker:tabular-nums' : 'list-disc'}`}
    >
      {token.items.map((item, i) => (
        <li key={i} className="space-y-2 pl-1">
          <Blocks tokens={item.tokens} place={place} />
        </li>
      ))}
    </List>
  )
}

/** Its pairs of wrong and right stand beside each other, and what is no pair stays a list. */
function List({ token, place }: { token: Tokens.List; place: Place }) {
  const parts: ({ pairs: [Token[], Token[]][] } | { items: Tokens.ListItem[] })[] = []
  for (const item of token.items) {
    const pair = pairOf(item)
    const last = parts.at(-1)
    if (pair) {
      if (last && 'pairs' in last) last.pairs.push(pair)
      else parts.push({ pairs: [pair] })
    } else if (last && 'items' in last) last.items.push(item)
    else parts.push({ items: [item] })
  }
  return parts.map((part, i) =>
    'pairs' in part ? (
      <Pairs key={i} pairs={part.pairs} place={place} />
    ) : (
      <Items key={i} token={parts.length > 1 ? { ...token, items: part.items } : token} place={place} />
    ),
  )
}

function Blocks({ tokens, place }: { tokens: Token[]; place: Place }): ReactNode {
  return tokens.map((token, i) => {
    switch (token.type) {
      case 'space':
        return null
      case 'text':
        return <Words key={i} tokens={[token]} place={place} />
      case 'paragraph':
        return (
          <p key={i} className="text-pretty">
            <Words tokens={token.tokens ?? []} place={place} />
          </p>
        )
      case 'list':
        return <List key={i} token={token as Tokens.List} place={place} />
      case 'table':
        return <Table key={i} token={token as Tokens.Table} place={place} />
      case 'code':
        return <CodeBlock key={i} code={token.text} language={token.lang || 'text'} />
      case 'heading':
        return (
          <h3 key={i} className="pt-2 text-base font-semibold text-foreground">
            <Words tokens={token.tokens ?? []} place={place} />
          </h3>
        )
      default:
        throw new Error(`The guide ${place.guide} has ${token.type}, which the site does not draw: ${token.raw}`)
    }
  })
}

const wide = new Set(['table', 'code'])
const isWide = ({ tokens }: GuideSection) => tokens.some(({ type }) => wide.has(type))

function Section({ section, guide }: { section: GuideSection; guide: string }) {
  const { id, heading, tokens } = section
  return (
    <section aria-labelledby={id} className="min-w-0">
      <h2 id={id} className="mb-4 scroll-mt-6 text-xl font-semibold tracking-tight text-foreground">
        {heading}
      </h2>
      <div className="space-y-4 text-[0.9375rem] leading-relaxed text-foreground">
        <Blocks tokens={tokens} place={{ guide, heading }} />
      </div>
    </section>
  )
}

/** The text of a guide. When to use a layout and when not to stand beside each other. */
export function GuideText({ guide, text }: { guide: string; text: string }) {
  const sections = sectionsOf(text)
  const beside = sections[1]?.heading === INSTEAD && !sections.slice(0, 2).some(isWide)
  const rest = beside ? sections.slice(2) : sections
  return (
    <div className="@container space-y-12">
      {beside && (
        <div className="grid gap-x-12 gap-y-10 @min-[46rem]:grid-cols-2">
          {sections.slice(0, 2).map((section) => (
            <Section key={section.id} section={section} guide={guide} />
          ))}
        </div>
      )}
      {rest.map((section) => (
        <Section key={section.id} section={section} guide={guide} />
      ))}
    </div>
  )
}
