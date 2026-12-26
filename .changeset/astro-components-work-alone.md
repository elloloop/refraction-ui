---
"@refraction-ui/astro": minor
---

Astro components that work by themselves

- Components that could only be reached through a deep path can be imported by name: `Accordion`, `Badge`, `Calendar`, `Card`, `Carousel`, `Checkbox`, `Command`, `DataTable`, `Dialog`, `DropdownMenu`, `Input`, `Select`, `Table`, `Tabs`, `Toast`, `Tooltip`, `Wizard` and their parts.
- **Changed:** `Pagination` without `page` moves by itself, and starts at `defaultPage`. With `page` it only sends `rfr-page-change`, as before. `InfiniteCanvas` without `zoom`, `x` and `y` pans and zooms.
- `Wizard`, `SlotPicker`, `SortableList`, `KanbanBoard`, `GraphView` and `FlowEditor` send events when the user does something, such as `rfr-wizard-step`, `rfr-slot-change` and `rfr-reorder`. The events that were there keep their names.
- **Changed:** Some internal `data-rfr-*` attributes are gone, such as `data-rfr-select-item-value` and `data-rfr-dialog-modal`. Use the events instead.
- `Callout` and `Toast` have a slot `icon`, `Input` has `leadingIcon`, and the triggers of `Dialog` and `DropdownMenu` take `asChild`.
- `DataTable` draws what the `cell` of a column gives, which it left out before, and takes `getRowProps`. `FlowEditor` takes `renderNode`. Each gives text or an Astro component, and so may the `icon` of a `Sidebar` item.
