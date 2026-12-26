'use client'

import { useState } from 'react'
import { CommandInput, type CommandInputProps } from '@refraction-ui/react-command-input'
import { cast, Face, Glyph, type CastMember } from '../cast'
import { Suggestions, type Suggestion } from './suggestions'

interface CommandInputExamplesProps {
  section: 'mentions' | 'commands'
}

const person = (who: CastMember): Suggestion => ({
  word: cast[who].split(' ')[0],
  label: cast[who],
  icon: <Face who={who} />,
})

const LISTS: Record<string, { heading: string; options: Suggestion[] }> = {
  '@': { heading: 'People', options: [person('ada'), person('alan'), person('grace'), person('katherine')] },
  '/': {
    heading: 'Commands',
    options: [
      { word: 'assign', label: 'Assign to…', icon: <Glyph name="people" /> },
      { word: 'due', label: 'Due on…', icon: <Glyph name="calendar" /> },
      { word: 'remind', label: 'Remind me', icon: <Glyph name="bell" /> },
    ],
  },
  '#': {
    heading: 'Projects',
    options: ['Garden', 'Kitchen', 'Holiday'].map((label) => ({
      word: label.toLowerCase(),
      label,
      icon: <Glyph name="folder" />,
    })),
  },
}

/** Width of the list, in rem: near the end of a line it moves left to stay in the field. */
const LIST_WIDTH = 14

const fits = (search: string) => ({ word, label }: Suggestion) =>
  [word, label].some((text) => text.toLowerCase().startsWith(search.toLowerCase()))

/** A field that lists what fits the word at the caret and puts in the one picked. */
export function SuggestingInput(props: CommandInputProps) {
  const [value, setValue] = useState('')

  return (
    <CommandInput
      renderPopover={({ isOpen, trigger, search, position, replace }) => {
        const list = LISTS[trigger]
        const options = list?.options.filter(fits(search)) ?? []
        if (!isOpen || options.length === 0) return null
        return (
          <Suggestions
            heading={list.heading}
            options={options}
            className="absolute z-10 mt-1"
            style={{
              top: position.top,
              left: `max(0px, min(${position.left}px, 100% - ${LIST_WIDTH}rem))`,
              width: `${LIST_WIDTH}rem`,
            }}
            onPick={(word) => replace(`${trigger}${word} `)}
          />
        )
      }}
      {...props}
      value={props.value ?? value}
      onChange={(next) => {
        setValue(next)
        props.onChange?.(next)
      }}
    />
  )
}

const code = 'rounded-sm bg-muted px-1'

/** A name half written, with the people that fit under it. */
export function OpenMention({ className = '' }: { className?: string }) {
  return (
    <div className={className}>
      <CommandInput aria-label="Comment" value="Could you check this, @a" tabIndex={-1} />
      <Suggestions
        heading="People"
        options={[person('ada'), person('alan')]}
        highlighted="Ada"
        className="mt-1.5 w-full"
      />
    </div>
  )
}

export function CommandInputExamples({ section }: CommandInputExamplesProps) {
  if (section === 'mentions') {
    return (
      <div className="grid items-start gap-8 rounded-xl border border-border bg-card p-4 sm:grid-cols-2 sm:p-8">
        {/* A picture of the open list: the real one is there only while somebody types. */}
        <div inert>
          <OpenMention />
        </div>
        <div className="space-y-1.5">
          <SuggestingInput aria-label="Comment" placeholder="Write a comment…" triggers={[{ char: '@' }]} />
          <p className="text-xs text-muted-foreground">
            Your turn: type <code className={code}>@</code> to mention someone.
          </p>
        </div>
      </div>
    )
  }

  if (section === 'commands') {
    return (
      <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
        <div className="max-w-md space-y-1.5">
          <SuggestingInput aria-label="Task" placeholder="Add a task…" triggers={[{ char: '/' }, { char: '#' }]} />
          <p className="text-xs text-muted-foreground">
            Type <code className={code}>/</code> for a command and <code className={code}>#</code> for a project.
          </p>
        </div>
      </div>
    )
  }

  return null
}
