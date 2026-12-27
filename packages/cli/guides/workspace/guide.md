---
id: workspace
title: Workspace
kind: layout
summary: An editor whose work fills the window (a document, a diagram, a design or code) with tools, side panels, zoom and undo around it.
synonyms: [editor, canvas, diagram editor, document editor, code editor, design tool, full screen tool, inspector]
components: [infinite-canvas, resizable-layout, pane-header, icon-button, avatar-group, live-cursors, shortcuts-dialog, dropdown-menu, dialog, field, empty-state, skeleton]
related: [record, list-detail, actions, states, small-screens]
---

## Use it when

- Somebody works on one thing for minutes or hours, and that thing needs the window: a diagram, a document, a drawing, code.
- What they do changes the thing in place. There is no Save button and no separate edit screen.
- The controls depend on what is selected.

## Use something else when

- People mostly read the thing and change a field now and then: `record`.
- They move between many small items all day: `list-detail`.
- They fill in fields once and send them: `form-page`.
- The work is cards that move between columns: `board`.
- Nobody edits it: `article`.

## Arrangement

The work comes first. At 1440 px wide it has at least 60% of the window with both panels open, and everything except the top bar with both hidden.

1. **Top bar**, 48 px, the full width. Left: back to the list, the switch for the left panel, the name (the page's one `h1`, renamed by pressing it), the saved state. Right: who else is here, version history, the switch for the right panel, a menu with the rest, Share.
2. **The work**, the main region. A drawing or diagram: `InfiniteCanvas`. Code: `CodeEditor` with `EditorTabs` above it. Text: `RichEditor` in a column of 640 to 720 px.
3. **Right panel**, 256 to 420 px: the details of the selection. Nothing selected: the details of the whole thing, never an empty panel.
4. **Left panel**, 208 to 400 px: what is in the thing, as a list of steps, pages, layers or files. Pressing a line selects it and brings it into view. A step's name wraps to 2 lines, in the list and in the diagram; make the nodes big enough that no name in the work is cut off.
5. **Tools**. On a canvas they float, centred, 12 px above the bottom edge. For text they are one 40 px row under the top bar. In order: what the pointer does, undo and redo, then zoom.

Rules for the parts:

- Use `ResizableLayout` with a grab line on both panels. Remember their widths and whether they are open for each person (`persistKey`).
- Hide a panel with its switch in the top bar or `⌘\`. The work keeps its place and its zoom.
- Zoom from 25% to 300% in steps of 1.25 times. Show the percentage; pressing it goes back to 100%. Next to it, a button that fits everything.
- Open with everything in view, but never below 75%: smaller text cannot be read.
- Zoom around the pointer, and around the middle of the canvas for buttons and keys.
- Up to 3 faces of the others who are here, then a number. On a canvas, also their pointers with first names.

## Actions

- The one main button is **Share**, at the right end of the top bar. For somebody who may only look, it is **Ask to edit**.
- Every change is saved by itself within 1 second. The bar says "Saving…", then "Saved". If it fails: "Not saved. Trying again", and the work stays on the screen.
- Undo and redo are buttons and keys. One drag is one change; so is one visit to a text field.
- Delete at once, without a question. Say "“Check the parcel” deleted" with **Undo** for 6 seconds.
- Actions on the selection are at the foot of the right panel: Duplicate, Delete.
- After adding something, go back to the select tool, select the new thing and put the cursor in its name.
- Single keys choose tools (`V` select, `S` step, `C` connect), and do nothing while somebody types. `Esc` puts the tool down, then clears the selection. `?` lists every shortcut in `ShortcutsDialog`.
- Everything the mouse does has a key: `Tab` reaches each thing on the canvas, the arrow keys move it 8 px, and the arrow keys on the empty canvas move the view.

## States

| State | What it shows |
| --- | --- |
| Loading | The bar, both panels and the shape of the work in `Skeleton`. The back button works. No tools yet. |
| Empty | The full editor with a name such as "Untitled diagram". In the middle of the canvas, what to do first and one button: "Add the first step". |
| Error | The bar with the name, then "This diagram did not open", that nothing was lost, **Try again** and a way to the list. |
| View only | A "View only" badge where the saved state was. No drawing tools, undo or delete. Details are text, not disabled fields. Zoom, comments and history stay. People who may edit can check it from the menu: "See it as a viewer". |
| No permission | No editor and no name: say that access is needed, who to ask, and offer **Ask for access**. |
| Offline | Keep editing. The bar says "Offline. Changes are kept on this device". |

No results applies only to a search inside the left panel: "No steps match “label”".

## Small screens

- **768 to 1023 px**: the work takes the full width. The left panel opens over it with a scrim. The right panel opens beside the selection without a scrim, at most 320 px, so the next thing can be pressed.
- **Below 768 px**: do not shrink the editor. Offer what works with a thumb: look, move, zoom, read the details, comment, share. Say so under the name: "View and comment".
- Pressing something opens its details in a sheet from the bottom, at most 60% of the height, and moves the thing above the sheet. The foot of the sheet says "To change this step, open the diagram in a wider window."
- Only zoom stays in the floating tools. The list of steps and the history move to the menu. One finger moves the view, two fingers zoom.
- A text editor is the exception: typing works on a phone, so keep it, with the tools in one row above the keyboard.

## Mistakes

- Wrong: a Save button and "You have unsaved changes". Right: save each change, show "Saved", and keep versions.
- Wrong: the right panel goes blank when nothing is selected. Right: it shows the details of the diagram.
- Wrong: a dialog to change one step. Right: change it in the right panel, with the diagram in view.
- Wrong: 15 tools in a row. Right: 3 to 7 tools, and the rest in the menu or on the selection.
- Wrong: grey, disabled fields for somebody who may only look. Right: plain text and one **Ask to edit** button.
- Wrong: `S` adds a step while somebody types "Send". Right: single keys are ignored in fields, and can be turned off in the settings.
- Wrong: opening a panel resets the zoom. Right: the view changes only when somebody moves it, or while it has never been moved.
- Wrong: the whole editor squeezed into 390 px. Right: view and comment, said in plain words.
