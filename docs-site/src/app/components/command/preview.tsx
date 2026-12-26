import { Command, CommandGroup, CommandInput, CommandItem, CommandList } from '@refraction-ui/react-command'
import { menuShortcutClass } from '@refraction-ui/react-dropdown-menu'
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
            <span className={menuShortcutClass}>⌘R</span>
          </CommandItem>
          <CommandItem value="duplicate">
            <CopyIcon />
            Duplicate
            <span className={menuShortcutClass}>⌘D</span>
          </CommandItem>
          <CommandItem value="settings">
            <SettingsIcon />
            Settings
            <span className={menuShortcutClass}>⌘,</span>
          </CommandItem>
        </CommandGroup>
      </CommandList>
    </Command>
  )
}
