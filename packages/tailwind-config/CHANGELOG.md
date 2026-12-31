# @refraction-ui/tailwind-config

## 0.6.1

### Patch Changes

- 1b3ae20: Use `var(--backdrop-blur, 12px)` in the `.glass` utility instead of a hardcoded `blur(12px)`. With the default theme the blur of `.glass` goes from `12px` to `8px`, because that theme sets `--backdrop-blur: 8px`. Themes with `0px` lose the blur, as intended.

## 0.6.0

### Minor Changes

- a173e3b: Every theme names Inter for text and JetBrains Mono for code, ahead of the system's fonts. This
  package ships no font files: import `fonts.css` of `@refraction-ui/react` or `@refraction-ui/astro`,
  or bring your own copy. To keep other fonts, set `--font-sans`, `--font-heading` and `--font-mono`.

## 0.5.0

### Minor Changes

- e1d6a86: React and Flutter in sync

  - `TableRow` takes `selected`: it fills the row with `--rfr-table-row-bg-selected` and tells a screen reader. `--rfr-table-caption-align` moves the caption of a `Table` to the start or the end.
  - `LinkCard` takes a `title`, a `description`, a `url` and an `icon`, each with its own `--rfr-link-card-*` properties, and `disabled`. With `children` of your own it is what it was, and `title` stays the tooltip.
  - **Changed:** Buttons in a `CardFooter` that do not fit side by side go on to the next line. `className="flex-nowrap"` keeps them on one.
  - **Changed:** A toast stays for 4 seconds, where it was 3. Pass `duration: 3000` for the old time.
  - `--rfr-toast-width`, `--rfr-toast-margin`, `--rfr-snackbar-width` and `--rfr-snackbar-margin` set how wide toasts and snackbars are and how far from the edges of the screen. Toasts stand at the bottom left in right-to-left text, and above a phone's home indicator.
  - Escape inside a `Snackbar` dismisses it.
  - The style classes and icons of a toast are exported, for a toast of your own that looks the same.
  - `Pagination` takes `boundaryCount`, `showControls`, `previousLabel`, `nextLabel`, `previousIcon`, `nextIcon`, `ellipsisIcon` and `pageLabel`. Previous and next have an arrow beside their text, a page number of two digits is as narrow as one of one digit (`--rfr-pagination-page-padding-x`), dots never stand for one page alone, a screen reader hears "Page 3" and not "3", and nothing is drawn with `totalPages={0}`. `--rfr-pagination-justify` moves the row to the middle or the end.
  - `Input` takes a `trailingIcon`, after the check mark of a valid one. In Astro it is the slot `trailingIcon`.
  - **Changed:** A reaction in a `ReactionBar` without `onToggle`, or in a `ThreadView` without `onReact`, is a picture with a name and no longer a button that does nothing. In Astro, `interactive` and `canReact` say whether the page listens.
  - **Changed:** A `ThreadView` without `onReply` has no Reply button. In Astro it is `canReply={false}`.
  - `ThreadView` opens the replies to a message from their number, shows a picture as one and the size of a file, and names the writer on each Reply button. `--rfr-thread-view-avatar-gap`, `--rfr-thread-view-indent` and `--rfr-thread-view-replies-fg` are new.
  - **Changed:** Your own reaction in a `ThreadView` has the tint of a `ReactionBar`, and no longer `--primary-soft`.
  - `ReactionBar` takes `showCounts` and `renderGlyph`. A count of 0 is not shown, and the emoji is 16px, as in Flutter.
  - `ReactionTray` puts fewer reactions in a row where there is no room for all, and none runs out of the page. The arrow keys follow right-to-left text, and the button for the rest has a tooltip.
  - `Calendar` takes several days and ranges: `selectionMode` is `single`, `none`, `multiple` or `range`, with `selectedDates` and `onDatesSelected`, `selectedRange` and `onRangeSelected`, and a `default…` of each. The band behind a range is `--rfr-calendar-day-bg-range` and `--rfr-calendar-day-fg-range`.
  - `Calendar` takes `selectedDate`, `defaultSelectedDate` and `onDateSelected`; `value`, `defaultValue` and `onSelect` still work and are deprecated. With `onDateSelected`, or with no callback at all, a press on the chosen day clears it; `allowDeselect={false}` keeps it.
  - `Calendar` takes `defaultMonth`, `showOutsideDays`, `renderDay` and `renderEventMarkers`. Control or Command with Home and End goes to the ends of the month, and today is marked beside the month as well.
  - `StepCard`, `AudienceFeatureCard` and `SectionHead` take a `headingLevel`. The `as` of a `SectionHead` still works and is deprecated.
  - **Changed:** The title of an `AudienceFeatureCard` is a heading, `h3`, and names the card for a screen reader. The text in its footer is muted, and `--rfr-audience-feature-card-footer-fg` sets it.
  - **Changed:** A `StepCard` without `onAction` has a disabled button, not one that does nothing. In a `StepCard`, an `InstructionList` and the lede of a `SectionHead`, lines of text are 1.5 apart, as in Flutter.
  - `align="left"` of a `SectionHead` is the right in right-to-left text.
  - `PasswordInput` takes a `leadingIcon` (a slot in Astro), such as a lock. The browser no longer corrects, capitalises or checks the spelling of a password while it is shown. The eye of a disabled one is off now; that of a read-only one still works.
  - `MessageRow` takes `outgoing` for your own messages: the row starts from the other side, and `[data-message-row][data-outgoing]` reaches it in CSS. The arrow keys of its toolbar follow right-to-left text.
  - **Changed:** A finger held on a `MessageRow` that has actions and no `onLongPress` opens a menu with all of them. The buttons in its toolbar are 28px, where they were 32px, as in Flutter.
  - `ThreadSummary` takes `participants`, the people who wrote; `avatars` still works and is deprecated. In a narrow row the detail stands under the count, beside the faces.
  - **Dialog and Sheet**: `closeOnPressOutside` and `closeOnEscape` keep them open where something typed could be lost. `--rfr-dialog-margin`, `--rfr-dialog-title-gap`, `--rfr-sheet-height`, `--rfr-sheet-title-gap` and `--rfr-sheet-handle-bg` are new, and the Astro and React packages export all of their style functions.
  - **Sheet** is there for Astro. It stands on an on-screen keyboard, not under it; `SheetContent showDragHandle` gives it a handle that drags it away, and `SheetTrigger asChild` makes your own button open it. A sheet from the bottom no longer leaves room for the notch, nor one from the top for the home bar, and Escape closes only the innermost of two.
  - **Changed:** A click on the open item of an `Accordion` closes it. `collapsible={false}` keeps one item open, as before. The content has lines 1.5 apart.
  - `Accordion` takes a `headingLevel`.
  - `CollapsibleContent` closes with the same motion as it opens, and leaves the page after it. `--rfr-collapsible-trigger-bg-hover` fills the trigger under the pointer.
  - `DataTable` takes a `size`: `sm`, `md` or `lg`. The header, the filters and the caption keep in line with the cells of each. `filterLabel` and `filterPlaceholder` are the texts of its filters. `--rfr-data-table-head-height-sm` and `--rfr-data-table-caption-align` are new.
  - **Changed:** `tableVariants({ size })` of the data table sets the room beside the header, the filters and the caption too, and the header of `sm` is 32px high.
  - `OtpInput` takes `onComplete`, called with the code when every box is filled. In Astro the same character typed over itself moves on to the next box.
  - **Changed:** A text pasted into an `OtpInput` that holds nothing for its boxes, such as words where digits go, leaves the code as it is. It cleared it before.
  - A reaction in the lane at the edge of a narrow `FloatingReactions` is no longer cut, and `emit` with an `id` that is on its way up shows it once. `REACTION_LIFETIME_MS` is exported.
  - `refraction show button` says what the component is called in Flutter, or why it is not there, and how many custom properties style it. `--json` lists them. What is deprecated in the code is marked so there.
  - `Navbar` takes `forceMobileLayout`, for a bar inside a narrow part of a page, and its `aria-label` names the navigation. `--rfr-navbar-menu-shadow` is new.
  - **Changed:** The menu of a `Navbar` has a shadow, and a bar without a logo has its actions and the button of the menu at the end on a phone.
  - **Changed:** A chosen link closes a `MobileNav`. Its `<nav>` is called "Main navigation", and an `AdaptiveTabNav` without a `label` has a name too, where you give none.
  - `--rfr-nav-ring-width` and `--rfr-nav-icon-size` set the focus ring and the icons of every navigation at once.
  - `BottomNav` takes `showLabels`: without them a screen reader still reads the names. `AdaptiveTabNav` takes `docked`, for the bar at the edge in a window of any width, and `--rfr-adaptive-tab-nav-padding-x-docked` and `-padding-y-docked`.
  - The words for a count are `countLabel` in `NavItem`, `BottomNav` and `AdaptiveTabNav`. `formatCountLabel` still works and is deprecated.
  - `--rfr-tabs-content-gap` sets the room between the tabs and their panel.
  - `ListItem` takes `href`, with `target`, `rel` and `renderLink` for the link of a router: the row is then a link, which opens in a new tab like any other. A selected one is `aria-current="page"`.
  - `ListItemGroup` and `ListItem` take `kind`, `navigation` or `choice`, as in Flutter. `context` still works and is deprecated; its `listbox` is now `choice`.
  - **Changed:** a `ListItem` has 8 pixels above and below its text and a compact one 4, where it was 10 and 6. A row with two lines is now as high as one with a single line, 56 pixels.
  - `ActionListItem` takes `href`, `target` and `rel`, and in React `renderLink`. A disabled row leads nowhere. In Astro its lines are also the slots `title`, `description` and `meta`.
  - **Changed:** a compact `ActionListItem` is at least 44 pixels high under a finger.
  - **Changed:** A `FeedbackDialog` shades the page behind it and holds it still, and a press on the shade closes it; what was written stays. `withOverlay={false}` is for a form that stands in the page. `labels.description` is a line under its title, and it stands clear of an on-screen keyboard. The React and Astro packages export all of its style classes.
  - `DatePicker` in React takes `formatDate`, which writes the date in words of yours. It is still typed in the form of `format`, or of the language.
  - Add `size` to `SearchBar`, with the three sizes of an `Input`, and `clearLabel` and `loadingLabel` for its words in another language.
  - **Changed:** A read-only `SearchBar` is filled as every other read-only field is, and Escape no longer clears it. `--rfr-search-bar-bg-readonly` and `--rfr-search-bar-placeholder-readonly` set its look.
  - `ShortcutsDialog`: the label `generalGroup` names the heading of the shortcuts without a group.
  - `TimePicker` takes `use24HourClock`, as in Flutter. `hourCycle` still works and is deprecated.
  - A `TimePicker` leaves an arrow key with Shift, Control or Command to the text, and the keys to what is being composed in Japanese or Chinese.
  - **Changed:** A time that is outside the `min` and `max` of a `TimePicker` from the start is refused only once somebody changes it, not when the field is left.
  - `PopoverContent`: `align` lines up an edge with the trigger (`start` is the right one in right-to-left text) and `sideOffset` sets the gap. In Astro `Popover` also takes `closeOnPressOutside`, `focusOnOpen` and `returnFocus`. `popoverButtonClass` is exported.
  - `Carousel` has `type="slides"` (React and Astro): pages that slide from side to side, turned by a swipe, the buttons, the dots, the arrow keys or by themselves (`autoPlay`), with `defaultPage`, `page`, `onPageChange`, `showArrows`, `showIndicators`, `indicatorAlignment` and the words for a screen reader. It is what `RefractionCarousel` is in Flutter.
  - `Carousel` without `type="slides"` is a list of panels as before, and deprecated: use `Accordion`, which is the same. As there, the open panel can now be closed again unless `collapsible={false}`, and the text of a panel has the line height 1.5.
  - A finger drags a row of a `SortableList` by its grip at once; until now it took a long press, where the browser knew one. The grip is easier to hit with it.
  - A screen reader says the new place of a row of a `SortableList`: "Moved to 2 of 3". `movedLabel` and `gripLabel` are its words in another language, and `--rfr-sortable-list-grip-gap` the room beside a grip. A key at either end of the list no longer scrolls the page.
  - `SlotPicker` takes `selectedDayId`, `defaultSelectedDayId` and `onDaySelected`, to open on a day and to load the times of the one that is picked, and `labels` for its words. In Astro a picked day is told with `rfr-slot-day-change`.
  - The arrow keys of a `SlotPicker` follow right-to-left text, and Home and End go to the first and the last. Its times are 44px high under a finger.
  - `TooltipContent`: `sideOffset` sets the gap to the trigger. `tooltipSurfaceClass` is exported.
  - `FormError` shows what went wrong with a form as a whole: the message of `setError('root', …)`, read out as it appears. `--rfr-form-error-*` set its look.
  - `FormItem` takes `required`, `optional` and `optionalLabel`: an asterisk or a few words after the label, and `aria-required` on the control.
  - **Changed:** A label in a form keeps its colour while the value is not valid, and the message under the control is no longer medium: they look as those of a `Field`. `--rfr-form-label-fg-invalid: hsl(var(--destructive-text))` and `--rfr-form-message-font-weight: 500` bring the old look back.
  - `AppShell` has a second sidebar (`AppShell.RightSidebar`, with `rightSidebarWidth`), an `AppShell.Body` for a header that reaches over the sidebar, and an `AppShell.Footer`. In Astro they are `AppShellRightSidebar`, `AppShellBody` and `AppShellFooter`.
  - `AppShell` in React takes `sidebarOpen`, `sidebarCollapsed` and `rightSidebarOpen`, each with its `on…Change`, for an app that keeps or remembers the state. `toggleLabel` of the header names its button.
  - **Changed:** The drawer of an `AppShell` takes the focus when it opens, so that the next Tab goes to what is in it. A `Sidebar` in the shell no longer has two lines beside it.
  - `--rfr-app-shell-bg` and `--rfr-app-shell-drawer-bg` are new.
  - KanbanBoard: `labels.more` changes the words of the button for the cards a column leaves out (React and Astro).
  - KanbanColumn: `header` and `footer` put your own parts above and below the cards of a column without a board. In Astro they are slots.
  - `useCollapsibleRail` takes `onCollapsedChange`, and gives `open` and `close`. `openMobile` and `closeMobile` still work and are deprecated. `--rfr-collapsible-rail-toggle-ring-width` is new, and the round control stays in the middle of the edge in every `--rfr-collapsible-rail-toggle-size`.
  - `EmojiPicker` takes a `search` to begin with and `maxRecent`. The clear button and the tooltip of an emoji say what it is, and a cell is named by the emoji alone. `addRecentEmoji` and `RECENT_EMOJI_LIMIT` keep a list of recent ones the way the picker does.
  - **Changed:** An `EmojiPicker` keeps 24 recent emoji, where it was 20. One that is picked shows under Recent at the next change of category or search, so nothing moves under the pointer. Spaces or a lone colon are no search.
  - **Changed:** An `EmojiPicker` without `onStickerSelect` and without `stickerSets` has no sticker tab. The tab shows the icon of the first set.
  - `InlineEditor` takes a `placeholder` for a text that is empty, in the colour of `--rfr-inline-editor-placeholder`, and `labels` for another language.
  - **Changed:** An empty `InlineEditor` says "Click to edit..." where it was blank.
  - `Breadcrumbs` with `maxItems={1}` shows the first step and the current page; it showed the whole trail.
  - `GifPicker` with one tab alone shows no tabs. In its grid the arrow keys follow right-to-left text, and the one down goes to the end of a short last row. The note on a GIF and the attribution stand at the start and the end of the line.
  - `TableOfContents` takes `items`, for headings the page does not hold yet, which are then in the page from the server on, and `activeId`, the entry to mark instead of the section being read. `--rfr-table-of-contents-border-current-width` sets the width of the mark. A scroll in a box beside the headings, such as a side bar, no longer makes it measure them again.
  - `PageHeader`: the kicker is semibold and not medium, as the one of `SectionHead`, and the title takes `--heading-line-height`. `as` goes down to `h6`, and `--rfr-page-header-description-width` sets how wide the description gets.
  - `PaneHeader`: `onTitleClick` and `titleHint` are the names of what were `onTitleTap` and `titleTapHint`, which still work and are deprecated. `--rfr-pane-header-actions-gap` sets the room between the actions, and the title takes `--heading-weight`.
  - `CommandInput` takes `onCommandCommit`, for Enter in a word that starts with a trigger, `onCommandCancel`, for one that is given up, and `disabled`. `--rfr-command-input-disabled-opacity` is new.
  - **Changed:** What a `CommandInput` has open goes with the caret: it closes when an arrow key or a press takes the caret out of the word. Enter that ends the typing of a Japanese or Chinese word no longer picks.
  - EventCalendar works from right to left: the arrow keys, the arrows of its header, its lanes and its lines are mirrored.
  - EventCalendar turns the page when the keyboard goes to a day that belongs to the next or the previous month, and says so once.
  - EventCalendar no longer calls `onDateChange` or `onViewChange` when nothing changes, and leaves keys with Ctrl, Alt or Cmd to the browser and the app.
  - EventCalendar has a pointer and a tint under it only where a press does something: on empty times with `onCreate`, on events with `onSelectEvent`. Events without it are `aria-disabled`.
  - EventCalendar keeps a day at least `--rfr-event-calendar-day-width` (4.5rem) wide in a week and scrolls sideways where there is less room. Its hours scroll within `--rfr-event-calendar-grid-max-height`, now 35rem (was 40rem).
  - EventCalendar gives a day of a month room for all the events `maxEventsPerCell` lets it show, in rows of 24px; `--rfr-event-calendar-day-height` sets the least height itself.
  - EventCalendar draws long events as high as they last: the lines between the hours were left out, 1px for each. `--rfr-event-calendar-event-tint-hover` colors an event under the pointer.
  - New from `@refraction-ui/event-calendar`: `isInEventCalendarPeriod` and `eventCalendarTimeGridBodyClass`.
  - **VoiceNote**: `samples` is the name of the waveform's data, as in Waveform; `peaks` still works. New: `playbackRates` for its own list of speeds, `labels.position` for the place as screen readers say it, and the custom properties `--rfr-voice-note-max-width` and `--rfr-voice-note-speed-fg`.
  - **VoiceNote**: in a right-to-left language the waveform runs from right to left, and so do the pointer and the arrow keys; the clock and the speed keep their order. Without a known length a press on the waveform no longer jumps to the start. The play and speed buttons stand in line with the waveform.
  - `Footer`: `--rfr-footer-icon-size` sets the size of the icons among the social links.
  - `SkipToContent` says "Skip to main content" where nothing else is given, in React and Astro as in Flutter.
  - **Changed:** A `Button` with `loading` shows the spinner in the place of its words, where it was beside them. It keeps its width and its name, and is dimmed. `loadingLabel="Saving…"` puts words beside the spinner and is the button's name meanwhile; a square button shows the spinner alone. The same goes for `asChild` and for Astro. `SocialAuthButton` keeps its words beside the spinner, and takes `loadingLabel` for others.
  - **Changed:** The text of a `lg` Button is 16px, where it was 14. `--rfr-button-font-size-lg: 0.875rem` brings the old size back.
  - **Changed:** An icon right inside a `Button` that has no size of its own is 16px. `--rfr-button-icon-size` sets another.
  - `Mod` in a shortcut is ⌘ on a Mac and Ctrl elsewhere: `<Button shortcut="Mod+S">`, `useShortcut({ keys: ['Mod', 'K'] })`. `Cmd`, `Option`, `Esc` and other common words are read as the keys they mean, in any case.
  - **Changed:** The keys of a common `action`, such as `save`, are Ctrl+S on a keyboard without ⌘. They were Meta+S, which is the Windows key there.
  - **Changed:** Off a Mac a shortcut prints `Win` for the key that it called `Meta` or `Cmd`, and a longer name as you write it, not in capitals.
  - **Changed:** A key that a menu, a dialog or an editor has already acted on does not trigger a shortcut of the page as well. Behind an open dialog the shortcut of a `Button` waits. `isReady` of `useShortcut` lets a shortcut of your own do that.
  - A `Button` with a `shortcut` or an `action`, and an `IconButton` with a `shortcutHint`, tell a screen reader their keys with `aria-keyshortcuts`. `useAriaKeyShortcuts` and `getAriaKeyShortcuts` do it for a control of your own. The hint of a `Button` stands at its end in right-to-left text, and is not there while the button is disabled or loading.
  - `ShortcutListener` is the new name of `KeyboardShortcut`, which still works and is deprecated: the badge draws keys and the listener listens for them. It takes `description` and `group` for the `ShortcutsDialog`, and is there for Astro too. `ShortcutBadge` takes a `semanticLabel`, for keys that no text beside them names.
  - `Keycap` and `KeyLegend` take `platform="apple"` and `platform="other"`, the same words as `ShortcutBadge`. `mac` and `windows` still work.
  - **Changed:** A `KeyLegend` calls the key between Ctrl and Alt `Windows`, where it was `Meta`, and `show="both"` prints `Escape`, where it was `Esc Escape`. The lower edge of a `Keycap` is 1px thicker than its outline, whatever `--border-width` is.
  - **Changed:** The caret of a `SplitButton` shows its name in a tooltip while its menu is closed.
  - `StatusIndicator` and `PresenceIndicator` pass on what else you give them, such as `id` and `data-*`.
  - The classes of `StatusBadge`, `StatusIndicator`, `PresenceIndicator` and `ColorChip`, and in Astro of `ShortcutBadge`, are exported, for parts of your own that look the same.
  - `DropdownMenu` in React has every kind of row a `ContextMenu` has: `DropdownMenuCheckboxItem`, `DropdownMenuRadioGroup` and `DropdownMenuRadioItem`, `DropdownMenuSub` with its trigger and content, `DropdownMenuGroup` and `DropdownMenuShortcut`. The last two are in Astro too. An item takes `inset` and `textValue`, a label `inset`.
  - Typing the first letters of an item of a `DropdownMenu` moves to it, in React and Astro. `--rfr-dropdown-menu-indicator-fg` sets the colour of a check. In Astro the content takes `sideOffset`.
  - **Changed:** A `DropdownMenu` that a pointer opens highlights no item yet: the focus is on the menu, and the arrow keys go in from there. With a key it is on the first item, as before.
  - **Changed:** In right-to-left text a `DropdownMenu` and a `ContextMenu` open from the right, the arrow left opens a submenu, and the check, the shortcut and the arrow of a row change sides. `align="start"` is the right edge there. The rows of `Select` and `Combobox` follow.
  - A row of a long menu that the keyboard moves to scrolls into view.
  - `FileCard` takes `kind` and `formatSize`, and its size is `sizeBytes`, as in Flutter. `size` still works and is deprecated.
  - **Changed:** The name of a `FileCard` goes on to a second line in a narrow card, so its extension is not cut off, and so do the facts below it. The progress bar goes across the whole card. A size in pixels reads `1920 × 1080`, without commas; a `formatNumber` of your own gets `useGrouping: false` for it.
  - `RadioItem` takes a `description`, muted words below its text, with `--rfr-radio-description-fg` and `--rfr-radio-description-font-size`. Home and End go to the first and the last option of a `RadioGroup`, and the arrow keys follow right-to-left text.
  - `Field` names a group of controls inside it, such as a `RadioGroup` or a `Checklist`, for a screen reader. A label alone cannot name one.
  - A finger finds 44px around a `Checkbox` and around a `RadioItem` without text, and a press between two options of a `RadioGroup` goes to the nearer one. Nothing is drawn larger.
  - **Changed:** The outline of an invalid `Checkbox`, `Select`, `NativeSelect`, `Combobox` or `MultiCombobox` stays under the pointer, where it turned into the usual one. `--rfr-checkbox-border-invalid` sets that of a `Checkbox`.
  - **Changed:** An `onClick` or `onKeyDown` of your own on a `Switch`, a `SelectTrigger` or a `SelectItem` runs before that of the component, where it took its place. `preventDefault()` in it keeps the component from acting.
  - `Checklist` takes `disabled`, for the whole list or for an item, and `aria-label` names the list.
  - **Changed:** The focus ring of a `Checklist` row lies inside the row, so a list that is clipped at its edges does not cut it.
  - The arrow keys of a `SegmentedControl`, a `RatingScale`, a `SwatchPicker` and a `Slider` follow right-to-left text, and keys with Control, Alt or Command are left to the browser.
  - **Changed:** An icon in a `SegmentedControl` that has no size of its own is 16px, and 14 in a small one. `--rfr-segmented-control-item-icon-size` and `-sm` set another.
  - **Changed:** A `Slider` is 40px high under a finger. A value between two steps, or a `min` with decimals, is rounded to a step that it can take.
  - **Changed:** The words at the ends of a disabled `RatingScale` fade with it.
  - `SwatchPicker` takes a `color` for an option, in place of `swatchClassName`, for a colour that is only known while the app runs. Home and End go to the ends, a finger can press between two swatches, and `--rfr-swatch-picker-ring-width` and `--rfr-swatch-picker-ring-gap` set the ring.
  - **Changed:** The up arrow opens a `Select` at its last option while none is chosen. A key that is held down opens or chooses once, in a `Select`, a `Combobox` and a `MultiCombobox`.
  - In right-to-left text the list of a `Select` and a `Combobox` starts at the right edge of its trigger, and the arrow of a `NativeSelect` stands at the left.
  - A `Combobox` ignores spaces around what is typed. With Shift, Control or Command the arrows, Home and End stay with the text of a `Combobox` and a `MultiCombobox`.
  - The React and Astro packages export all of the style classes of `Radio`, `Checklist`, `RatingScale`, `SwatchPicker`, `Select`, `NativeSelect` and `MultiCombobox`.
  - ResizableLayout: `panes` takes a size, a smallest and a largest size in px beside percentages (`'280px'`), and a pane that collapses: `collapsible` closes it when its divider is dragged below half of its smallest size or with the Enter key on the divider, and `collapsedSize` leaves a strip of it. `collapsed`, `defaultCollapsed` and `onCollapsedChange` tell which panes are closed; `persistKey` remembers it
  - ResizableLayout: a divider has a name for a screen reader, `dividerLabel`, 'Resize' unless the page says otherwise; an `aria-label` on a divider goes before it
  - ResizableLayout: new custom properties for the line under the pointer, the room between two panes, the part that can be grabbed and the width of the focus ring. That part is at least 24px wide under a finger
  - **Changed:** ResizableLayout: the panes fill the layout when their sizes do not add up to 100 or one of them is left out, as they did in Flutter; there was an empty place
  - Astro ResizableLayout: `rfr-sizes-change` and `rfr-collapsed-change` events, and a button with `data-rfr-pane-toggle` that closes and opens a pane
  - `MediaFrame` takes `aspectRatio` and `labelAlignment`. `ratio` and `labelPosition` still work and are deprecated. `--rfr-media-frame-label-inset`, `-label-padding-x` and `-label-padding-y` are new.
  - **Changed:** A `DeviceFrame` is an iPhone without a `device`. `--rfr-device-frame-radius` and `-border-width` hold for every device unless one has its own, and the thin line around the body, `--rfr-device-frame-edge`, stays when the shadow is taken away.
  - The status of a `BrowserChromeMock` has its tint over the colour of the page, so that it reads the same on any bar.
  - **Changed:** A `BrandNetworkCell` with an `href` is a link as a whole, and no longer in its text alone: it is tinted under the pointer (`--rfr-brand-network-cell-bg-hover`), the focus ring goes around it, and a screen reader says the domain with the link.
  - **Changed:** A `StickyNote` placed with `x` and `y` is at most 15rem wide. `--rfr-sticky-note-max-width: none` lets it grow. Its lines are 1.5 apart, as in Flutter.
  - The values of a `StatGrid` take `--heading-weight`, `--heading-line-height` and `--heading-letter-spacing`, and `--rfr-stat-grid-item-gap` sets the room between a value, its label and its description.
  - **Changed:** The message of a `PinnedBar` has the accent colours under the pointer, `--rfr-pinned-bar-bg-hover` and the new `--rfr-pinned-bar-fg-hover`. The position stands beside the buttons, and where those are under the message, the pin and the toggle stay beside it.
  - `FileUpload` takes `disabled` and `labels`, for its words in another language. `formatAccept`, which names the types of `accept`, is exported.
  - **Changed:** The drop zone of a `FileUpload` reads "Drop files here or click to upload", which was already its name for a screen reader. A failed file without an `error` says "Upload failed".
  - **Themes**: the preset has the five that only Flutter had, `minimal`, `fintech`, `wellness`, `creative` and `productivity`, with the same values. Every theme has the same colours, sizes and shadows in Flutter, and a test on both sides holds them to one list.
  - **Changed:** The shade behind a dialog, a sheet and a drawer is in the theme's own dark colour, and 65% strong in the dark, where it was 50%. `--overlay` and `--overlay-opacity` set it for all of them.
  - **Changed:** A theme made by `generateThemeCSS` has its own shadows for menus, dialogs and the `xl` step. They came from the default theme. A theme of your own can name them: `dropdownShadow`, `dialogShadow` and `shadows.xl`, and `dark` for other shadows in the dark.
  - `validateThemeContrast` accepts a `primary` that is too light for words on the page where the theme has a `--primary-text` for them.
  - `ThemeProvider` takes `onModeChange`, which is called with each new choice, to keep it with an account for example.
  - `ThemeToggle` takes `labels`, its words in another language. In right-to-left text the arrow keys and its menu follow the text.
  - **Changed:** The left and right arrow keys do nothing in the menu of a `ThemeToggle`, as in every other menu.
  - `Command` has a part for the keys of an item, `CommandShortcut`, in React and Astro, and the packages export all of its style classes.
  - **Changed:** A `CommandInput` without a `placeholder` has one, "Type a command or search...".
  - **Changed:** Escape in a `Command` without `onOpenChange` is left to what is around it, such as a dialog. In Astro a listener takes it with `preventDefault()` on `rfr-command-close`.
  - In a `Command` an arrow or Enter with a modifier key, or while an input method composes, belongs to the text. A search that finds nothing is read out.
  - ResizableLayout: the Enter key does not open and close a pane over and over while it is held
  - `FileTree`: Enter and Space on a folder do what a press does, so they also open or close it (they only selected it). An empty folder (`children: []`) has a chevron and opens, so that its content can be fetched then. From right to left the left arrow key opens a folder and the right one closes it. Tab enters at the selected row. A row is 44px high under a finger. A node takes an `icon` of its own, in React and Astro.
  - `FileTree` without `nodes` no longer renders forever in a browser.
  - `CommandDialog` takes `error` and `errorLabel` for a search that failed, and `platform="apple"`; `"mac"` still works.
  - **Changed:** in a `CommandDialog`, Enter does nothing while `loading`, as the results are still those of the text before. Its filters follow right-to-left text, its shortcut also closes it from a filter, and the number of results is read out when a filter is chosen.
  - `@refraction-ui/react-command-dialog` exports `commandDialogContentClass`.
  - `ShortcutsDialog` takes `platform="apple"` and `"other"`; `"mac"` and `"windows"` still work. `@refraction-ui/react-keycap` exports `resolveKeycapPlatform`.
  - `FloatingPanel` leaves an arrow key with Alt, Ctrl, ⌘ or Shift on its handle to the browser: Alt and Left goes back.
  - `CallControls` takes the name of the toolbar from `labels.toolbar` without a dock too.
  - `LiveCursors` keeps the colour of each person when others come and go; `assignCursorColors` hands them out. Names stay readable in right-to-left text.
  - `LiveCaptions` is called "Live captions" by a screen reader, and `--rfr-live-captions-max-width` sets how wide it grows.
  - `LiveTranscript` is called "Live transcript" by a screen reader. An `aria-label` of yours replaces it.
  - `PreCallLobby` says "Choose a camera" where nothing is chosen, and no longer shows the first device as if it were. A `level` that is not a number lights no bars.
  - `IncomingCallCard` takes `avatarUrl` and `detail`; `avatarSrc` and `context` still work and are deprecated. `countdownLabel` also gets the time as `m:ss`, and an hour or more is written `h:mm:ss`.
  - **Changed:** `AudioRoom`, `VideoTile` and `VoicePill` have the initials of an `Avatar`, the first letters of the first and the last word: "Mary Anne Smith" is MS on a tile, where it was MA.
  - `AudioRoom` is called "Audio room" by a screen reader until you name it.
  - **Changed:** The mute button of a `VoicePill` keeps the name "Mute voice" and says that it is pressed; the name changed as well before. Its `start` and `end` positions follow the direction of the text, and somebody whose name has no Latin letters is no longer shown as AI. `--rfr-voice-pill-max-width` is new.
  - The arrow keys of a `SlideViewer` and an `ImageViewer`, and the arrows of the second, follow right-to-left text. Escape in a `SlideViewer` reaches a dialog around it.
  - **Changed:** The corners of a `VideoTile` follow right-to-left text, its badges have icons of 16px, and a ghost `Button` or `IconButton` in its `menu` gets a fill, an edge and a shadow, so that it can be seen on any picture. `--rfr-video-tile-menu-*` sets them.
  - **Changed:** A `VideoGrid` that is less high than its tiles scrolls. `tileLabels` sets the words of its tiles.
  - **Changed:** The scroll buttons of a `VideoStage` go on by whole tiles and work in right-to-left text, and a rail below the large video takes at most a third of the height.
  - **Changed:** `VideoPlayer` has a solid bar with play, sound, a slider and the time, where it had a shaded strip. Its buttons are 32px, and the controls stay for 3 seconds. The left and right arrow keys go back and on by 5 seconds.
  - `VideoPlayer` takes `size` and `labels`, and shows that it loads, that a video cannot be played, and a button to play it again. `autoPlay` is the new name of `autoplay`, which still works and is deprecated.
  - TaskList: when a row that has the focus leaves the list, as a completed task does, the focus goes to what takes its place, so the arrow keys go on from there.
  - TaskRow: tasks completed shortly after each other are all completed. `onCompletedChanged` was called as it had been when the box was ticked, so a list kept in a plain value lost the first one.
  - TaskRow: Space and Enter do their work once while the key is held down.
  - TaskGroup: in a page that reads from right to left the chevron of a folded group points to the left.
  - `Wizard` takes `loading` and `loadingLabel`: its last button shows a spinner while the answers are sent, and the wizard stays on its step. With `openFinishedSteps` a press on a finished step goes back to it. `optionalLabel` and `progressLabel` are its other words, and `--rfr-wizard-indicator-bg-complete-hover` and `--rfr-wizard-ring` are new.
  - **Changed:** The buttons of a `Wizard` are those of `Button`. A horizontal one has 12px between a circle and its label and 8px beside the label, where it had 8px and 4px, "(Optional)" stands 2px lower, and where the steps do not fit the current one is in view. A `step` past the last one shows every step as finished, with the last button.
  - `StepTrigger` in a `StepTitle` makes a whole step one to press, with a focus ring around its circle. Leave it out, or pass `disabled`, for a step that nobody can go to. `StepTitle` takes `as`: a heading from `h1` to `h6`, or `div` for none.
  - `ProgressBar` takes a `label` and `type="circular"`, a circle in the three sizes. `--rfr-progress-display-circle-*`, `--rfr-progress-display-label-*` and `--rfr-progress-display-duration` are new.
  - `StatsGrid` and `BadgeDisplay` take `columns` and icons that are elements, and `BadgeDisplay` a `lockedLabel`. The `badges` of a `StatsGrid`, which it never drew, are deprecated.
  - `AnimatedText` takes one `text` in place of `words`: it fades or slides in once, by its `type` and `duration`. In React both it and `TypewriterText` call `onFinished`. `--rfr-animated-text-curve` and `--rfr-animated-text-slide-distance` are new.
  - `AvatarGroup` takes a `shape`, an `icon` and a `statusLabel` for each person, and an `overflowLabel`.
  - **Changed:** A screen reader hears "Do Not Disturb" for a person in an `AvatarGroup`, where it heard "dnd", as in an `Avatar`. An `svg` without a width in an `AvatarFallback` is half as large as its avatar.
  - `MarkupText` takes `onLinkClick`. `--rfr-markup-text-code-padding-y`, `--rfr-markup-text-mention-padding-x`, `--rfr-markup-text-mention-padding-y` and `--rfr-markup-text-ring-width` are new.
  - **Changed:** The focus ring of a link in a `MarkupText` stands 1px off, where it was 2px, and its underline is 2px under the pointer.
  - **Changed:** The arc of a `Spinner` has straight ends. `--rfr-spinner-stroke-width` and `--rfr-spinner-track` set its ring.
  - A circular `Skeleton` with one side given is as high as it is wide.
  - The title and the body of a step in `NumberedSteps` can be elements. `--rfr-timeline-marker-gap` also holds for a horizontal `Timeline`.
  - The Astro `Mascot` blinks, and takes `animateBobbing`, `animateBlinking` and `animateSprout`. `--rfr-mascot-duration-sway` sets the pace of the sprout. `--rfr-mascot-back-leg-bg` is the new name of `--rfr-mascot-skin-d-bg`, which still works.
  - `CookieConsent` (React and Astro) takes `labels` for the words that were fixed: its buttons, the heading and text of its settings, "Always on" and the name a screen reader gives it. `COOKIE_CONSENT_DEFAULT_LABELS` holds the English ones.
  - CookieConsent: `--rfr-cookie-consent-gap` also sets the room between a category and its switch, and the cookie grows with `--rfr-cookie-consent-icon-size`.
  - CookieConsent (Astro): without a `version` it reads and keeps the choice as React does.
  - `InstallPrompt` (React) takes `onInstall` and `onDismiss`. Its buttons go below the message where they leave it too little room, as with large text on a phone.
  - Payment: `PaymentSummary` lists what is paid for with its sums (React and Astro), in the shop's currency and language or with `formatAmount` and `labels`. `createPaymentSummary` works the lines out without a framework.
  - Payment: `PaymentMethods` (React and Astro) shows the ways to pay as radio cards, which the arrow keys, Home and End move between, and which a form sends under `name`. Everything about both is a `--rfr-payment-*` property.
  - PricingCard: a featured card follows `--rfr-pricing-card-bg` while it has no fill of its own, and a card without features keeps no room for them.
  - **Changed:** in a narrow list, such as on a phone, the due date, the status and the owner of a TaskRow go below its title instead of taking its room, and the counts of a TaskGroup below the title of the group.
  - TaskList: an arrow key with Alt, Ctrl or Command held down is left to the browser.
  - `Composer` takes `onRetry`, which puts a Retry button beside its error.
  - Enter no longer sends or saves a message of `Chat` while a word is being composed, as in Japanese.
  - `LanguageSelector` and `VersionSelector` (React and Astro) take `size` (`sm`, `default` or `lg`), `disabled`, `aria-invalid` and `aria-describedby`, and in React `defaultValue`, for a field that keeps the choice itself. `md` is still a size of `selectorVariants` and `versionSelectorVariants`; its new name is `default`.
  - LanguageSelector and VersionSelector: the up arrow on a closed one opens the list at its last option when none is chosen.
  - VersionSelector: a new `value` replaces the choice made in the field, as in `LanguageSelector`; it was read only once. In a page that reads from right to left its chevron is at the end of the field. `latestLabel` writes its badge in your own words.
  - `LocationSelector` (React and Astro) takes your own `countries` and `languages`, `labels` for the words over its fields, and `disabled`. `--rfr-location-selector-gap` sets the room between the two.
  - **Changed:** the fields of a `LocationSelector` stand side by side where each has 192px, and one above the other in a narrower place. It went by the width of the window, so in a narrow column the two were side by side and cut off their names.
  - LanguageSelector and VersionSelector: Enter or Space held down opens the list and no longer chooses in it at once.
  - `EmptyState`: `--rfr-empty-state-glyph-size` sets the size of the icon in the chip. An `svg` without a `width` or a size class is 24px now; it filled the chip or fell out of it.
  - **Changed:** the title of an `EmptyState` has the line height and the letter spacing of the theme's headings, as the title of a card has: its lines stand a little closer.
  - `EmptyState` (React) keeps no room for `icon`, `description` or `actions` that are `false` or empty, as in `actions={canWrite && <Button />}`.
  - `ChatBubble` (React) is new: one message with its text, pictures, videos, sounds and files, the writer's name, the time and how far it has come. One to three emoji alone, and a sticker, stand large without a bubble. `ChatAttachmentView` shows one attachment on its own, and everything is a `--rfr-chat-bubble-*` property.
  - `CodeBlock` takes `code`, `language`, `header` and `showCopyButton`: it draws the header, the button that copies and the colours of the syntax itself. In Astro `header` is a slot too. `--rfr-code-block-header-font-weight`, `--rfr-code-block-copied-fg` and `--rfr-code-block-copy-*` are new.
  - **Changed:** Code runs from left to right on every page, in a `CodeBlock`, a `CodeEditor`, a `DiffViewer`, a `Terminal` and a `MarkdownRenderer`.
  - **Security:** `MarkdownRenderer` let a prepared link put an event handler of its own into the page. It no longer does, and text such as ` onClick=` in a piece of code stays.
  - **Changed:** `MarkdownRenderer` shows pictures. They are loaded once they come into view and without telling their server which page asked, but from any address the text names: `images={false}` shows a link in place of each, for text from people you do not know.
  - **Changed:** In a `MarkdownRenderer` lines in a row are one paragraph, as Markdown has it; `lineBreaks` keeps each on its own. Tables, lists in one another, tasks, struck text, bare addresses and headings underlined with `---` are shown as such, and code is coloured.
  - **Changed:** In a `MarkdownRenderer` the text of a table is as large as the text around it, with 8px around each cell and a line under the last row, and small headings stand closer to their text. `linkResolver` changes or leaves out an address.
  - `Terminal` is called "Terminal output" without an `aria-label`.
  - `CodeEditor` takes `defaultValue`, `size` and `aria-label`.
  - **Changed:** A `CodeEditor` without `value` can be typed in, and one that is read only does not answer the pointer.
  - `DiffViewer` takes files that bring their own `original` and `modified`, and can do without `files`: then it has no list and no bar. The key V changes between two columns and one, and `onViewModeChange` is called, which it never was. The list and the bars are mirrored on right-to-left pages.
  - **Changed:** In React a `closable` tab of `EditorTabs` without `onClose` has no close button, as it did nothing. The arrows, the edges and the close button follow right-to-left text, and `--rfr-editor-tabs-icon-size` is new.
  - **Changed:** A screen reader hears the segment of an `EditorStatusBar` that changed, and no longer all of them or the place of the cursor. `quiet` keeps a segment of your own silent.
  - `ContentProtection` takes `isLocked` with an `overlay` (a slot in Astro), `blurSigma`, `absorbPointersWhenLocked`, `watermarkOpacity` and `watermarkAngle`. `--rfr-content-protection-scrim-bg` is new.
  - `LogViewer`, for React and Astro, shows log entries: a filter, a level, a time and the details of each, and a button that copies them.
  - **Changed:** The numbers of an `InstructionList` begin under its title, so its text stands 4px further left, and there is more room for them from ten steps on.
  - `RichEditor` is there for React: a text with bold, italic and other formats, links, headings, quotes and lists, with `value`, `defaultValue`, `onValueChange`, `readOnly`, `maxLength`, `showToolbar`, `showCount` and `name`. Its value is HTML that is put into the page as it is, so clean what other people wrote.
  - **Changed:** The toolbar of the Astro `RichEditor` has a button for a link, with a field for its address, and one for a numbered list. Two of its buttons are called "Quote" and "Bullet List", and Control or Command with Alt no longer formats. `content` still works and is deprecated: use `defaultValue`.
  - The classes of `CodeBlock`, `Terminal`, `TestResults`, `DiffViewer`, `EditorTabs`, `EditorStatusBar`, `ContentProtection` and `RichEditor` are exported, for parts of your own that look the same.
  - `MessageList` (React) is new: the messages your app holds, without threads, actions or a field, as `RefractionConversation` draws them in Flutter. The reader's stand at the end of the line, the answers at its start with their picture, name, time and files, and what the system says in the middle; `isLoading` shows the dots. `--rfr-conversation-gap`, `--rfr-conversation-bubble-max-width`, `--rfr-conversation-notice-*` and `--rfr-conversation-typing-dot-size` are new, and its bubbles read `--rfr-chat-bubble-*`.
  - `Line` takes `area`, a light wash between the line and zero in the colour of the line, as strong as `--rfr-charts-area-opacity`. `Line` and `Circles` take `xDomain`, the values at the two ends of the plot, for data that covers only a part of the axis.
  - `Bars` takes `barSpacing`, the room between two bars in pixels, and `PieChart` a `holeRadius`, which makes it a ring.
  - `Bars`, `Circles` and `ScatterPlot` can give each mark its own colour: `fill` also takes a function of the entry and its place, and in Astro a list with one for each. The type of `fill` is wider for it, which code that reads it from `BarsProps`, `CirclesProps` or `ScatterPlotProps` may have to allow for.
  - **Changed:** `Chart` and the charts that are ready to use leave an arrow key with Alt, Ctrl or Command held down to the browser, and a touch elsewhere on the page closes the value that is shown.
  - `LineChart` leaves a gap for a value that is `null`, draws a value with none beside it as a point, and says `noValueLabel` for one that is missing. `LineChartSeries.data` can hold `null` for it, which code that reads it may have to allow for. In the core, `dot` of a `LineChartPath` still works and is deprecated: use `dots`.
  - **Changed:** `LineChart` draws no value that has no label, leaves out only the labels that would meet, and lets the wash of negative values fade towards zero.
  - `LineChart`: a finger that moves sideways goes along the values, and Escape or a touch elsewhere closes them. An arrow key with Alt, Ctrl or Command held down is left to the browser. `--rfr-line-chart-marker-border-width` is the ring around a point.
  - `InfiniteCanvas`, `GraphView` and `FlowEditor` take `labels` for the names of the zoom buttons, which also show as tooltips; those of a `GraphView` name its states and its legend too.
  - **Changed:** the zoom buttons of `InfiniteCanvas`, `GraphView` and `FlowEditor` have a 44px target for a finger. On a right-to-left page they and the legend of a `GraphView` are mirrored.
  - **Changed:** the nodes of a React `FlowEditor` without `onNodeClick` and `onNodeMove` are plain boxes, where they were buttons that did nothing. In Astro `interactive={false}` makes them so.
  - `FlowEditor` takes `size` (`sm`, `md` or `lg`), and `--rfr-flow-editor-node-border-width` sets the line around a node. The name of a node takes up to two lines, where it was cut off after one.
  - `HierarchyCanvas`: `orientation` can be left out, and a right-to-left page mirrors the tree. A screen reader hears the level of each card, in the words of `levelLabel`.
  - `--rfr-waveform-height` sets the height of a `Waveform` without a `height`.
  - `ThemeProvider` goes on following the system in React's strict mode, where it stopped after the first mount.
  - `--rfr-composer-stop-bg` and `--rfr-composer-stop-fg` set the button that stops an answer apart from the send button. `--rfr-composer-panel-bg` fills the panel below the text, and `--rfr-composer-chip-border` outlines an attachment.
  - The width of the focus ring is a property of `FileCard`, `FileTree`, `FileUpload`, `FlowEditor`, `GraphView`, `InfiniteCanvas` and `MiniMap`, such as `--rfr-file-card-ring-width`.
  - `refraction show toast` finds the Flutter toast, and so does every other command that names a widget opened by a static `show`.

- f56e9df: Theme colours that can be read, and tokens for coloured text

  - **Changed:** In every theme, `--success`, `--positive`, `--info` and `--done` are darker in light mode. The words on `--pending`, and in dark mode on `--success`, `--info` and `--positive`, are near-black instead of white. `--placeholder` has more contrast.
  - Add `--primary-text`, `--destructive-text`, `--success-text`, `--warning-text`, `--info-text` and `--pending-text`: each colour as words or an icon on a surface, as `text-success-text` in the Tailwind preset. A theme without them uses the fill colour, as before.
  - **Changed:** `colors.category` of the Tailwind preset has flat keys: `category['1-wash']` instead of `category[1].wash`, and `category['1']` instead of `category[1].DEFAULT`. The class names are the same, and Tailwind CSS 4 now builds them.
  - **Changed:** `--chart-2` to `--chart-5` in every theme. In light mode all are 3:1 on a card, where some were 1.5:1, and any two of the five can be told apart by people who see less red or green. The hues are the same, a little darker or lighter, and `mono` has its grays in another order. `--chart-1` is still the primary colour.
  - Themes set `color-scheme`, so scrollbars and the browser's own controls follow light and dark. A part of a page can have the other mode with `.light`, `.dark` or `data-theme`.
  - The classes of the components need Tailwind CSS 4 and the browsers it asks for.
  - **Changed:** `--secondary-foreground` stands out from `--muted-foreground` in every theme, light and dark. Secondary buttons and badges had the grey of muted text and looked disabled.
  - The faint red behind an error, a failed file and a deleted line can be seen in dark mode: it is made from `--destructive-text`, as the others were.

## 0.4.0

### Minor Changes

- 84a3384: Add `ColorChip` to `@refraction-ui/react`: a label with a categorical colour (`dot` on a `wash`) and an optional `hint`; with `onEdit` the whole chip is one button named by `editLabel` with an `editTooltip`. `colorFor(key)` picks a stable category for an id. `@refraction-ui/tailwind-config` gains an eight-entry categorical palette (`--category-N`, `-wash`, `-foreground`; Tailwind `category-N` colours), contrast-checked in light and dark for every theme. (#593)

## 0.3.0

### Minor Changes

- cf18f7e: Add semantic-role token vocabulary (issue #485, React half)

  Additive, non-breaking. Every new token defaults from an existing one, so
  existing palettes and components keep their exact look.

  New CSS custom properties (light + dark, across all six themes):

  - Brand depth: `--primary-hover`, `--primary-active`, `--primary-soft`,
    `--primary-soft-foreground`, plus a `--primary-gradient` convention built
    from `--primary` → `--primary-active`.
  - Second brand accent: `--tertiary`, `--tertiary-foreground`,
    `--tertiary-soft`, `--tertiary-soft-foreground`.
  - Ink / surface: `--placeholder`, `--surface-subtle`, `--border-subtle`.
  - Extended status: `--positive`, `--positive-foreground`, `--caution`,
    `--caution-foreground`, `--done`.
  - Shape roles: `--radius-pill` (9999px) and `--radius-sheet`.

  Wired into Tailwind (`bg-tertiary`, `bg-primary-soft`, `bg-surface-subtle`,
  `border-border-subtle`, `bg-primary-gradient`, `rounded-pill`, `rounded-sheet`,
  …) and into components as new variants: Button (`soft`, `tertiary`), Badge
  (`tertiary`, `positive`, `caution`, `done`), Card (`subtle`, `tertiary` tones),
  and Separator (`tone="subtle"` hairline).

## 0.2.2

### Patch Changes

- c7d825f: Add `pending` (orange) and `neutral` (gray) status tokens end-to-end (vars in all themes + light/dark, preset utilities), and route status-indicator pending/neutral, presence-indicator offline, and avatar-group offline through them (offline now shares the neutral token). Completes the status token set — no status colors remain hardcoded.

## 0.2.1

### Patch Changes

- 5cfcf9d: feat(tailwind-config): add `info`/`info-foreground` color utilities to the preset

  Maps `info` to the new `--info`/`--info-foreground` CSS variables (mirroring
  the `success`/`warning` nested pattern), so `bg-info`, `text-info`,
  `border-info`, `bg-info/10`, … follow the active theme. The variables are
  defined in the default stylesheet and in every bundled theme (all 6, light
  and dark): light uses `217 91% 60%` (#3B82F6, Tailwind blue-500 —
  pixel-identical to the previously hardcoded `blue-500` info styles); dark
  lightens to `217 91% 65%` to keep contrast sensible on dark surfaces. The
  Flutter package's info token remains #2196F3 (Material blue) — a deliberate
  small cross-framework delta.

## 0.2.0

### Minor Changes

- cdd92bc: Add `success`/`success-foreground` and `warning`/`warning-foreground` color utilities to the preset (mapped to the existing `--success`/`--warning` CSS variables), and make `borderRadius.sm` a fixed `2px` absolute instead of `calc(var(--radius) - 4px)` so small elements (e.g. checkboxes) no longer collapse toward a circle at large `--radius` values. The default theme (`--radius: 0.375rem`) renders pixel-identical `sm` radius as before.

## 0.1.7

### Patch Changes

- 01c7f71: Fix VoicePill and Waveform docs behavior, add inline VoicePill placement and Waveform amplitude control, smooth generated waveform animation, and patch audited dependency versions.

## 0.1.5

### Patch Changes

- 6319dc8: Trigger full publish cycle to synchronize npm latest tag

## 0.1.4

### Patch Changes

- 83cf3d8: fix: resolve core styling, layout, and typography bugs

  - Fixed `app-shell`, `auth-shell`, and `page-shell` factories where `undefined` config values incorrectly overwrote default settings.
  - Added `@tailwindcss/typography` plugin to the `refractionPreset` to ensure proper markdown styling.
  - Upgraded the documentation site's code blocks to use `shiki` for proper syntax highlighting.

## 0.1.3

### Patch Changes

- dabcbd6: chore: force release to update latest npm tags

## 0.1.2

### Patch Changes

- c083c7d: docs: update readme to reflect supported and planned frameworks and trigger a final release test

## 0.1.1

### Patch Changes

- 30d38ee: chore: test new changesets + oidc release workflow
