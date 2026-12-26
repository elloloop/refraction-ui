import { Button } from '@refraction-ui/react-button'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@refraction-ui/react-dropdown-menu'
import type { Pair } from '../to-astro'

const menu = (defaultOpen: boolean, isPlain = false) => (
  <DropdownMenu defaultOpen={defaultOpen}>
    {isPlain ? (
      <DropdownMenuTrigger className="rounded-md border px-3">Actions</DropdownMenuTrigger>
    ) : (
      <DropdownMenuTrigger asChild>
        <Button variant="outline">Actions</Button>
      </DropdownMenuTrigger>
    )}
    <DropdownMenuContent align={isPlain ? 'end' : 'start'}>
      <DropdownMenuLabel>Project</DropdownMenuLabel>
      <DropdownMenuItem>Rename</DropdownMenuItem>
      <DropdownMenuItem disabled>Move</DropdownMenuItem>
      <DropdownMenuSeparator />
      <DropdownMenuItem variant="destructive">Archive</DropdownMenuItem>
    </DropdownMenuContent>
  </DropdownMenu>
)

const pair = (defaultOpen: boolean, isPlain?: boolean): Pair => ({
  react: menu(defaultOpen, isPlain),
  astro: menu(defaultOpen, isPlain),
  unwrap: '[data-rfr-dropdown-menu]',
  floats: true,
})

export default pair(true)

export const closed = pair(false)

export const plainTrigger = pair(true, true)
