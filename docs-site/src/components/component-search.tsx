'use client'

import { useEffect, useMemo, useState } from 'react'
import { useRouter } from 'next/navigation'
import { CommandDialog, type CommandDialogGroupData } from '@refraction-ui/react-command-dialog'
import { KeyLegend } from '@refraction-ui/react-keycap'
import { categories, components, hrefOf, searchCatalog } from '@/app/components/catalog'
import { guides, hrefOf as hrefOfGuide, layouts, rules, searchGuides, type Guide } from '@/app/layouts/guides'
import { Icon } from './icons'

const row = (component: (typeof components)[number]) => ({
  id: component.slug,
  label: component.name,
  description: component.about,
})

// A layout and a component can have the same name, such as conversation.
const GUIDE = 'guide:'

const guideRow = ({ id, title, summary }: Guide) => ({ id: `${GUIDE}${id}`, label: title, description: summary })

const everything: CommandDialogGroupData[] = [
  ...categories.map((category) => ({
    id: category.id,
    heading: category.name,
    items: category.components.map(row),
  })),
  { id: 'layouts', heading: 'Layouts', items: layouts.map(guideRow) },
  { id: 'rules', heading: 'Rules for arranging a product', items: rules.map(guideRow) },
]

const found = (query: string): CommandDialogGroupData[] =>
  [
    { id: 'found', heading: 'Components', items: searchCatalog(query).map(({ component }) => row(component)) },
    { id: 'found-guides', heading: 'Layouts and rules', items: searchGuides(query).map(guideRow) },
  ].filter(({ items }) => items.length)

const hrefOfRow = (id: string) => {
  if (id.startsWith(GUIDE)) return hrefOfGuide(guides.find((guide) => GUIDE + guide.id === id)!)
  return hrefOf(components.find(({ slug }) => slug === id)!)
}

/** Finds a component, a layout or a rule from any page. */
export function ComponentSearch() {
  const router = useRouter()
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')

  const groups = useMemo(() => (query.trim() ? found(query) : everything), [query])

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      const { target } = event
      const typing =
        target instanceof HTMLElement &&
        (target.isContentEditable || target.closest('input, textarea, select, [role="textbox"], [role="dialog"]'))
      if (event.key !== '/' || event.metaKey || event.ctrlKey || event.altKey || typing || event.defaultPrevented) return
      event.preventDefault()
      setOpen(true)
    }
    document.addEventListener('keydown', onKeyDown)
    return () => document.removeEventListener('keydown', onKeyDown)
  }, [])

  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(true)}
        aria-label="Search components and layouts"
        className="inline-flex h-9 items-center gap-2 rounded-[var(--button-radius)] border border-border bg-background px-2.5 text-sm text-muted-foreground transition-colors hover:bg-muted hover:text-foreground md:w-52 lg:max-xl:w-auto"
      >
        <Icon name="search" />
        <span className="hidden flex-1 text-left md:inline lg:max-xl:hidden">Search</span>
        <span aria-hidden="true" className="hidden gap-0.5 text-xs md:flex">
          <KeyLegend word="Mod" />
          <KeyLegend word="K" />
        </span>
      </button>
      <CommandDialog
        open={open}
        onOpenChange={setOpen}
        groups={groups}
        onQueryChange={setQuery}
        onSelect={({ id }) => router.push(hrefOfRow(id))}
        className="site-search"
        title="Search components and layouts"
        placeholder="What are you looking for?"
        emptyLabel="Nothing by that name. Try what it does, such as pick a date."
      />
    </>
  )
}
