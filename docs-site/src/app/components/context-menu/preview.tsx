import {
  ContextMenu,
  ContextMenuItem,
  ContextMenuSeparator,
  ContextMenuShortcut,
  ContextMenuSub,
  ContextMenuSubTrigger,
  contextMenuContentVariants,
} from '@refraction-ui/react-context-menu'

/** What the components page shows for ContextMenu: its surface drawn in place, open. */
export default function Preview() {
  return (
    <ContextMenu>
      <div role="menu" aria-label="Message actions" className={`${contextMenuContentVariants()} w-52`}>
        <ContextMenuItem>
          Reply<ContextMenuShortcut>R</ContextMenuShortcut>
        </ContextMenuItem>
        <ContextMenuItem data-highlighted="">
          Copy text<ContextMenuShortcut>⌘C</ContextMenuShortcut>
        </ContextMenuItem>
        <ContextMenuSub>
          <ContextMenuSubTrigger>Move to</ContextMenuSubTrigger>
        </ContextMenuSub>
        <ContextMenuSeparator />
        <ContextMenuItem variant="destructive">
          Delete message<ContextMenuShortcut>⌫</ContextMenuShortcut>
        </ContextMenuItem>
      </div>
    </ContextMenu>
  )
}
