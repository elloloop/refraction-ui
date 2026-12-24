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
} from '@refraction-ui/react-combobox'

interface ComboboxExamplesProps {
  section: 'options' | 'field' | 'composed'
}

const frameworks: ComboboxOption[] = [
  { value: 'next', label: 'Next.js' },
  { value: 'remix', label: 'Remix' },
  { value: 'astro', label: 'Astro' },
  { value: 'nuxt', label: 'Nuxt' },
  { value: 'svelte', label: 'SvelteKit' },
  { value: 'solid', label: 'SolidStart', disabled: true },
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
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-xs space-y-3">
          {/* With the `options` prop and no ComboboxContent children, the
              content auto-renders the input, the mapped items, and the
              empty state — passing explicit children would override that. */}
          <Combobox options={frameworks} value={value} onValueChange={setValue}>
            <ComboboxTrigger aria-label="Framework" placeholder="Select a framework..." />
            <ComboboxContent />
          </Combobox>
          <p className="text-xs text-muted-foreground">
            Selected: <code className="bg-muted px-1 rounded">{value ?? 'none'}</code>
          </p>
        </div>
      </div>
    )
  }

  if (section === 'field') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-xs space-y-2">
          <label htmlFor="topic" className="text-sm font-medium text-foreground">
            Topic
          </label>
          <Combobox options={topics} value={value} onValueChange={setValue}>
            <ComboboxField id="topic" placeholder="Search topics..." />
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
                    <span className="text-xs tabular-nums text-muted-foreground">
                      {topic.books}
                    </span>
                  </ComboboxItem>
                ))}
              </ComboboxList>
              <ComboboxEmpty>No topic matches.</ComboboxEmpty>
            </ComboboxContent>
          </Combobox>
          <p className="text-xs text-muted-foreground">
            Selected: <code className="bg-muted px-1 rounded">{value ?? 'none'}</code>
          </p>
        </div>
      </div>
    )
  }

  if (section === 'composed') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-xs">
          <Combobox defaultValue="remix">
            <ComboboxTrigger aria-label="Framework" placeholder="Select a framework..." />
            <ComboboxContent portal={false}>
              <ComboboxInput placeholder="Search..." />
              <ComboboxList>
                <ComboboxItem value="next" label="Next.js">Next.js</ComboboxItem>
                <ComboboxItem value="remix" label="Remix">Remix</ComboboxItem>
                <ComboboxItem value="astro" label="Astro">Astro</ComboboxItem>
              </ComboboxList>
              <ComboboxEmpty>No match.</ComboboxEmpty>
            </ComboboxContent>
          </Combobox>
        </div>
      </div>
    )
  }

  return null
}
