---
id: navigation
title: Navigation
kind: rule
summary: Which navigation to use (side rail, top bar, tabs, bottom bar, breadcrumbs or command palette) by number of places, depth and device.
synonyms: [menu, main menu, nav, sidebar, side rail, top bar, header links, tabs, tab bar, bottom bar, hamburger, breadcrumbs, command palette, "cmd+k", quick switcher, back button]
components: [app-shell, nav-item, sidebar, collapsible-rail, adaptive-tab-nav, bottom-nav, navbar, mobile-nav, tabs, segmented-control, breadcrumbs, pane-header, command-dialog, dropdown-menu, skip-to-content]
related: [product-structure, page-tab-dialog, app-frame, small-screens, search, landing-page]
---

## The rule

The areas come from the screen map (`product-structure`). Navigation only shows them.

- One place on the screen holds the areas, and it is the same on every screen of the product.
- Each level has one kind of navigation: areas in the rail or bar, parts of one object in tabs, the way back in breadcrumbs.
- The entry for the area on screen is marked, also when a page inside that area is open.
- Navigation goes to places. Anything that changes data is a button on a screen.

## How to decide

**1. The areas.** Count the numbered areas in the map, without settings and account.

| Product | Areas | 1024px and wider | 768 to 1023px | Below 768px |
| --- | --- | --- | --- | --- |
| Product people work in | 1 | No area navigation: a header with the name, search and account | Same | Same |
| Product people work in | 2 to 5, no counts, no list of the person's own things | `adaptive-tab-nav` in the header | Same | The same component docks at the bottom |
| Product people work in | 2 to 5, with counts or such a list | Rail: `nav-item` in `AppShell.Sidebar` | Rail, icons only | `bottom-nav` in `AppShell.MobileNav` |
| Product people work in | 6 or 7 | Rail, as above | Rail, icons only | The rail as a drawer, opened from `AppShell.Header` |
| Website anybody can read | 2 to 6 links | `navbar` | `navbar` | `mobile-nav` |
| Documentation | Any number of pages | `sidebar` with a title over each group | `sidebar` | `mobile-nav` |

- Never two of these for the same areas at one width: no rail with the same links in the top bar, no drawer beside a bottom bar.
- A product used mostly on phones has at most 5 areas. With 6 or 7, go back to the map and join two.
- `bottom-nav` and `adaptive-tab-nav` cannot show a count. When a count matters on phones, show it in the first screen's
  title or use the drawer.
- `AppShell.Header` always draws the drawer's button below 768px, and the drawer needs `AppShell.Overlay` behind it. With
  `bottom-nav`, render neither the sidebar nor that header on phones: put `pane-header` at the top of the screen.
- `app-shell` does not narrow the rail by itself. Between 768 and 1023px call `collapseSidebar()` from `useAppShell().api`
  and give each `nav-item` the prop `collapsed`. `collapsible-rail` remembers the width a person chose.
- Mark the area: `sidebar`, `navbar` and `bottom-nav` take the page's address as `currentPath` and mark the area it is in. In
  Flutter they compare the whole address, so pass the area's one. Without `currentPath` nothing is marked.
- In Flutter, `RefractionSidebar` is not drawn in a window under 768 wide unless a shell, a sheet, a dialog or a drawer
  holds it. `nav-item` takes `selected`, `adaptive-tab-nav` `active`.

**2. What goes where.**

| Place | Holds, in this order | Never holds |
| --- | --- | --- |
| Rail, 256px wide, 64px with icons only | The areas; the person's own list (channels, projects), under a title; at the foot, settings | Buttons that create, filters, a second level that opens and closes |
| Top bar, 56px high | Workspace or product name, the areas when there is no rail, search, notifications, account | Buttons of one screen |
| Bottom bar | 2 to 5 areas, icon and one word each | Settings, a "More" entry, a button that creates |
| Account menu (`dropdown-menu` on the avatar) | Your account, switch workspace, settings when there is no rail, help, sign out | Areas |

**3. Inside an area.**

| Situation | Use |
| --- | --- |
| 2 to 6 parts of one object, read one at a time | `tabs` under the object's title. Each tab has its own address |
| More than 6 parts | One page with headings, or a list of parts at the side as in `settings` |
| The same things shown another way (list or board, day or week) | `segmented-control` above them, 2 to 4 options |
| A part of a list (open, mine, archived) | A filter above the list, never tabs and never entries in the rail |
| Another object | A link to its home |

One row of tabs on a screen at most. Tabs inside tabs mean that the inner thing needs its own page.

**4. The way back.**

| Depth of the page | 768px and wider | Below 768px |
| --- | --- | --- |
| An area's first screen | Nothing: the marked entry says where you are | Nothing |
| An object in an area | `breadcrumbs`: area, then the object's name | Back button in `leading` of `pane-header`, to the list |
| A part with its own page | `breadcrumbs`: area, object, part | Back button, to the object |

Breadcrumbs show where the page lives in the map, not how the person came. Pass `items` with real names: a trail made from
`pathname` prints ids. The last entry is the page on screen and is not a link. Back returns to the list with its search,
filter and scroll position as they were.

**5. Command palette.** Add `command-dialog` when people look for one of more than 50 things by name, or use the product all
day. It opens with ⌘K or Ctrl+K and from a visible search button in the top bar. It finds objects, areas and the main action
of each area. It is a second way: everything in it can also be reached without it.

**6. Entries.**

- Label: the area's name from the map, 1 or 2 words, the same word as the title of the screen it opens.
- Icon: 20px, a different one for each entry, always with its label. Only a rail of 64px hides the label, and `nav-item` with
  `collapsed` then shows it on hover and focus.
- Count: only for things that wait for this person. It goes down when they deal with them. Never a total.
- Order: fixed, from the map. It does not change with use.
- Not allowed for this person: leave the entry out. Not in their plan: show it, and let its screen say what the plan adds.
- Links: every entry is a real link, so that middle click and copy link work: `nav-item` with `asChild` around the router's.

## Examples

Right: a rail with Repairs (4 waiting), Customers, Parts, Sales, and Shop settings at the foot. `/repairs/1042` marks
Repairs, shows "Repairs / Repair 1042" above the title, and has the tabs Work, Photos, History. On a phone the four areas are
in the bottom bar, Shop settings is in the account menu, and the page has a back button to Repairs.

Wrong, and what to do instead:

| Wrong | Instead |
| --- | --- |
| Rail with Repairs that opens to All, Open, Waiting, Done | One entry, Repairs, with a status filter on its list |
| Top bar with Home, Repairs, Customers and a rail with the same three | Remove the ones in the top bar |
| Hamburger button on a desktop screen that hides four areas | Show the four areas |
| Bottom bar with Repairs, Customers, New, Sales, More | Three areas; New is a button on Repairs |
| Breadcrumb "Home / Repairs / 7f3a91" | "Repairs / Repair 1042" |
| Rail that changes to the object's menu when an object opens | The rail stays; the object's parts are tabs |

## Check

1. Open every address in the map: one entry of the rail or bar has `aria-current="page"`, and it is the area the map gives.
2. At 1280, 800 and 375px each area shows up in one navigation only, and every area can be opened.
3. Areas can be seen without a press at 1280px. At 375px a product with up to 5 areas shows them in the bar.
4. Every label in the navigation is the title of the screen it opens, word for word.
5. Reload and a copied link open the same area, object and tab. Back goes to the screen before, in the state it was left in.
6. With only the keyboard: the first Tab reaches `skip-to-content`, then the areas; Enter opens one; Escape closes the drawer.
7. No page is more than 3 levels deep, and no screen has two rows of tabs.
