import * as React from 'react'
import { AppShell, useAppShell } from '@refraction-ui/react-app-shell'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const places = ['Dashboard', 'Projects', 'Members', 'Billing']

const Places = () => (
  <div className="flex flex-col gap-3 p-4 text-[14px] leading-[21px]">
    <span className="font-semibold">Analytical Engine</span>
    {places.map((place) => (
      <span key={place}>{place}</span>
    ))}
  </div>
)

const Lines = ({ count, word }: { count: number; word: string }) => (
  <div className="flex flex-col gap-3 text-[14px] leading-[21px]">
    {Array.from({ length: count }, (_, i) => (
      <span key={i}>{`${word} ${i + 1}`}</span>
    ))}
  </div>
)

const Basic = () => (
  <AppShell className="h-[600px]">
    <AppShell.Sidebar>
      <Places />
    </AppShell.Sidebar>
    <AppShell.Overlay />
    <AppShell.Main>
      <AppShell.Header>
        <span className="text-[14px] leading-[21px] font-semibold">Orders</span>
      </AppShell.Header>
      <AppShell.Content>
        <div className="flex flex-col gap-3 text-[14px] leading-[21px]">
          <span>Three orders wait for an answer.</span>
          <span>The next delivery is due on Friday.</span>
        </div>
      </AppShell.Content>
    </AppShell.Main>
  </AppShell>
)

const Narrow = () => {
  const { api, state } = useAppShell()
  const small = state.sidebarCollapsed && !state.isMobile
  return (
    <>
      <AppShell.Sidebar>
        <div className="flex flex-col gap-4 p-5 text-[14px] leading-[21px]">
          <div className="flex items-center gap-3">
            <span className="size-5">
              <Mail />
            </span>
            {!small && <span>Inbox</span>}
          </div>
          <div className="flex items-center gap-3">
            <span className="size-5">
              <Plus />
            </span>
            {!small && <span>New message</span>}
          </div>
        </div>
      </AppShell.Sidebar>
      <AppShell.Overlay />
      <AppShell.Main>
        <AppShell.Header>
          <Button variant="outline" size="sm" onClick={() => api.toggleSidebar()}>
            Collapse
          </Button>
        </AppShell.Header>
        <AppShell.Content>
          <span className="text-[14px] leading-[21px]">The sidebar narrows to its icons.</span>
        </AppShell.Content>
      </AppShell.Main>
    </>
  )
}

const examples: Examples = {
  basic: () => <Basic />,
  'header-above': () => (
    <AppShell className="h-[600px]">
      <AppShell.Header>
        <span className="text-[14px] leading-[21px] font-semibold">Orders</span>
      </AppShell.Header>
      <AppShell.Body>
        <AppShell.Sidebar>
          <Places />
        </AppShell.Sidebar>
        <AppShell.Overlay />
        <AppShell.Main>
          <AppShell.Content>
            <p>Plain words with no size of their own.</p>
          </AppShell.Content>
        </AppShell.Main>
      </AppShell.Body>
    </AppShell>
  ),
  'both-sidebars': () => (
    <AppShell className="h-[600px]">
      <AppShell.Sidebar>
        <Places />
      </AppShell.Sidebar>
      <AppShell.Overlay />
      <AppShell.Main>
        <AppShell.Header>
          <span className="text-[14px] leading-[21px] font-semibold">Quarterly report</span>
        </AppShell.Header>
        <AppShell.Body>
          <AppShell.Content>
            <div className="flex flex-col gap-3">
              <span className="text-[14px] leading-[21px]">Quarterly report</span>
              <Lines count={30} word="Paragraph" />
            </div>
          </AppShell.Content>
          <AppShell.RightSidebar>
            <div className="flex flex-col gap-3 p-4 text-[14px] leading-[21px]">
              <span className="font-semibold">Details</span>
              <span>Owner: Ada Lovelace</span>
              <span>Changed on 3 March</span>
            </div>
          </AppShell.RightSidebar>
        </AppShell.Body>
        <AppShell.Footer>
          <div className="border-t border-border px-4 py-3 text-[14px] leading-[21px]">All changes saved</div>
        </AppShell.Footer>
      </AppShell.Main>
    </AppShell>
  ),
  collapsible: () => (
    <AppShell className="h-[600px]">
      <Narrow />
    </AppShell>
  ),
  'bottom-bar': () => (
    <AppShell className="h-[600px]">
      <AppShell.Main>
        <AppShell.Header>
          <span className="text-[14px] leading-[21px] font-semibold">Messages</span>
        </AppShell.Header>
        <AppShell.Content>
          <Lines count={30} word="Message" />
        </AppShell.Content>
        <AppShell.MobileNav>
          <Button variant="ghost" size="sm">Home</Button>
          <Button variant="ghost" size="sm">Search</Button>
          <Button variant="ghost" size="sm">Profile</Button>
        </AppShell.MobileNav>
      </AppShell.Main>
    </AppShell>
  ),
  'narrow-content': () => (
    <AppShell className="h-[600px]">
      <AppShell.Main>
        <AppShell.Header>
          <span className="text-[14px] leading-[21px] font-semibold">
            A very long name of a workspace that goes on well past the end of the bar on a phone
          </span>
        </AppShell.Header>
        <AppShell.Content maxWidth="md">
          <p className="text-[14px] leading-[21px]">
            This page keeps its lines short so that they are easy to read, also in a wide window, with the same room
            on both sides of the column.
          </p>
        </AppShell.Content>
      </AppShell.Main>
    </AppShell>
  ),
  rtl: () => (
    <div dir="rtl">
      <Basic />
    </div>
  ),
}
export default examples
