import { Command, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList, CommandSeparator, CommandShortcut } from '@refraction-ui/react-command'
import type { Pair } from '../to-astro'

const several = (
  <Command>
    <CommandInput placeholder="Search" aria-label="Command" />
    <CommandList>
      <CommandGroup heading="Document">
        <CommandItem value="lock" disabled>
          Lock
        </CommandItem>
        <CommandItem value="rename">
          Rename
          <CommandShortcut>⌘R</CommandShortcut>
        </CommandItem>
      </CommandGroup>
      <CommandSeparator />
      <CommandItem value="settings">Settings</CommandItem>
      <CommandEmpty>No results found.</CommandEmpty>
    </CommandList>
  </Command>
)

/** In Astro the text for when nothing is found is there from the start, out of sight. */
export const groups: Pair = { react: several, astro: several, except: '[role=status]:empty, [data-rfr-command-empty][hidden]' }

const empty = (
  <Command>
    <CommandInput placeholder="Search" aria-label="Command" />
    <CommandList>
      <CommandEmpty>No command has that name.</CommandEmpty>
    </CommandList>
  </Command>
)

/** What tells a screen reader of it is put on an Astro page by the script. */
export const nothing: Pair = { react: empty, astro: empty, except: '[role=status]:empty' }
