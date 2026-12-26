import { Command, CommandGroup, CommandInput, CommandItem, CommandList, CommandShortcut } from '@refraction-ui/react-command'
import { CopyIcon, PencilIcon, SettingsIcon } from '../dropdown-menu/icons'
import { paletteClass } from './palette'

/** What the components page shows for Command: a short palette, in place. */
export default function Preview() {
  return (
    <Command className={`${paletteClass} h-auto w-64`}>
      <CommandInput placeholder="Type a command…" aria-label="Command" />
      <CommandList>
        <CommandGroup heading="Document">
          <CommandItem value="rename">
            <PencilIcon />
            Rename
            <CommandShortcut>⌘R</CommandShortcut>
          </CommandItem>
          <CommandItem value="duplicate">
            <CopyIcon />
            Duplicate
            <CommandShortcut>⌘D</CommandShortcut>
          </CommandItem>
          <CommandItem value="settings">
            <SettingsIcon />
            Settings
            <CommandShortcut>⌘,</CommandShortcut>
          </CommandItem>
        </CommandGroup>
      </CommandList>
    </Command>
  )
}
