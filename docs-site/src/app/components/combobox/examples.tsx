'use client'

import { useState } from 'react'
import {
  Combobox,
  ComboboxTrigger,
  ComboboxField,
  ComboboxContent,
  ComboboxInput,
  ComboboxList,
  ComboboxItem,
  ComboboxMatch,
  ComboboxEmpty,
  type ComboboxOption,
  type ComboboxTriggerProps,
} from '@refraction-ui/react-combobox'
import { cast, Face, type CastMember } from '../cast'

interface ComboboxExamplesProps {
  section: 'options' | 'field' | 'composed' | 'states'
}

const frame = 'rounded-xl border border-border bg-card p-4 sm:p-8'

const cities: ComboboxOption[] = [
  { value: 'amsterdam', label: 'Amsterdam' },
  { value: 'barcelona', label: 'Barcelona' },
  { value: 'copenhagen', label: 'Copenhagen' },
  { value: 'dublin', label: 'Dublin' },
  { value: 'edinburgh', label: 'Edinburgh' },
  { value: 'florence', label: 'Florence' },
  { value: 'geneva', label: 'Geneva', disabled: true },
  { value: 'helsinki', label: 'Helsinki' },
  { value: 'lisbon', label: 'Lisbon' },
  { value: 'prague', label: 'Prague' },
  { value: 'stockholm', label: 'Stockholm' },
  { value: 'vienna', label: 'Vienna' },
]

const people: { value: CastMember; label: string; team: string }[] = [
  { value: 'ada', label: cast.ada, team: 'Research' },
  { value: 'grace', label: cast.grace, team: 'Compilers' },
  { value: 'katherine', label: cast.katherine, team: 'Flight' },
  { value: 'margaret', label: cast.margaret, team: 'Software' },
]

const topics = [
  { value: 'archaeology', label: 'Archaeology', books: 84 },
  { value: 'architecture', label: 'Architecture', books: 131 },
  { value: 'astronomy', label: 'Astronomy', books: 96 },
  { value: 'botany', label: 'Botany', books: 57 },
  { value: 'ceramics', label: 'Ceramics', books: 23 },
  { value: 'chemistry', label: 'Chemistry', books: 142 },
  { value: 'cooking', label: 'Cooking', books: 318 },
  { value: 'gardening', label: 'Gardening', books: 205 },
  { value: 'geology', label: 'Geology', books: 61 },
  { value: 'history', label: 'History', books: 540 },
  { value: 'marine-biology', label: 'Marine biology', books: 38 },
  { value: 'music', label: 'Music', books: 276 },
  { value: 'photography', label: 'Photography', books: 112 },
  { value: 'poetry', label: 'Poetry', books: 187 },
  { value: 'sailing', label: 'Sailing', books: 19 },
  { value: 'weaving', label: 'Weaving', books: 14 },
]

export function ComboboxExamples({ section }: ComboboxExamplesProps) {
  const [value, setValue] = useState<string>()

  if (section === 'options') {
    return (
      <div className={frame}>
        <div className="flex max-w-xs flex-col gap-1.5">
          <span id="city-label" className="text-sm font-medium text-foreground">
            City
          </span>
          <Combobox options={cities} value={value} onValueChange={setValue}>
            <ComboboxTrigger aria-labelledby="city-label" placeholder="Choose a city" />
            <ComboboxContent>
              <ComboboxInput placeholder="Search cities…" />
              <ComboboxList />
              <ComboboxEmpty>No city matches.</ComboboxEmpty>
            </ComboboxContent>
          </Combobox>
        </div>
      </div>
    )
  }

  if (section === 'field') {
    return (
      <div className={frame}>
        <div className="flex max-w-xs flex-col gap-1.5">
          <label htmlFor="topic" className="text-sm font-medium text-foreground">
            Topic
          </label>
          <Combobox options={topics} value={value} onValueChange={setValue}>
            <ComboboxField id="topic" placeholder="Search topics…" />
            <ComboboxContent>
              <ComboboxList>
                {topics.map((topic) => (
                  <ComboboxItem
                    key={topic.value}
                    value={topic.value}
                    label={topic.label}
                    className="justify-between gap-4"
                  >
                    <ComboboxMatch text={topic.label} />
                    <span className="text-xs tabular-nums text-muted-foreground [[data-highlighted]>&]:text-inherit">
                      {topic.books}
                    </span>
                  </ComboboxItem>
                ))}
              </ComboboxList>
              <ComboboxEmpty>No topic matches.</ComboboxEmpty>
            </ComboboxContent>
          </Combobox>
          <p className="text-xs text-muted-foreground">
            Selected: <code className="rounded-sm bg-muted px-1 font-mono text-xs text-foreground">{value ?? 'none'}</code>
          </p>
        </div>
      </div>
    )
  }

  if (section === 'composed') {
    return <PersonPicker />
  }

  return (
    <div className={`${frame} grid gap-x-6 gap-y-5 sm:grid-cols-3`}>
      <State id="small" label="Small" size="sm" />
      <State id="default" label="Default" size="default" />
      <State id="large" label="Large" size="lg" />
      <State id="invalid" label="Invalid" placeholder="Choose a city" aria-invalid note="Choose a city to go on." />
      <State id="disabled" label="Disabled" disabled />
    </div>
  )
}

function PersonPicker() {
  const [person, setPerson] = useState<string>('grace')
  const chosen = people.find(({ value }) => value === person)!
  return (
    <div className={frame}>
      <div className="flex max-w-xs flex-col gap-1.5">
        <span id="reviewer-label" className="text-sm font-medium text-foreground">
          Reviewer
        </span>
        <Combobox options={people} value={person} onValueChange={setPerson}>
          <ComboboxTrigger aria-labelledby="reviewer-label">
            <span className="flex items-center gap-2">
              <Face who={chosen.value} />
              <span className="truncate">{chosen.label}</span>
            </span>
          </ComboboxTrigger>
          <ComboboxContent portal={false}>
            <ComboboxInput placeholder="Search people…" />
            <ComboboxList>
              {people.map(({ value, label, team }) => (
                <ComboboxItem key={value} value={value} label={label}>
                  <Face who={value} />
                  <span className="min-w-0 flex-1 truncate">
                    <ComboboxMatch text={label} />
                  </span>
                  <span className="text-xs font-normal text-muted-foreground [[data-highlighted]>&]:text-inherit">
                    {team}
                  </span>
                </ComboboxItem>
              ))}
            </ComboboxList>
            <ComboboxEmpty>Nobody by that name.</ComboboxEmpty>
          </ComboboxContent>
        </Combobox>
      </div>
    </div>
  )
}

function State({
  id,
  label,
  note,
  disabled,
  ...trigger
}: { id: string; label: string; note?: string; disabled?: boolean } & Pick<
  ComboboxTriggerProps,
  'size' | 'placeholder' | 'aria-invalid'
>) {
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <span id={`combobox-${id}`} className="text-sm font-medium text-foreground">
        {label}
      </span>
      <Combobox options={cities} defaultValue={note ? undefined : 'barcelona'} disabled={disabled}>
        <ComboboxTrigger
          {...trigger}
          aria-labelledby={`combobox-${id}`}
          aria-describedby={note ? `combobox-${id}-note` : undefined}
        />
        <ComboboxContent />
      </Combobox>
      {note && (
        <p id={`combobox-${id}-note`} className="text-xs text-destructive-text">
          {note}
        </p>
      )}
    </div>
  )
}
