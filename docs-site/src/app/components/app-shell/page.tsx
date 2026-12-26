import { AppShellExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const appShellProps = [
  {
    name: 'config',
    type: 'AppShellConfig',
    description:
      'Widths of the sidebar, height of the header, the side the sidebar stands on, the widths of the window at which the layout changes, and whether a phone has a bar at the bottom. In Astro each of them is a prop too.',
  },
  {
    name: 'sidebarOpen',
    type: 'boolean',
    description: 'Whether the drawer is open on a phone. Without it the shell keeps the state. React only.',
  },
  { name: 'onSidebarOpenChange', type: '(open: boolean) => void', description: 'Called when the drawer is to open or close. React only.' },
  {
    name: 'sidebarCollapsed',
    type: 'boolean',
    description: 'Whether the sidebar beside the page is narrowed to icons. Without it the shell keeps the state. React only.',
  },
  {
    name: 'onSidebarCollapsedChange',
    type: '(collapsed: boolean) => void',
    description: 'Called when the sidebar is to be narrowed or widened, so that you can remember it. A tablet that narrows it by itself does not call it. React only.',
  },
  { name: 'rightSidebarOpen', type: 'boolean', description: 'The same as `sidebarOpen` for the second sidebar. React only.' },
  { name: 'onRightSidebarOpenChange', type: '(open: boolean) => void', description: 'Called when the drawer of the second sidebar is to open or close. React only.' },
  {
    name: 'className',
    type: 'string',
    description: 'Added to the classes of the shell. Give it a height, such as `h-screen`.',
  },
]

const configProps = [
  { name: 'sidebarWidth', type: 'string', default: "'16rem'", description: 'Width of the sidebar.' },
  { name: 'sidebarCollapsedWidth', type: 'string', default: "'4rem'", description: 'Its width when it is narrowed to icons.' },
  { name: 'rightSidebarWidth', type: 'string', default: "'16rem'", description: 'Width of the second sidebar.' },
  { name: 'sidebarPosition', type: "'left' | 'right'", default: "'left'", description: 'The side it stands on. Left is where a line of text starts, so right-to-left text turns it round.' },
  { name: 'sidebarCollapsible', type: 'boolean', default: 'true', description: 'Whether it can be narrowed.' },
  { name: 'sidebarDefaultCollapsed', type: 'boolean', default: 'false', description: 'Whether it starts narrow.' },
  { name: 'sidebarCollapsedOnTablet', type: 'boolean', default: 'false', description: 'Narrows it to icons by itself between the two widths below. It can still be widened there, and a wider window gets back what it had.' },
  { name: 'headerHeight', type: 'string', default: "'3.5rem'", description: 'Height of the header.' },
  { name: 'mobileBreakpoint', type: 'number', default: '768', description: 'Below this width of the window, in pixels, the sidebar is a drawer.' },
  { name: 'tabletBreakpoint', type: 'number', default: '1024', description: 'Below this width the state says tablet. The layout is that of a computer, with the sidebar narrowed if `sidebarCollapsedOnTablet` says so.' },
  { name: 'mobileNavPosition', type: "'bottom' | 'none'", default: "'bottom'", description: 'Whether the bar at the bottom shows on a phone.' },
]

const authShellProps = [
  {
    name: 'config',
    type: 'AuthShellConfig',
    description:
      "`maxWidth` of the card (`xs`, `sm` or `md`), `position` (`center` or `left`) and `showBackground`. In Astro each of them is a prop too.",
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Authentication'",
    description: 'What a screen reader calls the page. `aria-labelledby` takes the words of a heading instead.',
  },
  { name: 'className', type: 'string', description: 'Added to the classes of the page.' },
]

const parts = [
  {
    name: 'AppShell.Sidebar',
    type: 'aside',
    description: 'A column beside the page, and a drawer over it on a phone.',
  },
  {
    name: 'AppShell.RightSidebar',
    type: 'aside',
    description: 'A second column, across from the first, and a drawer on a phone. A screen reader calls it “Secondary”; `aria-label` says it in your words.',
  },
  {
    name: 'AppShell.Body',
    type: 'div',
    description: 'What stands side by side below a header: the sidebar and the main column, or the content and the second sidebar.',
  },
  {
    name: 'AppShell.Main',
    type: 'div',
    description: 'Holds the header and the content.',
  },
  {
    name: 'AppShell.Header',
    type: 'header',
    description: 'Stays at the top. On a phone it starts with the button that opens the drawer, if there is a sidebar. `hideToggle` leaves the button out, for an app whose places are all in the bar at the bottom. `toggleLabel` names it, “Toggle sidebar” without one.',
  },
  {
    name: 'AppShell.Content',
    type: 'main',
    description: 'The part that scrolls. `maxWidth`, such as `6xl`, keeps long lines readable; the scrollbar stays at the edge.',
  },
  {
    name: 'AppShell.Footer',
    type: 'footer',
    description: 'A bar below the page that does not scroll with it. On a phone it stands above the bar at the bottom.',
  },
  {
    name: 'AppShell.MobileNav',
    type: 'nav',
    description: 'A bar at the bottom, on a phone only. A `BottomNav` can stand in it: it is then the one navigation, and the bar only its place.',
  },
  {
    name: 'AppShell.Overlay',
    type: 'div',
    description: 'Dims the page behind the open drawer. A tap on it closes the drawer.',
  },
]

const usageCode = `import { AppShell, NavItem } from '@refraction-ui/react'

export function App({ children }: { children: React.ReactNode }) {
  return (
    <AppShell className="h-screen">
      <AppShell.Sidebar className="p-3">
        <NavItem label="Dashboard" selected asChild>
          <a href="/" />
        </NavItem>
        <NavItem label="Projects" asChild>
          <a href="/projects" />
        </NavItem>
      </AppShell.Sidebar>

      <AppShell.Main>
        <AppShell.Header>Dashboard</AppShell.Header>
        <AppShell.Content maxWidth="6xl">{children}</AppShell.Content>
      </AppShell.Main>

      <AppShell.Overlay />
    </AppShell>
  )
}`

const astroUsageCode = `---
import {
  AppShell,
  AppShellContent,
  AppShellHeader,
  AppShellMain,
  AppShellOverlay,
  AppShellSidebar,
} from '@refraction-ui/astro'
---

<AppShell class="h-screen">
  <AppShellSidebar class="p-3">
    <a href="/" aria-current="page">Dashboard</a>
    <a href="/projects">Projects</a>
  </AppShellSidebar>

  <AppShellMain>
    <AppShellHeader>Dashboard</AppShellHeader>
    <AppShellContent maxWidth="6xl"><slot /></AppShellContent>
  </AppShellMain>

  <AppShellOverlay />
</AppShell>`

const bottomBarCode = `<AppShell className="h-screen" config={{ sidebarCollapsedOnTablet: true }}>
  <AppShell.Sidebar>…</AppShell.Sidebar>
  <AppShell.Main>
    <AppShell.Header hideToggle>Dashboard</AppShell.Header>
    <AppShell.Content maxWidth="6xl">…</AppShell.Content>
  </AppShell.Main>
  <AppShell.MobileNav>
    <BottomNav tabs={tabs} currentPath={path} />
  </AppShell.MobileNav>
</AppShell>`

const astroBottomBarCode = `<AppShell class="h-screen" sidebarCollapsedOnTablet>
  <AppShellSidebar>…</AppShellSidebar>
  <AppShellMain>
    <AppShellHeader hideToggle>Dashboard</AppShellHeader>
    <AppShellContent maxWidth="6xl">…</AppShellContent>
  </AppShellMain>
  <AppShellMobileNav>
    <BottomNav tabs={tabs} currentPath={Astro.url.pathname} />
  </AppShellMobileNav>
</AppShell>`

const detailsCode = `import { AppShell, Button, useAppShell } from '@refraction-ui/react'

function DetailsButton() {
  const { api, state } = useAppShell()

  // On a wider screen the details are beside the page.
  if (!state.isMobile) return null

  return (
    <Button variant="ghost" size="sm" aria-expanded={state.rightSidebarOpen} onClick={() => api.toggleRightSidebar()}>
      Details
    </Button>
  )
}

export function Orders() {
  return (
    <AppShell className="h-screen">
      <AppShell.Header>
        Orders
        <DetailsButton />
      </AppShell.Header>
      <AppShell.Body>
        <AppShell.Sidebar>…</AppShell.Sidebar>
        <AppShell.Content>…</AppShell.Content>
        <AppShell.RightSidebar aria-label="Details">…</AppShell.RightSidebar>
      </AppShell.Body>
      <AppShell.Footer>12 orders</AppShell.Footer>
      <AppShell.Overlay />
    </AppShell>
  )
}`

const astroDetailsCode = `<AppShell class="h-screen">
  <AppShellHeader>
    Orders
    <!-- On a wider screen the details are beside the page. -->
    <button type="button" class="md:hidden" data-rfr-shell-toggle="right">Details</button>
  </AppShellHeader>
  <AppShellBody>
    <AppShellSidebar>…</AppShellSidebar>
    <AppShellContent>…</AppShellContent>
    <AppShellRightSidebar aria-label="Details">…</AppShellRightSidebar>
  </AppShellBody>
  <AppShellFooter>12 orders</AppShellFooter>
  <AppShellOverlay />
</AppShell>`

const toggleCode = `import { Button, useAppShell } from '@refraction-ui/react'

export function SidebarToggle() {
  const { api, state } = useAppShell()

  // On a phone the header brings a button of its own.
  if (state.isMobile) return null

  return (
    <Button variant="ghost" size="sm" onClick={() => api.toggleSidebar()}>
      {state.sidebarCollapsed ? 'Widen' : 'Narrow'}
    </Button>
  )
}`

const astroToggleCode = `---
import { buttonVariants } from '@refraction-ui/astro'
---

<!-- On a phone the header brings a button of its own. -->
<span class="max-md:hidden">
  <button
    type="button"
    class={buttonVariants({ variant: 'ghost', size: 'sm' })}
    data-rfr-shell-toggle="sidebar"
  >
    Sidebar
  </button>
</span>`

const authCode = `import { AuthShell } from '@refraction-ui/react'

export function SignIn() {
  return (
    <AuthShell aria-labelledby="sign-in" config={{ maxWidth: 'sm' }}>
      <AuthShell.Card>
        <h1 id="sign-in">Welcome back</h1>
      </AuthShell.Card>
    </AuthShell>
  )
}`

const astroAuthCode = `---
import { AuthShell, AuthShellCard } from '@refraction-ui/astro'
---

<AuthShell aria-labelledby="sign-in" maxWidth="sm">
  <AuthShellCard maxWidth="sm">
    <h1 id="sign-in">Welcome back</h1>
  </AuthShellCard>
</AuthShell>`

const brandCode = `:root {
  --rfr-app-shell-sidebar-bg: hsl(var(--muted));
  --rfr-app-shell-header-bg: hsl(var(--card));
  --rfr-app-shell-gutter-lg: 3rem;
  --rfr-app-shell-content-padding-y: 2rem;
}`

export default function AppShellPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">App Shell</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The frame of an app: a sidebar that can be narrowed to icons, a header that stays in place, and content that
          scrolls. On a phone the sidebar becomes a drawer.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Layout</h2>
        <p className="text-sm text-muted-foreground">
          The button in the header narrows the sidebar. This one stands in a frame; in your app the shell fills the
          window.
        </p>
        <AppShellExamples section="layout" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On a phone</h2>
        <p className="text-sm text-muted-foreground">
          The sidebar waits behind the button in the header, and Escape or a tap beside it closes it again. The places
          people go to most fit in a bar at the bottom, within reach of a thumb.
        </p>
        <AppShellExamples section="phone" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Another layout for each screen</h2>
        <p className="text-sm text-muted-foreground">
          The full sidebar on a computer, its icons on a tablet, and on a phone only the bar at the bottom, so the header
          needs no button.
        </p>
        <CodeBlock frameworks={{ react: bottomBarCode, astro: astroBottomBarCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A second sidebar</h2>
        <p className="text-sm text-muted-foreground">
          Details of what the page shows stand across from the places to go. With a{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">Body</code> below it, the header reaches over all three.
        </p>
        <AppShellExamples section="details" />
        <CodeBlock frameworks={{ react: detailsCode, astro: astroDetailsCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own button</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">useAppShell()</code> gives any component inside the shell its state and
          the ways to change it. In Astro, a button with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">data-rfr-shell-toggle</code> does the same.
        </p>
        <CodeBlock frameworks={{ react: toggleCode, astro: astroToggleCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A page to sign in</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">AuthShell</code> puts a card in the middle of an empty page.
          A screen reader calls the page “Authentication”; name it in your own words with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">aria-label</code>, or with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">aria-labelledby</code> after the heading.
        </p>
        <CodeBlock frameworks={{ react: authCode, astro: astroAuthCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Surfaces, lines and the room around the content are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">appShellTokens</code> lists them all, with those of the page and the auth shell. The widths
          and the header’s height stay in <code className="text-xs bg-muted px-1 rounded-sm">config</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">AppShell</h3>
        <PropsTable props={appShellProps} />
        <h3 className="text-sm font-semibold text-foreground">AppShellConfig</h3>
        <PropsTable props={configProps} />
        <h3 className="text-sm font-semibold text-foreground">The parts</h3>
        <PropsTable props={parts} />
        <h3 className="text-sm font-semibold text-foreground">AuthShell</h3>
        <PropsTable props={authShellProps} />
      </section>
    </div>
  )
}
