---
"@refraction-ui/react": minor
"@refraction-ui/astro": minor
---

Keyboard, focus and screen readers in every control

- **Changed:** A React `Popover` closes on a press outside it, takes the focus when it opens and gives it back when it closes. `closeOnPressOutside`, `focusOnOpen` and `returnFocus` set to `false` keep the old behaviour. A `Tooltip` closes with Escape, unless `closeOnEscape` is `false`.
- Menus, selects, tabs, trees, calendars and radio groups are one Tab stop each. The arrow keys, Home and End move inside them.
- Dialogs and sheets that are taller than the window scroll. They fade in and out, and stand still for people who asked for less motion.
- **Changed:** The close button of `EditorTabs` stands beside its tab instead of inside it, and Delete closes the tab that has the focus. The rows of the `ThemeToggle` menu are `menuitemradio`. `MobileNav` takes its closed content out of the page's layout.
- **Changed:** The children of a React `SearchBar` are inside the bar, so its results open right under it. Put anything else after the `SearchBar`.
- **Changed:** `PreCallLobby` no longer writes the ids `pcl-camera-select`, `pcl-mic-select` and `pcl-speaker-select`. Two lobbies on a page had the same ids. Each list has a label.
- `VideoPlayer` plays and pauses with a click on the picture. `MarqueeStrip` stops under the pointer. `ContentProtection` lets text be selected where copying is allowed.
- **Changed:** `Navbar`, `Sidebar` and `BottomNav` mark a link for its page and the pages below it, and no longer for a longer name: `/doc` is not marked on `/documents`. `isWithinPath` does the same for your own links.
- `@refraction-ui/react` exports `PageShell`, `AuthShell` and `useAppShell`.
- A right-hand sidebar of `AppShell` stands on the right, a closed drawer takes no keyboard focus, and Escape closes an open one. Dividers of `ResizableLayout` move with the arrow keys and follow the pointer on right-to-left pages.
- The `Composer` for Astro sends on Enter, as the React one does. `submitOnEnter={false}` keeps the old behaviour.
- A React `Dialog` gives the focus back to its trigger in Safari, which does not focus a button that is clicked.
- A `DropdownMenu` and a `ContextMenu` leave the focus where a choice has put it, in a field it opens for example. It went back to the trigger every time.
- Every React component gives its elements the same ids on the server and in the browser, so labels keep pointing at what they name after hydration. The core functions behind them take an `idPrefix`.
- The heading of `EventCalendar` writes a week the same in Node and in the browser. The difference made React render the page again.
- `MarkdownRenderer` keeps its emoji artwork, and the text a reader has selected, when the page around it is drawn again. So does `Chat` when a new message arrives. A video in a slide of `SlideViewer` no longer starts over.
- A React `Input` keeps the focus and the text while its `validationState` or `leadingIcon` comes and goes. It was replaced by a new field. An input that is given one of these props, even as `undefined`, now always has its wrapper.
