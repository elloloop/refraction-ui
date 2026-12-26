import { VersionSelectorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const versionProps = [
  { name: 'versions', type: 'VersionOption[]', description: 'The versions, newest first: `{ value, label, isLatest? }`. The one with `isLatest` gets the badge.' },
  { name: 'value', type: 'string', description: 'The chosen version. A new one replaces the choice made in the field.' },
  { name: 'defaultValue', type: 'string', description: 'React only. The one chosen at first, for a field that keeps the choice itself. In Astro it is `value`.' },
  { name: 'onValueChange', type: '(value: string) => void', description: 'React only. Called with the version picked. In Astro the element sends a `change` event with `detail.value`.' },
  { name: 'placeholder', type: 'string', default: "'Select version...'", description: 'Shown while none is chosen.' },
  { name: 'latestLabel', type: 'string', default: "'Latest'", description: 'What the badge of the newest version says.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'The height and the text. The default is as high as an Input.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Dims the field and keeps its list closed.' },
  { name: 'aria-label', type: 'string', default: "'Version'", description: 'Names the field and its list for assistive technology.' },
  { name: 'aria-labelledby', type: 'string', description: 'The id of a visible label that names them instead.' },
  { name: 'aria-describedby', type: 'string', description: 'The id of a hint or an error message of the field.' },
  { name: 'aria-invalid', type: "boolean | 'true' | 'false'", description: 'Shows that the choice is wrong or missing, and tells assistive technology.' },
  { name: 'className', type: 'string', description: 'Classes of the element around it. Give it a width here. In Astro it is `class`.' },
]

const usageCode = `import { useState } from 'react'
import { VersionSelector } from '@refraction-ui/react'

const versions = [
  { value: '4.2', label: 'v4.2', isLatest: true },
  { value: '4.1', label: 'v4.1' },
  { value: '4.0', label: 'v4.0' },
]

export function ManualVersion() {
  const [version, setVersion] = useState('4.2')
  return <VersionSelector value={version} onValueChange={setVersion} versions={versions} />
}`

const astroCode = `---
import { VersionSelector } from '@refraction-ui/astro'

const versions = [
  { value: '4.2', label: 'v4.2', isLatest: true },
  { value: '4.1', label: 'v4.1' },
  { value: '4.0', label: 'v4.0' },
]
---

<VersionSelector id="manual-version" value="4.2" versions={versions} />

<script>
  document.getElementById('manual-version')?.addEventListener('change', (event) => {
    location.href = \`/manual/\${(event as CustomEvent).detail.value}/\`
  })
</script>`

const statesCode = `<VersionSelector size="sm" defaultValue="4.2" versions={versions} />
<VersionSelector size="lg" defaultValue="4.2" versions={versions} />
<VersionSelector disabled defaultValue="4.2" versions={versions} />

<VersionSelector aria-invalid aria-describedby="version-error" versions={versions} />
<p id="version-error">Choose the version you have installed.</p>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-version-selector-radius: 0px;
  --rfr-version-selector-height: 3rem;
  --rfr-version-selector-padding-x: 1rem;
  --rfr-version-selector-border: hsl(var(--foreground));
  --rfr-version-selector-shadow: none;
  --rfr-version-selector-badge-bg: hsl(var(--foreground));
  --rfr-version-selector-badge-fg: hsl(var(--background));
  --rfr-version-selector-badge-radius: 0px;

  /* The list looks like every other menu. */
  --rfr-menu-radius: 0px;
  --rfr-menu-border: hsl(var(--foreground));
  --rfr-menu-shadow: none;
}`

export default function VersionSelectorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Version Selector</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A list to pick the version of something from, with a badge on the newest.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Pick an older version. The arrow keys, Home and End move through the list, Enter picks and Escape closes it.
        </p>
        <VersionSelectorExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Nothing chosen</h2>
        <p className="text-sm text-muted-foreground">
          Without a value it shows the placeholder, for a choice people may leave open.
        </p>
        <VersionSelectorExamples section="placeholder" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes and states</h2>
        <p className="text-sm text-muted-foreground">
          Three heights, the same as those of an Input. With <code className={code}>aria-invalid</code> the outline and the
          ring say that a choice is wrong or missing.
        </p>
        <VersionSelectorExamples section="states" />
        <CodeBlock code={statesCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners and height of the field, its badge and its list are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">versionSelectorTokens</code> lists those of the field, and{' '}
          <code className="text-xs bg-muted px-1 rounded">menuTokens</code> those of every list.
        </p>
        <VersionSelectorExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={versionProps} />
      </section>
    </div>
  )
}
