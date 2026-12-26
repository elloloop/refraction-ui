import { TabsExample, VerticalTabsExample } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const tabsProps = [
  { name: 'value', type: 'string', description: 'The chosen tab, when you hold it yourself.' },
  { name: 'defaultValue', type: 'string', default: "''", description: 'The tab that is chosen at first. Left out, no panel shows until one is.' },
  { name: 'onValueChange', type: '(value: string) => void', description: 'Called with the `value` of the tab that was chosen. In Astro the element sends a `change` event with it in `detail.value`.' },
  { name: 'orientation', type: "'horizontal' | 'vertical'", default: "'horizontal'", description: 'Whether the tabs stand side by side or under each other. A vertical list goes beside its panels with your own layout on the root, such as `className="flex gap-6"`. In Astro give `TabsList` the same orientation.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes on the element around the list and its panels.' },
]

const subComponents = [
  { name: 'TabsList', type: 'HTMLAttributes<HTMLDivElement>', description: 'Holds the tabs. Where they do not fit it scrolls.' },
  { name: 'TabsTrigger', type: 'ButtonHTMLAttributes & { value: string }', description: 'One tab. Its `value` is that of the panel it opens; `disabled` leaves it out.' },
  { name: 'TabsContent', type: 'HTMLAttributes<HTMLDivElement> & { value: string }', description: 'The panel of the tab with the same `value`. In React only the chosen one is in the page, in Astro the others are hidden.' },
]

const usageCode = `import { Tabs, TabsList, TabsTrigger, TabsContent } from '@refraction-ui/react'

export function Settings() {
  return (
    <Tabs defaultValue="account">
      <TabsList>
        <TabsTrigger value="account">Account</TabsTrigger>
        <TabsTrigger value="notifications">Notifications</TabsTrigger>
        <TabsTrigger value="billing">Billing</TabsTrigger>
      </TabsList>
      <TabsContent value="account" className="mt-6">
        Your name and how to reach you.
      </TabsContent>
      <TabsContent value="notifications" className="mt-6">
        Choose what you want to hear about.
      </TabsContent>
      <TabsContent value="billing" className="mt-6">
        Your plan and how you pay for it.
      </TabsContent>
    </Tabs>
  )
}`

const astroCode = `---
import { Tabs, TabsList, TabsTrigger, TabsContent } from '@refraction-ui/astro'
---

<Tabs defaultValue="account">
  <TabsList>
    <TabsTrigger value="account">Account</TabsTrigger>
    <TabsTrigger value="notifications">Notifications</TabsTrigger>
    <TabsTrigger value="billing">Billing</TabsTrigger>
  </TabsList>
  <TabsContent value="account" class="mt-6">
    Your name and how to reach you.
  </TabsContent>
  <TabsContent value="notifications" class="mt-6">
    Choose what you want to hear about.
  </TabsContent>
  <TabsContent value="billing" class="mt-6">
    Your plan and how you pay for it.
  </TabsContent>
</Tabs>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-tabs-bg: transparent;
  --rfr-tabs-radius: 0px;
  --rfr-tabs-padding-x: 0px;
  --rfr-tabs-padding-y: 0px;
  --rfr-tabs-gap: 1.5rem;
  --rfr-tabs-shadow: inset 0 -1px hsl(var(--border));
  --rfr-tabs-trigger-padding-x: 0px;
  --rfr-tabs-trigger-border-width: 0px;
  --rfr-tabs-trigger-bg-active: transparent;
  --rfr-tabs-trigger-shadow-active: inset 0 -2px hsl(var(--primary));
  --rfr-tabs-content-gap: 1rem;
}`

export default function TabsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
          <span className="inline-flex items-center rounded-md bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Compound</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Tabs</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Several panels in the place of one, with a tab for each. The arrow keys, Home and End go from tab to tab.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Settings</h2>
        <p className="text-sm text-muted-foreground">The parts of a settings page: who you are, what you hear about and how you pay.</p>
        <TabsExample />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Vertical</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">orientation=&quot;vertical&quot;</code> the tabs
          stand under each other, and the up and down keys move between them. A disabled tab is passed over.
        </p>
        <VerticalTabsExample />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner and size of the tabs is a custom property: here they are underlined. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">tabsTokens</code> lists them all. The chosen tab is lighter than
          its track in light and in dark mode, until you give it a colour. The gap between tabs and panel is none unless you set it here, or
          give the panel a margin class, which goes before it.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Tabs props</h2>
        <PropsTable props={tabsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The parts</h2>
        <PropsTable props={subComponents} />
      </section>
    </div>
  )
}
