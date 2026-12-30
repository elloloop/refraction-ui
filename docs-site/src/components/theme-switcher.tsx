'use client'

import { useEffect, useId, useRef, useState } from 'react'
import { CUSTOM_THEME, chooseSiteTheme, siteThemes, themeName, themeSamplesCSS, useSiteTheme } from '@/lib/site-theme'
import { Icon } from './icons'

/** Three colours of a theme, cut at the angle of the mark. */
function Swatch({ themeKey, className = '' }: { themeKey: string; className?: string }) {
  return (
    <span
      data-theme-sample={themeKey}
      className={`flex h-5 w-8 shrink-0 overflow-hidden rounded-[4px] border border-border bg-background ${className}`}
    >
      <span className="-ml-1 h-full w-4 -skew-x-[16deg] bg-primary" />
      <span className="h-full w-1.5 -skew-x-[16deg] bg-primary/40" />
    </span>
  )
}

export function ThemeSwitcher() {
  const active = useSiteTheme()
  // A pasted theme is among the others while the site is drawn in it.
  const choices = [
    ...siteThemes.map(({ key }) => key),
    ...(active === CUSTOM_THEME ? [CUSTOM_THEME] : []),
  ]
  const [open, setOpen] = useState(false)
  const root = useRef<HTMLDivElement>(null)
  const trigger = useRef<HTMLButtonElement>(null)
  const list = useRef<HTMLDivElement>(null)
  const listId = useId()

  useEffect(() => {
    if (!open) return
    list.current?.querySelector<HTMLElement>('[aria-selected="true"]')?.focus()
    const outside = (event: PointerEvent) => {
      if (!root.current?.contains(event.target as Node)) setOpen(false)
    }
    document.addEventListener('pointerdown', outside)
    return () => document.removeEventListener('pointerdown', outside)
  }, [open])

  const close = () => {
    setOpen(false)
    trigger.current?.focus()
  }

  const onKeyDown = (event: React.KeyboardEvent) => {
    if (event.key === 'Escape') {
      event.preventDefault()
      close()
      return
    }
    if (event.key === 'Tab') setOpen(false)
    const options = Array.from(list.current?.querySelectorAll<HTMLElement>('[role="option"]') ?? [])
    const at = options.indexOf(document.activeElement as HTMLElement)
    const next = { ArrowDown: at + 1, ArrowUp: at - 1, Home: 0, End: options.length - 1 }[event.key]
    if (next === undefined) return
    event.preventDefault()
    options[(next + options.length) % options.length]?.focus()
  }

  return (
    <div ref={root} className="relative">
      <style dangerouslySetInnerHTML={{ __html: themeSamplesCSS }} />
      <button
        ref={trigger}
        type="button"
        data-testid="theme-switcher"
        onClick={() => setOpen(!open)}
        aria-label={`Theme: ${themeName(active)}`}
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-controls={open ? listId : undefined}
        className="flex h-9 items-center gap-2 rounded-[var(--button-radius)] border border-border bg-background pl-2 pr-2 text-sm font-medium text-foreground transition-colors hover:bg-muted"
      >
        <Swatch themeKey={active} />
        <span className="hidden min-w-[4.5rem] text-left md:inline lg:max-xl:hidden">
          {themeName(active)}
        </span>
        <Icon
          name="chevron"
          width={14}
          height={14}
          className={`text-muted-foreground transition-transform duration-200 motion-reduce:transition-none ${open ? 'rotate-180' : ''}`}
        />
      </button>

      {open && (
        <div
          ref={list}
          id={listId}
          role="listbox"
          aria-label="Theme"
          onKeyDown={onKeyDown}
          className="absolute right-0 top-full z-50 mt-2 w-56 rounded-[var(--card-radius)] border border-border bg-popover p-1.5 text-popover-foreground [box-shadow:var(--shadow-lg)]"
        >
          {choices.map((key) => (
            <button
              key={key}
              type="button"
              role="option"
              aria-selected={key === active}
              tabIndex={-1}
              onClick={() => {
                chooseSiteTheme(key)
                close()
              }}
              className="flex h-10 w-full items-center gap-3 rounded-[calc(var(--radius)-2px)] px-2 text-left text-sm transition-colors hover:bg-muted aria-selected:font-medium"
            >
              <Swatch themeKey={key} />
              <span className="flex-1">{themeName(key)}</span>
              {key === active && <Icon name="check" className="text-primary-text" />}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
