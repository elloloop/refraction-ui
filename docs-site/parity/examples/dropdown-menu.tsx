import * as React from 'react'
import {
  DropdownMenu,
  DropdownMenuCheckboxItem,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuSeparator,
  DropdownMenuShortcut,
  DropdownMenuSub,
  DropdownMenuSubContent,
  DropdownMenuSubTrigger,
  DropdownMenuTrigger,
} from '@refraction-ui/react-dropdown-menu'
import { Button } from '@refraction-ui/react-button'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const Actions = ({ name = 'Actions', align, disabled }: { name?: string; align?: 'start' | 'center' | 'end'; disabled?: boolean }) => (
  <DropdownMenu>
    <DropdownMenuTrigger asChild>
      <Button variant="outline" disabled={disabled}>{name}</Button>
    </DropdownMenuTrigger>
    <DropdownMenuContent aria-label={name} align={align} className="w-56">
      <DropdownMenuLabel>Document</DropdownMenuLabel>
      <DropdownMenuItem><Plus />New copy<DropdownMenuShortcut>Ctrl+D</DropdownMenuShortcut></DropdownMenuItem>
      <DropdownMenuItem><Mail />Email<DropdownMenuShortcut>Ctrl+E</DropdownMenuShortcut></DropdownMenuItem>
      <DropdownMenuItem disabled>Publish</DropdownMenuItem>
      <DropdownMenuItem>Rename</DropdownMenuItem>
      <DropdownMenuSeparator />
      <DropdownMenuItem variant="destructive">Delete</DropdownMenuItem>
    </DropdownMenuContent>
  </DropdownMenu>
)

function Choices() {
  const [ruler, setRuler] = React.useState(true)
  const [comments, setComments] = React.useState(false)
  const [zoom, setZoom] = React.useState('100')
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="outline">View</Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent aria-label="View" className="w-56">
        <DropdownMenuCheckboxItem checked={ruler} onCheckedChange={setRuler}>Ruler</DropdownMenuCheckboxItem>
        <DropdownMenuCheckboxItem checked={comments} onCheckedChange={setComments}>Comments</DropdownMenuCheckboxItem>
        <DropdownMenuSeparator />
        <DropdownMenuGroup>
          <DropdownMenuLabel inset>Zoom</DropdownMenuLabel>
          <DropdownMenuRadioGroup value={zoom} onValueChange={setZoom}>
            <DropdownMenuRadioItem value="100">Whole page</DropdownMenuRadioItem>
            <DropdownMenuRadioItem value="50">Half</DropdownMenuRadioItem>
          </DropdownMenuRadioGroup>
        </DropdownMenuGroup>
        <DropdownMenuSeparator />
        <DropdownMenuSub>
          <DropdownMenuSubTrigger inset>Export</DropdownMenuSubTrigger>
          <DropdownMenuSubContent>
            <DropdownMenuItem>As text</DropdownMenuItem>
            <DropdownMenuItem>As a picture</DropdownMenuItem>
          </DropdownMenuSubContent>
        </DropdownMenuSub>
        <DropdownMenuItem inset>Print</DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

const examples: Examples = {
  actions: () => (
    <div>
      <Actions />
    </div>
  ),
  plain: () => (
    <div>
      <DropdownMenu>
        <DropdownMenuTrigger asChild>
          <Button variant="outline">Move</Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent aria-label="Move">
          <DropdownMenuItem>Up</DropdownMenuItem>
          <DropdownMenuItem>Down</DropdownMenuItem>
          <DropdownMenuItem>To the archive of finished work from earlier years</DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>
    </div>
  ),
  choices: () => (
    <div>
      <Choices />
    </div>
  ),
  aligns: () => (
    <div className="flex flex-col items-center gap-3">
      <Actions name="Centre" align="center" />
      <Actions name="End" align="end" />
    </div>
  ),
  bottom: () => (
    <div style={{ paddingTop: 640 }}>
      <Actions />
    </div>
  ),
  disabled: () => (
    <div>
      <Actions disabled />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Choices />
    </div>
  ),
}
export default examples
