import * as React from 'react'
import { CommandInput, type CommandInputProps } from '@refraction-ui/react-command-input'
import type { Examples } from '../main'

const Field = ({ hint, initial = '', ...props }: { hint: string; initial?: string } & CommandInputProps) => {
  const [value, setValue] = React.useState(initial)
  return <CommandInput aria-label={hint} placeholder={hint} value={value} onChange={setValue} {...props} />
}

const Mention = ({ hint }: { hint: string }) => {
  const [last, setLast] = React.useState('Nothing yet')
  return (
    <>
      <Field
        hint={hint}
        triggers={[{ char: '@' }]}
        popoverWidth={224}
        onCommandCommit={(trigger, search) => setLast(`Chosen ${trigger}${search}`)}
        onCommandCancel={() => setLast('Given up')}
        renderPopover={({ isOpen, trigger, search, position }) =>
          isOpen && (
            <div
              className="absolute z-10 mt-1 w-56 rounded-md border border-border bg-popover p-2 text-popover-foreground shadow-md"
              style={{ top: position.top, left: position.left, fontSize: 14, lineHeight: '20px' }}
            >
              People for {trigger}{search}
            </div>
          )
        }
      />
      <p className="mt-16">{last}</p>
    </>
  )
}

const column = 'flex w-80 flex-col gap-4'
const long = 'Could you look at the notes again before Friday, and tell Grace Hopper which of the tables still need a second pass?'

const examples: Examples = {
  empty: () => <div className={column}><Field hint="Write a comment" /></div>,
  filled: () => <div className={column}><Field hint="Write a comment" initial={long} /></div>,
  disabled: () => (
    <div className={column}>
      <Field hint="Comment is closed" disabled />
      <Field hint="Reply" initial="Ship it" disabled />
    </div>
  ),
  invalid: () => <div className={column}><Field hint="Write a comment" initial="Too short" aria-invalid /></div>,
  mention: () => <div className="w-80"><Mention hint="Write a comment" /></div>,
  rtl: () => <div dir="rtl" className="w-80"><Mention hint="اكتب تعليقا" /></div>,
}

export default examples
