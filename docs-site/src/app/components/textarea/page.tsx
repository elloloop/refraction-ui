import { TextareaExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const textareaProps = [
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Text size and the least height. On a touch screen the text is never under 16px, or a phone would zoom in; `--input-touch-font-size` sets another least size.' },
  { name: 'rows', type: 'number', description: 'Rows shown to begin with.' },
  { name: 'maxRows', type: 'number', description: 'Grows with the text up to this many rows, then scrolls. A browser without `field-sizing` keeps `rows` and scrolls from there.' },
  { name: 'aria-invalid', type: 'boolean', description: 'Marks the text area as invalid and colours its outline and focus ring.' },
  { name: 'required', type: 'boolean', default: 'false', description: 'The form is not sent while it is empty.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'The text can be selected and copied, not changed. The field is filled like a quiet surface and stays as easy to read, which tells it from a disabled one. In Astro it is `readonly`.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Cannot be focused or changed, and is left out of the form.' },
  { name: 'className', type: 'string', description: 'More classes for the text area. Every other attribute of a native `<textarea>` passes through too.' },
]

const usageCode = `import { Textarea } from '@refraction-ui/react'

export function ReleaseNotes() {
  return (
    <div className="space-y-1.5">
      <label htmlFor="notes" className="text-sm font-medium">Release notes</label>
      <Textarea id="notes" name="notes" rows={4} maxRows={10} placeholder="What is new?" />
    </div>
  )
}`

const astroCode = `---
import { Textarea } from '@refraction-ui/astro'
---

<label for="notes" class="text-sm font-medium">Release notes</label>
<Textarea id="notes" name="notes" rows={4} maxRows={10} placeholder="What is new?" />`

const brandCode = `/* Once for the whole app, or on any element around some text areas. */
:root {
  --rfr-textarea-bg: hsl(var(--muted));
  --rfr-textarea-border: transparent;
  --rfr-textarea-border-hover: hsl(var(--foreground));
  --rfr-textarea-radius: 1.25rem;
  --rfr-textarea-padding-x: 1.25rem;
  --rfr-textarea-padding-y: 0.875rem;
  --rfr-textarea-height: 7rem;
  --rfr-textarea-shadow: none;
}`

export default function TextareaPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Textarea</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A field for text of more than one line: a message, a note, a description. It can grow with
          what is typed.
        </p>
      </div>

      {/* Live Example — first */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Drag the corner to make it taller. Give every text area a label, and put help under it.
        </p>
        <TextareaExamples section="main" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Code */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      {/* Growing */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Grows with the text</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">maxRows</code> lets it grow row by row and scroll after the last.
        </p>
        <TextareaExamples section="grow" />
      </section>

      {/* Sizes */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">Small for dense panels, large for a page about one thing.</p>
        <TextareaExamples section="sizes" />
      </section>

      {/* States */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">Say what is wrong in words under an invalid field: the colour alone does not reach everyone.</p>
        <TextareaExamples section="states" />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, room, height, type and shadow are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">textareaTokens</code> lists them all.
        </p>
        <TextareaExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={textareaProps} />
      </section>
    </div>
  )
}
