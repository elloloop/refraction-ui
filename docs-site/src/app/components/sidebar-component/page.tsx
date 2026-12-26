import { SidebarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const sidebarProps = [
  { name: 'sections', type: 'SidebarSection[]', description: 'The links, in groups: `{ title?, items }`. An item is `{ label, href, icon?, roles?, children? }`. The `children` are items too; one level of them is drawn, behind a button.' },
  { name: 'currentPath', type: 'string', default: "'/'", description: 'The path of the page. Its link is marked, and so is the one it lies under: `/projects` stays marked on `/projects/12`.' },
  { name: 'collapsed', type: 'boolean', default: 'false', description: 'Icons only.' },
  { name: 'userRoles', type: 'string[]', description: 'The roles of whoever is signed in. An item with `roles` shows only for somebody who has one of them. It hides a link and protects nothing.' },
  { name: 'renderLink', type: '(props) => ReactElement', description: 'Draws a link in place of `<a>`, such as the one of your router. It gets all the props of the link, its content among them. React only.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes. `flex!` shows it on small screens too.' },
]

const usageCode = `import { Sidebar } from '@refraction-ui/react'
import { CalendarIcon, FolderIcon, HomeIcon, InboxIcon, PeopleIcon } from './icons'

const sections = [
  {
    items: [
      { label: 'Home', href: '/home', icon: <HomeIcon /> },
      { label: 'Inbox', href: '/inbox', icon: <InboxIcon /> },
      { label: 'Calendar', href: '/calendar', icon: <CalendarIcon /> },
    ],
  },
  {
    title: 'Workspace',
    items: [
      { label: 'Projects', href: '/projects', icon: <FolderIcon /> },
      { label: 'People', href: '/people', icon: <PeopleIcon />, roles: ['admin'] },
    ],
  },
]

export function AppSidebar({ path, roles }: { path: string; roles: string[] }) {
  return <Sidebar sections={sections} currentPath={path} userRoles={roles} />
}`

const astroUsageCode = `---
import { Sidebar } from '@refraction-ui/astro'

const sections = [
  {
    title: 'Getting started',
    items: [
      { label: 'Introduction', href: '/intro' },
      { label: 'Installation', href: '/install' },
    ],
  },
  {
    title: 'Components',
    items: [
      { label: 'Button', href: '/components/button' },
      { label: 'Input', href: '/components/input' },
      { label: 'Dialog', href: '/components/dialog' },
    ],
  },
]
---

<Sidebar sections={sections} currentPath={Astro.url.pathname} />`

const linkCode = `import Link from 'next/link'

<Sidebar sections={sections} currentPath={path} renderLink={(props) => <Link {...props} />} />`

const brandCode = `:root {
  --rfr-sidebar-width: 18rem;
  --rfr-sidebar-item-height: 2.5rem;
  --rfr-nav-radius: 9999px;
  --rfr-nav-bg-current: hsl(var(--primary));
  --rfr-nav-fg-current: hsl(var(--primary-foreground));
}`

export default function SidebarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Sidebar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The links of an app down its side, in groups, with the page you are on marked. It can shrink to its icons.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          A group may have a title, and the first one often needs none. Below 768 pixels the sidebar hides, as a phone has
          no room beside the page, but not in the drawer of an App Shell, a Sheet or a Dialog. These here show at every width.
        </p>
        <SidebarExamples section="basic" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Collapsed</h2>
        <p className="text-sm text-muted-foreground">
          Icons only. Each link still tells its name to a screen reader, and shows it under the pointer. An item without an
          icon shows its first letter.
        </p>
        <SidebarExamples section="collapsed" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Words alone</h2>
        <p className="text-sm text-muted-foreground">Leave out the icons, for the pages of a guide.</p>
        <SidebarExamples section="words" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Pages below a page</h2>
        <p className="text-sm text-muted-foreground">
          An item with <code className="text-xs bg-muted px-1 rounded">children</code> is a link with a button at its end that
          shows them. They show by themselves while the page is one of them.
        </p>
        <SidebarExamples section="nested" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With your router</h2>
        <p className="text-sm text-muted-foreground">
          Links are plain <code className="text-xs bg-muted px-1 rounded">{'<a>'}</code> elements.{' '}
          <code className="text-xs bg-muted px-1 rounded">renderLink</code> draws the link of your router with the same look.
        </p>
        <CodeBlock code={linkCode} language="tsx" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Sizes, colours and corners are custom properties. The ones that start with{' '}
          <code className="text-xs bg-muted px-1 rounded">--rfr-nav-</code> are shared with every other navigation. Each one left out follows
          the theme; <code className="text-xs bg-muted px-1 rounded">sidebarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={sidebarProps} />
      </section>
    </div>
  )
}
