---
id: app-frame
title: App frame
kind: layout
summary: The frame around every signed-in screen, with a sidebar of areas, workspace switcher, search, notifications, account menu and the content region.
synonyms: [app shell, application shell, dashboard shell, admin layout, sidebar layout, main layout, side navigation, top bar, workspace switcher, account menu, user menu, notification bell, signed-in layout, page frame]
components: [app-shell, nav-item, bottom-nav, page-header, dropdown-menu, avatar, command-dialog, keycap, popover, list-item, icon-button, button, skip-to-content, dialog, field, input, status-badge, empty-state, skeleton]
related: [product-structure, navigation, small-screens, page-tab-dialog, actions, states, dashboard, data-list, list-detail, settings, workspace, sign-in, first-run]
---

## Use it when

- People sign in and move between 2 to 7 areas, such as Jobs, Schedule, Customers, Invoices and Parts.
- Build it once, in the root layout of the signed-in routes. Moving to another area replaces the content region only.
- Write the areas down with `product-structure` first. The frame shows that list and adds nothing to it.

## Use something else when

- Nobody is signed in: `landing-page` for the public, `sign-in` for the door, `article` for public help.
- The account is new and has nothing in it: `first-run`, without the sidebar, then this frame.
- One thing fills the window for a long time, such as a document or a drawing: `workspace`, with a way back to its area.
- The product has one area: a 56 px header with name, search and account, and no sidebar.

## Arrangement

In order of importance. Sizes are for 1024 px and wider.

1. **Content region.** Everything the sidebar and the top bar leave. It alone scrolls. Padding 24 px above and below, 32 px at the sides (24 px under 1024, 16 px under 640). The content is centred and at most 1152 px wide, unless the layout inside names its own width. Put that width on an element inside the region, so that the scrollbar stays at the edge of the window.
2. **Page header.** First thing in the content region, not in the top bar: the area's name as the only `h1`, the same word as in the sidebar, and the main action at the end of the line. One line under it only when it says something, such as "2 waiting for you". 24 px to what follows.
   In the rows of the content, the time and the status each have a column of their own, so that they line up from row to row.
3. **Sidebar.** 256 px wide, at the start, full height. From the top: workspace switcher (44 px), the areas (44 px each, icon and name, most used first), Settings alone at the foot. A count stands only on an area where something waits for this person.
4. **Top bar.** 56 px high, a line under it. From the start: the button that narrows the sidebar, search (at most 448 px wide, with ⌘K or Ctrl+K printed on it), notifications, account.
5. **Workspace switcher.** Square mark of 32 px, name, up-down arrows. It opens a menu of the workspaces with a tick on the open one. With a single workspace show the name and no arrows.
6. **Search.** A button that opens `command-dialog`. Before anything is typed it lists the areas; after that also the things in this workspace. A choice opens the thing in its own area.
7. **Notifications.** A bell with the number of unread ones, which opens a `popover` of 320 px. Each row says what happened and when, and opens the place where it is dealt with. "Mark all read" is in its corner.
8. **Account menu.** The person's avatar, 32 px, last in the top bar. In order: name and email, Your account, Sign out.

How the other layouts nest in the content region:

| Layout | Region | It brings |
| --- | --- | --- |
| `dashboard`, `data-list`, `record`, `search`, `settings`, `form-page`, `plans-and-billing` | With its padding, at the layout's own width | Its page header and main action |
| `list-detail`, `conversation`, `board`, `schedule` | No padding (`className="p-0"`), full height, each pane scrolls by itself | The headers of its panes |
| `workspace` | The same, with the sidebar narrowed to 64 px; or the whole window | Its own top bar |
| `sign-in`, `first-run`, `landing-page`, `step-by-step` that fills the window | Outside the frame | Everything |

Their examples are shown alone. When you copy one into the frame, drop its outermost bar and its `min-h-dvh` or `h-dvh`, and keep one `main` and one `h1` on the page.

React: `AppShell` with `h-dvh`, `AppShell.Sidebar`, `AppShell.Main`, a `header`, `AppShell.Content`. Give each `NavItem` a real link with `asChild`. Flutter: `RefractionAppShell` with the sidebar in `leftSidebar`; put the top bar inside `content`, because its `header` lies over the sidebar as well.

## Actions

- One main action for each area, in its page header: "New job", "New customer". It changes with the area, so it is never in the sidebar or the top bar.
- It opens a `dialog` for up to 4 fields and a page for more. After saving, the new thing is on top of the list behind it.
- The frame itself has only what works everywhere: switch workspace, search, notifications, account.
- Sign out is last in the account menu, in the same colour as the rest, and asks nothing.
- Every area has its own address, such as `/customers`. Back, reload and a copied link open it, and the page's title is "Customers · Maple Row Repairs".

## States

The frame never disappears and never turns into a placeholder. Only the content region changes.

- **Loading.** The sidebar, the title and the main action are there at once. Rows of `skeleton` stand where the list will be, named "Loading jobs" for a screen reader.
- **Empty.** `empty-state` with the area's icon, "No jobs yet", one line on what shows up here, and the main action. Take the action out of the page header, so that it is there once.
- **Error.** "Jobs could not be loaded", the reason in one line, and "Try again". The other areas can still be opened.
- **No permission.** Leave the area out of the sidebar. When somebody opens its address: "You cannot open Invoices", and the name of the person who can change that.
- **No results.** Belongs to the search dialog: "No results found." The dialog stays open with the text in it.
- **Another workspace.** Keep the area, load the other workspace's content, and start at its top.

## Small screens

- **768 to 1023 px.** The sidebar starts as 64 px of icons, each with its name on hover and focus. Its button opens it to 256 px. `AppShell` does not do this by itself: call `api.collapseSidebar()` from `useAppShell()` while `state.isTablet`.
- **Under 768 px, 2 to 5 areas.** The sidebar is gone and `bottom-nav` holds all the areas. The top bar has the workspace switcher in place of the wide search, then search as an icon, notifications and account. Settings moves into the account menu.
- **Under 768 px, 6 or 7 areas.** No bottom bar. The sidebar becomes a drawer: `AppShell.Header` draws its button, and `AppShell.Overlay` goes behind it.
- `AppShell.Header` draws that button on every phone. With a bottom bar use a plain `header` of 56 px, and `max-md:hidden` on the sidebar.
- Make `BottomNav` the last child of `AppShell.Main` with `className="!static shrink-0"`: the content then ends above the bar.
- The page header puts its main action under the title. It does not float over the list.
- Every button of the frame can be pressed on at least 44 by 44 px, also where it is drawn smaller.

## Mistakes

- Wrong: Home, Dashboard, Analytics, AI, Reports, Tools, Admin. Right: Jobs, Schedule, Customers, Invoices, Parts, named after the things people work on.
- Wrong: a "+ New" button at the top of the sidebar that opens a menu of 6 things. Right: "New job" on Jobs, "New invoice" on Invoices.
- Wrong: the count 248 on Customers, because there are 248. Right: 2 on Jobs, because two wait for this person.
- Wrong: the title in the top bar and again above the list. Right: one `h1`, in the content region.
- Wrong: a bottom bar with Jobs, Schedule, Customers and More. Right: all five areas, and Settings in the account menu.
- Wrong: a menu button at 1440 px that hides the areas. Right: the areas in view, and a button that narrows the sidebar to icons.
- Wrong: a spinner over the whole window at every change of area. Right: the frame stays, and placeholders stand in the content region.
- Wrong: the whole window scrolls and takes the sidebar with it. Right: a frame as high as the window (`h-dvh`) and a content region that scrolls.
