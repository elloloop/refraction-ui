import { HighlightTextExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const highlightTextProps = [
  {
    name: 'text',
    type: 'string',
    description: 'The whole text. It is shown as it is; the matches are only marked.',
  },
  {
    name: 'query',
    type: 'string | readonly string[]',
    description:
      'What to look for: one phrase, or a list of words that are each marked on their own. Spaces around a word and empty words do not count.',
  },
  {
    name: 'ranges',
    type: 'readonly HighlightRange[]',
    description:
      'Places to mark besides those of `query`, as `{ start, end }`. They count like `text.slice(start, end)`.',
  },
  {
    name: 'caseSensitive',
    type: 'boolean',
    default: 'false',
    description: 'Treat “C” and “c” as different letters.',
  },
  {
    name: 'diacriticSensitive',
    type: 'boolean',
    default: 'false',
    description: 'Treat “e” and “é” as different letters.',
  },
  {
    name: 'wholeWord',
    type: 'boolean',
    default: 'false',
    description:
      'Mark whole words only: no letter, number or `_` right before or after the match.',
  },
  {
    name: 'markClassName',
    type: 'string',
    description: 'Classes for every match, a `<mark>` element.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the `<span>` around the text.',
  },
]

const usageCode = `import { HighlightText, splitHighlightQuery } from '@refraction-ui/react'

export function SearchResult({ title, input }: { title: string; input: string }) {
  // One phrase: query="new file". Every word on its own: split the input.
  return <HighlightText text={title} query={splitHighlightQuery(input)} />
}`

const headlessCode = `import { getHighlightSegments } from '@refraction-ui/react'

getHighlightSegments('Crème brûlée', { query: 'creme' })
// [
//   { text: 'Crème', highlighted: true, start: 0, end: 5 },
//   { text: ' brûlée', highlighted: false, start: 5, end: 12 },
// ]`

const brandCode = `/* On :root for every match, or on any element around the text. */
:root {
  --rfr-highlight-text-bg: hsl(var(--warning) / 0.35);
  --rfr-highlight-text-fg: hsl(var(--foreground));
  --rfr-highlight-text-radius: 0.25em;
}`

export default function HighlightTextPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Highlight Text</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Marks the words someone searched for inside a text, so every result shows why it was found. “creme” finds
          “Crème” too.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Search</h2>
        <p className="text-sm text-muted-foreground">
          Type a few words. Each one is marked wherever it is found, and matches that touch become one.
        </p>
        <HighlightTextExamples section="search" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Capitals and accents</h2>
        <p className="text-sm text-muted-foreground">
          Neither makes a difference until you say so with{' '}
          <code className={code}>diacriticSensitive</code> or <code className={code}>caseSensitive</code>.
        </p>
        <HighlightTextExamples section="diacritics" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Whole words</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>wholeWord</code> skips matches inside a longer word. Leave it off for Chinese,
          Japanese and Thai, which put no spaces between words.
        </p>
        <HighlightTextExamples section="whole-word" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own matches</h2>
        <p className="text-sm text-muted-foreground">
          If your search already knows which letters it found, pass them as{' '}
          <code className={code}>ranges</code>. An emoji or an accented letter is never cut in half.
        </p>
        <HighlightTextExamples section="ranges" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without the component</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>getHighlightSegments</code> gives you the pieces of the text, to put in markup of
          your own.
        </p>
        <CodeBlock frameworks={{ react: headlessCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Matches take the <code className={code}>--warning</code> and{' '}
          <code className={code}>--warning-foreground</code> colours of your theme, so they also show on the
          highlighted row of a menu. Set the custom properties for another look, such as this quieter tint;{' '}
          <code className={code}>highlightTextTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Matches are bolder as well as coloured, so they show without colour too.
          </li>
          <li>
            Each match is a <code className={code}>&lt;mark&gt;</code>. Many screen readers read it like any other
            text, so also say how many results there are, next to the search field.
          </li>
          <li>
            The text itself never changes: it is read, selected and copied as one.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={highlightTextProps} />
      </section>
    </div>
  )
}
