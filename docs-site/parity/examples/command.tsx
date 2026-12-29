import * as React from 'react'
import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
  CommandSeparator,
  CommandShortcut,
} from '@refraction-ui/react-command'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const Box = ({ children, dir }: { children: React.ReactNode; dir?: 'rtl' }) => (
  <div dir={dir} className="w-80">{children}</div>
)

const Grouped = () => (
  <Command>
    <CommandInput />
    <CommandList>
      <CommandEmpty>No results found.</CommandEmpty>
      <CommandGroup heading="Suggestions">
        <CommandItem value="Calendar"><Plus />Calendar</CommandItem>
        <CommandItem value="Calculator"><Mail />Calculator<CommandShortcut>⌘C</CommandShortcut></CommandItem>
      </CommandGroup>
      <CommandGroup heading="Settings">
        <CommandItem value="Profile">Profile<CommandShortcut>⌘P</CommandShortcut></CommandItem>
        <CommandItem value="Billing" disabled>Billing<CommandShortcut>⌘B</CommandShortcut></CommandItem>
        <CommandItem>Keyboard</CommandItem>
      </CommandGroup>
    </CommandList>
  </Command>
)

const files = ['New file', 'Open file', 'Rename', 'Delete']

const examples: Examples = {
  grouped: () => <Box><Grouped /></Box>,
  plain: () => (
    <Box>
      <Command>
        <CommandInput placeholder="Search files" />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup>
            {files.map((file) => <CommandItem key={file}>{file}</CommandItem>)}
          </CommandGroup>
        </CommandList>
      </Command>
    </Box>
  ),
  separators: () => (
    <Box>
      <Command>
        <CommandInput />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup heading="File">
            <CommandItem>New file</CommandItem>
            <CommandItem>Rename</CommandItem>
          </CommandGroup>
          <CommandSeparator />
          <CommandGroup heading="View">
            <CommandItem>Reload window</CommandItem>
            <CommandItem>Zoom in</CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>
    </Box>
  ),
  scrolls: () => (
    <Box>
      <Command>
        <CommandInput />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup heading="Chapters">
            {Array.from({ length: 14 }, (_, i) => <CommandItem key={i}>{`Chapter ${i + 1}`}</CommandItem>)}
          </CommandGroup>
        </CommandList>
      </Command>
    </Box>
  ),
  'long-text': () => (
    <Box>
      <Command>
        <CommandInput placeholder="Type the name of a command that you want to run now" />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup heading="A very long heading of a group that does not fit on one line of the palette">
            <CommandItem value="long"><Mail />Send the quarterly report to everybody in the whole department<CommandShortcut>⌘⇧S</CommandShortcut></CommandItem>
            <CommandItem value="unbroken"><Plus />Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious</CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>
    </Box>
  ),
  empty: () => (
    <Box>
      <Command>
        <CommandInput />
        <CommandList>
          <CommandEmpty>Nothing here yet.</CommandEmpty>
        </CommandList>
      </Command>
    </Box>
  ),
  'in-box': () => (
    <div className="h-96 w-80"><Grouped /></div>
  ),
  rtl: () => (
    <Box dir="rtl">
      <Command>
        <CommandInput placeholder="ابحث عن أمر" />
        <CommandList>
          <CommandEmpty>لا توجد نتائج</CommandEmpty>
          <CommandGroup heading="اقتراحات">
            <CommandItem value="calendar"><Plus />التقويم<CommandShortcut>⌘K</CommandShortcut></CommandItem>
            <CommandItem value="mail"><Mail />البريد</CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>
    </Box>
  ),
}

export default examples
