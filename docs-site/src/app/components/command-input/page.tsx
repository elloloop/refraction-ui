import Link from 'next/link'
import { CommandInputExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'
const partHeading = 'pt-2 text-base font-semibold tracking-tight text-foreground'

const commandInputProps = [
  {
    name: 'value',
    type: 'string',
    default: "''",
    description: 'The text in the field. Keep it in `onChange`.',
  },
  {
    name: 'onChange',
    type: '(value: string) => void',
    description: 'Called with the text whenever it changes.',
  },
  {
    name: 'triggers',
    type: 'Trigger[]',
    default: '[]',
    description:
      'The characters to look for at the start of a word, such as `[{ char: "@" }]`. With a `pattern`, a RegExp, only words that match it count.',
  },
  {
    name: 'popoverWidth',
    type: 'number',
    description:
      'How wide your popover is, in pixels. With it, `position.left` keeps the popover inside the window, and right to left it ends at the caret.',
  },
  {
    name: 'renderPopover',
    type: '({ isOpen, trigger, search, position, replace, close }) => ReactNode',
    description: 'Draws the list. It is called with what the table below says, also while there is nothing to show.',
  },
  {
    name: 'onCommandCommit',
    type: '(trigger: string, search: string) => void',
    description:
      'Enter was pressed in a word that starts with a trigger, and nothing else took the key. The word stays in the text.',
  },
  {
    name: 'onCommandCancel',
    type: '() => void',
    description: 'Such a word was given up: with Escape, or by a press or the focus going elsewhere.',
  },
  {
    name: 'placeholder',
    type: 'string',
    description: 'Shown while the field is empty.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Dims the field, and takes neither the focus nor text.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the box around the field. The ref and every other prop, such as `aria-label`, go to the field.',
  },
]

const popoverProps = [
  { name: 'isOpen', type: 'boolean', description: 'Whether the caret is in a word that starts with a trigger.' },
  { name: 'trigger', type: 'string', description: 'The character it starts with.' },
  { name: 'search', type: 'string', description: 'What stands between it and the caret.' },
  {
    name: 'position',
    type: '{ top: number; left: number }',
    description:
      'The place just below the line of the caret in pixels, from the top left of the box around the field. With `popoverWidth`, `left` keeps a list of that width inside the window, and `top` puts it above the line where there is no room below.',
  },
  {
    name: 'replace',
    type: '(text: string) => void',
    description: 'Puts text in place of the trigger and its word, with the caret after it, and closes the list.',
  },
  { name: 'close', type: '() => void', description: 'Closes the list and leaves the text as it is.' },
]

const usageCode = `import { useState } from 'react'
import { StandaloneCommandInput } from '@refraction-ui/react'
import { NameList } from './name-list'

const people = ['Ada', 'Alan', 'Grace', 'Katherine']

export function CommentField() {
  const [comment, setComment] = useState('')

  return (
    <StandaloneCommandInput
      aria-label="Comment"
      placeholder="Write a comment…"
      value={comment}
      onChange={setComment}
      triggers={[{ char: '@' }]}
      popoverWidth={224}
      renderPopover={({ isOpen, search, position, replace }) => {
        const names = people.filter((name) => name.toLowerCase().startsWith(search.toLowerCase()))
        if (!isOpen || names.length === 0) return null
        return (
          <NameList names={names} style={position} onPick={(name) => replace(\`@\${name} \`)} />
        )
      }}
    />
  )
}`

const listCode = `import { useEffect, useState } from 'react'
import { menuContentVariants, menuItemVariants } from '@refraction-ui/react'

interface NameListProps {
  names: string[]
  style: { top: number; left: number }
  onPick: (name: string) => void
}

export function NameList({ names, style, onPick }: NameListProps) {
  const [chosen, setChosen] = useState('')
  const active = Math.max(names.indexOf(chosen), 0)

  // The caret stays in the text, so the list takes its keys from the page.
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'ArrowDown') setChosen(names[(active + 1) % names.length])
      else if (event.key === 'ArrowUp') setChosen(names[(active + names.length - 1) % names.length])
      else if (event.key === 'Enter') onPick(names[active])
      else return
      event.preventDefault()
      event.stopPropagation()
    }
    document.addEventListener('keydown', onKeyDown, true)
    return () => document.removeEventListener('keydown', onKeyDown, true)
  })

  return (
    <div
      role="listbox"
      aria-label="People"
      className={menuContentVariants({ className: 'absolute z-10 mt-1 w-48' })}
      style={style}
      onMouseDown={(event) => event.preventDefault()}
    >
      {names.map((name, index) => (
        <div
          key={name}
          role="option"
          aria-selected={index === active}
          data-highlighted={index === active ? '' : undefined}
          className={menuItemVariants()}
          onClick={() => onPick(name)}
        >
          {name}
        </div>
      ))}
    </div>
  )
}`

const astroCode = `---
import { StandaloneCommandInput } from '@refraction-ui/astro'
---

<!-- The field alone. Finding the word and listing what fits is up to your script. -->
<StandaloneCommandInput aria-label="Comment" placeholder="Write a comment…" />`

const brandCode = `:root {
  --rfr-command-input-radius: 0;
  --rfr-command-input-height: 3rem;
  --rfr-command-input-padding-x: 1rem;
  --rfr-command-input-border: hsl(var(--foreground));
  --rfr-command-input-shadow: none;
}`

export default function CommandInputPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Command Input</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A text field that notices words starting with a character you choose, such as{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">@</code> or{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">/</code>, and lets you list what fits
          right under the caret: people to mention, commands to run.
        </p>
      </div>

      <section className="space-y-4">
        <CommandInputExamples section="mentions" />
        <p className="text-sm text-muted-foreground">
          The arrow keys move through the names, Enter puts one in and Esc puts the list away.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          It is exported as <code className={code}>StandaloneCommandInput</code>:{' '}
          <code className={code}>CommandInput</code> is the search field of the{' '}
          <Link href="/components/command" className="text-primary underline underline-offset-4">
            command palette
          </Link>
          .
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The list</h2>
        <p className="text-sm text-muted-foreground">
          The field finds the word and the place; the list is yours, in React only. This one has the look every menu
          has, works from the keyboard and leaves the caret where it is.
        </p>
        <CodeBlock frameworks={{ react: listCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">More than one trigger</h2>
        <p className="text-sm text-muted-foreground">
          Give as many <code className={code}>triggers</code> as you need;{' '}
          <code className={code}>renderPopover</code> is told which one it is about.
        </p>
        <CommandInputExamples section="commands" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The field looks like every other one. Colours, corners and sizes are custom properties, and each one left out
          follows the theme; <code className={code}>commandInputTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className={partHeading}>StandaloneCommandInput</h3>
        <PropsTable props={commandInputProps} />
        <p className="text-sm text-muted-foreground">
          In Astro it takes <code className={code}>placeholder</code>, <code className={code}>class</code> and the
          attributes of a <code className={code}>div</code>.
        </p>
        <h3 className={partHeading}>What renderPopover is given</h3>
        <PropsTable props={popoverProps} />
      </section>
    </div>
  )
}
