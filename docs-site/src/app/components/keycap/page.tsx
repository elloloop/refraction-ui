import { KeycapExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const keycapProps = [
  {
    name: 'legend',
    type: 'React.ReactNode',
    description:
      'What is printed on the key: a `<KeyLegend>`, or a string, which is shown as a `KeyLegend` with that `word` (so `"Alt"` prints ⌥ on macOS).',
  },
  {
    name: 'size',
    type: "'sm' | 'md' | 'lg'",
    default: "'md'",
    description: 'Visual size. Text is rem-based, so it follows the user’s font size.',
  },
  {
    name: 'pressed',
    type: 'boolean',
    default: 'false',
    description: 'The key is held down: its lip flattens and it moves down.',
  },
  {
    name: 'highlighted',
    type: 'boolean',
    default: 'false',
    description: 'Marks the key to press next with a ring and a tint.',
  },
  {
    name: 'minWidth',
    type: 'number | string',
    description: 'Minimum width. A number is pixels; a string is any CSS length (`"6rem"`).',
  },
  {
    name: 'semanticLabel',
    type: 'string',
    description:
      'Overrides what a screen reader hears. The printed legend is then hidden from assistive tech.',
  },
  {
    name: 'platform',
    type: "'apple' | 'other'",
    description:
      'Whose keyboard a string `legend` is printed for. The reader’s own when left out.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const keyLegendProps = [
  {
    name: 'word',
    type: 'string',
    description:
      'The key, as an id or a word: `Alt`, `Option`, `Mod` (⌘ on macOS, Ctrl elsewhere), `Shift`, `Enter`, `K`, `Fn`. Known keys print platform glyphs and names; other words print as written. It is also the spoken name.',
  },
  {
    name: 'icon',
    type: 'React.ReactNode',
    description: 'Your own drawing in place of the glyph or word. It is decorative: `word` still names the key.',
  },
  {
    name: 'side',
    type: "'left' | 'right'",
    description: 'Which of a pair of keys is meant. Printed as a word and spoken first ("Right Option").',
  },
  {
    name: 'show',
    type: "'glyph' | 'word' | 'both'",
    default: "'glyph'",
    description: 'Print the glyph (⌥), the word (Option) or both (⌥ Option). A key without a sign prints its word alone.',
  },
  {
    name: 'platform',
    type: "'apple' | 'other'",
    description:
      "Whose keyboard. The reader’s own when left out: the server writes the keys of `'other'`, and a Mac changes them when the page is ready. The older words `'mac'` and `'windows'` still work.",
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const usageCode = `import { Keycap, KeyLegend } from '@refraction-ui/react'

export function DictationHint({ held }: { held: boolean }) {
  return (
    <p>
      Hold{' '}
      <Keycap
        size="sm"
        pressed={held}
        legend={<KeyLegend word="Option" side="right" />}
      />{' '}
      to dictate.
    </p>
  )
}

// "Mod" is ⌘ on a Mac and Ctrl elsewhere.
export function SearchShortcut() {
  return (
    <span>
      <Keycap legend="Mod" /> <Keycap legend="K" />
    </span>
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-keycap-radius: 0.5rem;
  --rfr-keycap-lip-width: 3px;
  --rfr-keycap-bg: hsl(var(--foreground));
  --rfr-keycap-fg: hsl(var(--background));
  --rfr-keycap-border: hsl(var(--muted-foreground));
  --rfr-keycap-side-fg: hsl(var(--background));
}`

export default function KeycapPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Keycap</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A key as it is printed on a keyboard, with the signs of a Mac or the words of Windows. Use it to tell people
          which key to press or hold.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In instructions</h2>
        <p className="text-sm text-muted-foreground">
          A keycap sits on the line of the text around it. A screen reader hears &quot;Hold Right Option to
          dictate&quot;, never the sign.
        </p>
        <KeycapExamples section="inline" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keys on their own</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>legend</code> takes the name of a key or any word.{' '}
          <code className={code}>Mod</code> is ⌘ on a Mac and Ctrl elsewhere, and{' '}
          <code className={code}>minWidth</code> widens a key such as the space bar.
        </p>
        <KeycapExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>sm</code> for running text, <code className={code}>md</code> for
          shortcut lists, <code className={code}>lg</code> for setup screens.
        </p>
        <KeycapExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Pressed and highlighted</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>pressed</code> flattens the key and moves it down;{' '}
          <code className={code}>highlighted</code> adds a ring. Each changes the shape as well as the color.
        </p>
        <KeycapExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Hold to talk</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className={code}>pressed</code> from the real key. Hold Alt, or Option on a Mac, to see it go down.
        </p>
        <KeycapExamples section="hold" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Legends</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>KeyLegend</code> prints a glyph, a word or both, an optional{' '}
          <code className={code}>side</code>, or your own <code className={code}>icon</code>.{' '}
          <code className={code}>semanticLabel</code> on the keycap replaces the spoken name.
        </p>
        <KeycapExamples section="legends" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Platforms</h2>
        <p className="text-sm text-muted-foreground">
          The keys follow the computer they are read on. Give <code className={code}>platform</code> to show the keys of
          one platform to everybody.
        </p>
        <KeycapExamples section="platforms" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Rendered as <code className={code}>&lt;kbd&gt;</code>. The printed glyph is{' '}
            <code className={code}>aria-hidden</code>, and its name (&quot;Right Option&quot;) is read
            instead, so it works inside running text.
          </li>
          <li>
            A keycap describes a key and is not a control, so it takes no focus. Say that a key is
            held in an <code className={code}>aria-live</code> region of your own, as the hold example does.
          </li>
          <li>
            The key stops moving for people who ask for less motion.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The fill, the lip, the corners, the sizes and the look of each state are custom
          properties. Each one left out follows the theme;{' '}
          <code className={code}>keycapTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keycap props</h2>
        <PropsTable props={keycapProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">KeyLegend props</h2>
        <PropsTable props={keyLegendProps} />
      </section>
    </div>
  )
}
