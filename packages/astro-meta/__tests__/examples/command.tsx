import { Command, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList, CommandSeparator } from '@refraction-ui/react-command'

export const groups = (
  <Command>
    <CommandInput placeholder="Search" aria-label="Command" />
    <CommandList>
      <CommandGroup heading="Document">
        <CommandItem value="lock" disabled>
          Lock
        </CommandItem>
        <CommandItem value="rename">Rename</CommandItem>
      </CommandGroup>
      <CommandSeparator />
      <CommandItem value="settings">Settings</CommandItem>
    </CommandList>
  </Command>
)

export const nothing = (
  <Command>
    <CommandInput placeholder="Search" aria-label="Command" />
    <CommandList>
      <CommandEmpty>No command has that name.</CommandEmpty>
    </CommandList>
  </Command>
)
