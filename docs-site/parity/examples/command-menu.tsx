import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Command, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList, CommandShortcut } from '@refraction-ui/react-command'
import { Popover, PopoverContent, PopoverTrigger } from '@refraction-ui/react-popover'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const Menu = ({ dir }: { dir?: 'rtl' }) => {
  const [open, setOpen] = React.useState(false)
  const [last, setLast] = React.useState('Nothing chosen')
  const choose = (name: string) => () => {
    setLast(`Chose ${name}`)
    setOpen(false)
  }
  return (
    <div dir={dir} className="flex w-80 flex-col items-start gap-4">
      <p>{last}</p>
      <Popover open={open} onOpenChange={setOpen}>
        <PopoverTrigger asChild>
          <Button variant="outline">Open menu</Button>
        </PopoverTrigger>
        <PopoverContent dir={dir} aria-label="Commands" align="start" className="w-80 p-0">
          <Command>
            <CommandInput placeholder="Type a command or search..." />
            <CommandList>
              <CommandEmpty>No results found.</CommandEmpty>
              <CommandGroup heading="Suggestions">
                <CommandItem value="Calendar" onSelect={choose('Calendar')}><Plus />Calendar</CommandItem>
                <CommandItem value="Search people" onSelect={choose('Search people')}><Mail />Search people</CommandItem>
              </CommandGroup>
              <CommandGroup heading="Settings">
                <CommandItem value="Profile" onSelect={choose('Profile')}>Profile<CommandShortcut>⌘P</CommandShortcut></CommandItem>
                <CommandItem value="Billing" disabled onSelect={choose('Billing')}>Billing<CommandShortcut>⌘B</CommandShortcut></CommandItem>
                <CommandItem value="Settings" onSelect={choose('Settings')}>Settings<CommandShortcut>⌘S</CommandShortcut></CommandItem>
              </CommandGroup>
            </CommandList>
          </Command>
        </PopoverContent>
      </Popover>
    </div>
  )
}

const examples: Examples = {
  popover: () => <Menu />,
  rtl: () => <Menu dir="rtl" />,
}

export default examples
