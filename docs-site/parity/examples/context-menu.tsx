import * as React from 'react'
import {
  ContextMenu,
  ContextMenuCheckboxItem,
  ContextMenuContent,
  ContextMenuItem,
  ContextMenuLabel,
  ContextMenuRadioGroup,
  ContextMenuRadioItem,
  ContextMenuSeparator,
  ContextMenuShortcut,
  ContextMenuSub,
  ContextMenuSubContent,
  ContextMenuSubTrigger,
  ContextMenuTrigger,
} from '@refraction-ui/react-context-menu'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const Area = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(function Area({ className, ...props }, ref) {
  return (
    <div
      ref={ref}
      tabIndex={0}
      {...props}
      className={`flex h-24 w-60 items-center justify-center rounded-md border border-border text-[0.875rem] leading-5 focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px] ${className ?? ''}`}
    >
      Message
    </div>
  )
})

const Actions = () => (
  <ContextMenu>
    <ContextMenuTrigger asChild>
      <Area />
    </ContextMenuTrigger>
    <ContextMenuContent aria-label="Message actions">
      <ContextMenuItem><Plus />Reply<ContextMenuShortcut>R</ContextMenuShortcut></ContextMenuItem>
      <ContextMenuItem><Mail />Forward<ContextMenuShortcut>F</ContextMenuShortcut></ContextMenuItem>
      <ContextMenuItem disabled>Edit</ContextMenuItem>
      <ContextMenuSub>
        <ContextMenuSubTrigger>Move to</ContextMenuSubTrigger>
        <ContextMenuSubContent aria-label="Move to">
          <ContextMenuItem>Archive</ContextMenuItem>
          <ContextMenuItem>Later</ContextMenuItem>
        </ContextMenuSubContent>
      </ContextMenuSub>
      <ContextMenuSeparator />
      <ContextMenuItem variant="destructive">Delete</ContextMenuItem>
    </ContextMenuContent>
  </ContextMenu>
)

function Choices() {
  const [ruler, setRuler] = React.useState(true)
  const [comments, setComments] = React.useState(false)
  const [zoom, setZoom] = React.useState('100')
  return (
    <ContextMenu>
      <ContextMenuTrigger asChild>
        <Area />
      </ContextMenuTrigger>
      <ContextMenuContent aria-label="View">
        <ContextMenuCheckboxItem checked={ruler} onCheckedChange={setRuler}>Ruler</ContextMenuCheckboxItem>
        <ContextMenuCheckboxItem checked={comments} onCheckedChange={setComments}>Comments</ContextMenuCheckboxItem>
        <ContextMenuSeparator />
        <ContextMenuLabel inset>Zoom</ContextMenuLabel>
        <ContextMenuRadioGroup value={zoom} onValueChange={setZoom}>
          <ContextMenuRadioItem value="100">Whole page</ContextMenuRadioItem>
          <ContextMenuRadioItem value="50">Half</ContextMenuRadioItem>
        </ContextMenuRadioGroup>
      </ContextMenuContent>
    </ContextMenu>
  )
}

const examples: Examples = {
  actions: () => (
    <div>
      <Actions />
    </div>
  ),
  choices: () => (
    <div>
      <Choices />
    </div>
  ),
  corner: () => (
    <div className="flex justify-end" style={{ paddingTop: 640 }}>
      <Actions />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Actions />
    </div>
  ),
}
export default examples
