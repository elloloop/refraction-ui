import { BottomNavExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const bottomNavProps = [
  {
    name: 'tabs',
    type: 'BottomNavTab[]',
    default: '[]',
    description:
      'The tabs, as `{ label, href, icon, activeIcon, count, countLabel }`. All but the first two may be left out. `activeIcon` is drawn instead of `icon` while its tab is current; `count` is a badge on the icon, none at zero and "99+" above 99; `countLabel(count, display)` is how a screen reader says it, "3 unread" by default.',
  },
  {
    name: 'currentPath',
    type: 'string',
    description: 'The path of the page. Its tab is current, and stays so on the pages below it: `/search` is current on `/search/recent`. Without it no tab is current.',
  },
  {
    name: 'position',
    type: "'fixed' | 'static'",
    default: "'fixed'",
    description:
      'Fixed to the end of the screen in windows narrower than 768 pixels, or in its place on the page in every window, for a layout that gives the bar a row of its own. In the phone bar of an `AppShell` the shell places it.',
  },
  {
    name: 'isHeader',
    type: 'boolean',
    default: 'false',
    description: 'Whether the bar is a header: fixed to the start of the screen, with its line below.',
  },
  {
    name: 'showLabels',
    type: 'boolean',
    default: 'true',
    description: 'Whether the names are drawn below the icons. A screen reader says them all the same, and a tab without an icon keeps its name.',
  },
  {
    name: 'renderLink',
    type: '(props) => ReactElement',
    description: "React only. Draws a tab as your router's link: give the link all the props it is called with.",
  },
  {
    name: 'className',
    type: 'string',
    description: 'Added to the classes of the bar. It is `class` in Astro.',
  },
]

const usageCode = `import { BottomNav } from '@refraction-ui/react'
import { Home, Search, User } from 'lucide-react'

const tabs = [
  { label: 'Home', href: '/', icon: <Home /> },
  { label: 'Search', href: '/search', icon: <Search /> },
  { label: 'Profile', href: '/profile', icon: <User /> },
]

// pathname comes from your router.
export function Tabs({ pathname }: { pathname: string }) {
  return <BottomNav tabs={tabs} currentPath={pathname} />
}`

const astroUsageCode = `---
import { BottomNav } from '@refraction-ui/astro'
import Home from '../icons/Home.astro'
import Search from '../icons/Search.astro'
import User from '../icons/User.astro'

const tabs = [
  { label: 'Home', href: '/', icon: Home },
  { label: 'Search', href: '/search', icon: Search },
  { label: 'Profile', href: '/profile', icon: User },
]
---

<BottomNav tabs={tabs} currentPath={Astro.url.pathname} />`

const linkCode = `import Link from 'next/link'

<BottomNav
  tabs={[...tabs, { label: 'Inbox', href: '/inbox', icon: <Inbox />, count: unread }]}
  currentPath={pathname}
  renderLink={(props) => <Link {...props} />}
/>`

const brandCode = `:root {
  --rfr-bottom-nav-bg: hsl(var(--card));
  --rfr-bottom-nav-tab-height: 3.5rem;
  --rfr-nav-bg-current: transparent;
  --rfr-nav-fg-current: hsl(var(--primary));
}`

export default function BottomNavPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Bottom Nav</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The main places of an app, in a bar at the bottom of a phone where a thumb reaches them.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On a phone</h2>
        <p className="text-sm text-muted-foreground">
          Choose a tab. In your app the bar is fixed to the bottom of the screen, and hidden on screens 768 pixels wide
          or more.
        </p>
        <BottomNavExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The bar covers the end of the page. Give the page room for it at the bottom, such as{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">pb-20 md:pb-0</code>.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A count, and your router</h2>
        <p className="text-sm text-muted-foreground">
          A tab with a <code className="text-xs bg-muted px-1 rounded-sm">count</code> shows it on its icon, and a screen
          reader says it with the name. The tabs are plain links; in React,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">renderLink</code> draws them as the links of your router, so that
          the page is not loaded anew.
        </p>
        <CodeBlock code={linkCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colours, sizes and tabs of the bar are custom properties. The ones that start with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-nav-</code> are shared with every other navigation. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">bottomNavTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={bottomNavProps} />
      </section>
    </div>
  )
}
