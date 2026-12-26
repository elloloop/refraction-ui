import { ContentProtectionExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'
const protectionProps = [
  { name: 'enabled', type: 'boolean', default: 'true', description: 'Turns the protection on. The watermark shows either way.' },
  { name: 'disableCopy', type: 'boolean', default: 'true', description: 'Text inside cannot be selected, copied or cut.' },
  { name: 'disableContextMenu', type: 'boolean', default: 'true', description: 'The right button of the mouse opens no menu.' },
  { name: 'watermarkText', type: 'string', description: 'Text that is repeated all over the content, and hidden from screen readers.' },
  { name: 'children', type: 'ReactNode', description: 'Protected content.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]
const usageCode = `import { ContentProtection } from '@refraction-ui/react'

export function ReportPreview() {
  return (
    <ContentProtection watermarkText="Confidential">
      <p>Revenue grew by 12% in the third quarter.</p>
    </ContentProtection>
  )
}`
const astroUsageCode = `---
import { ContentProtection } from '@refraction-ui/astro'
---

<ContentProtection watermarkText="Confidential">
  <p>Revenue grew by 12% in the third quarter.</p>
</ContentProtection>`
const watermarkOnlyCode = `<ContentProtection enabled={false} watermarkText={\`\${user.email}, \${today}\`}>
  <Report />
</ContentProtection>`
const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-content-protection-watermark-fg: hsl(var(--primary));
  --rfr-content-protection-watermark-opacity: 0.14;
  --rfr-content-protection-watermark-font-size: 1.5rem;
  --rfr-content-protection-watermark-font-weight: 800;
}`
export default function ContentProtectionPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Content Protection</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A wrapper that lays a watermark over its content and blocks copying and the context menu. It discourages copying; whoever can read a page can still keep what it says.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Try to select this text, or to open the menu with the right button of your mouse.</p>
        <ContentProtectionExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4"><h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2><CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} /></section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Only the watermark</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">{'enabled={false}'}</code> the text can be selected and copied, and the
          watermark stays. The name of the reader and the date in it show where a picture of the page came from.
        </p>
        <ContentProtectionExamples section="watermark" />
        <CodeBlock code={watermarkOnlyCode} />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The color, opacity, size and weight of the watermark are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">contentProtectionTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>
      <section className="space-y-4"><h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2><PropsTable props={protectionProps} /></section>
    </div>
  )
}
