import { AppShell, AuthShell, PageShell } from '@refraction-ui/react-app-shell'

/** On a wide window: the drawer, its button and the bar at the bottom of a phone are not shown. */
export const app = (
  <AppShell config={{ sidebarWidth: '14rem', sidebarDefaultCollapsed: false }}>
    <AppShell.Sidebar>
      <a href="#orders">Orders</a>
    </AppShell.Sidebar>
    <AppShell.Main>
      <AppShell.Header>Today</AppShell.Header>
      <AppShell.Body>
        <AppShell.Content maxWidth="6xl">Twelve orders</AppShell.Content>
        <AppShell.RightSidebar>Order 12</AppShell.RightSidebar>
      </AppShell.Body>
      <AppShell.Footer>Open until six</AppShell.Footer>
    </AppShell.Main>
    <AppShell.MobileNav>Orders</AppShell.MobileNav>
    <AppShell.Overlay />
  </AppShell>
)

export const page = (
  <PageShell config={{ maxWidth: '60rem' }}>
    <PageShell.Nav>Prices</PageShell.Nav>
    <PageShell.Section background="muted">Bread, every morning</PageShell.Section>
    <PageShell.Section fullWidth padding={false}>
      Our ovens
    </PageShell.Section>
    <PageShell.Footer columns={2}>Imprint</PageShell.Footer>
  </PageShell>
)

export const auth = (
  <AuthShell config={{ maxWidth: 'sm', showBackground: false }}>
    <AuthShell.Card>Sign in</AuthShell.Card>
  </AuthShell>
)

export const namedAuth = (
  <AuthShell aria-label="Sign in to the bakery">
    <AuthShell.Card>Sign in</AuthShell.Card>
  </AuthShell>
)
