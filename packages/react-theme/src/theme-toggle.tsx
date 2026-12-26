import * as React from 'react'
import {
  openThemeMenu,
  themeModeForKey,
  themeModes,
  themeToggleCheckClass,
  themeToggleGroupClass,
  themeToggleItemVariants,
  themeToggleLabels,
  themeToggleMenuClass,
  themeToggleMenuItemClass,
  themeToggleRootClass,
  themeToggleTriggerClass,
  type ThemeIcon,
  type ThemeMode,
  type ThemeToggleLabels,
} from '@refraction-ui/theme'
import { cn, directionOf } from '@refraction-ui/shared'
import { useTheme } from './theme-provider.js'

function Icon({ className, children }: { className?: string; children: React.ReactNode }) {
  return (
    <svg
      className={className}
      xmlns="http://www.w3.org/2000/svg"
      width={16}
      height={16}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {children}
    </svg>
  )
}

// Inline, so that the package needs no icon library.
const icons: Record<ThemeIcon, React.ReactNode> = {
  sun: (
    <Icon>
      <circle cx={12} cy={12} r={5} />
      <path d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42" />
    </Icon>
  ),
  moon: (
    <Icon>
      <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
    </Icon>
  ),
  monitor: (
    <Icon>
      <rect x={2} y={3} width={20} height={14} rx={2} ry={2} />
      <path d="M8 21h8M12 17v4" />
    </Icon>
  ),
}

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

export interface ThemeToggleProps {
  className?: string
  /** 'dropdown' shows a menu, 'segmented' shows inline buttons */
  variant?: 'dropdown' | 'segmented'
  /** Translated strings. */
  labels?: Partial<ThemeToggleLabels>
}

interface LookProps {
  className?: string
  labels: ThemeToggleLabels
}

/** Lets a visitor choose light, dark or what their system says. Needs a `ThemeProvider` above it. */
export function ThemeToggle({ className, variant = 'segmented', labels }: ThemeToggleProps) {
  const Look = variant === 'segmented' ? SegmentedToggle : DropdownToggle
  return <Look className={className} labels={{ ...themeToggleLabels, ...labels }} />
}

function SegmentedToggle({ className, labels }: LookProps) {
  const { mode, setMode } = useTheme()

  // One tab stop, the chosen segment; the arrow keys move the choice and the focus together.
  const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    const next = themeModeForKey(mode, event.key, { rtl: directionOf(event.currentTarget) === 'rtl' })
    if (!next) return
    event.preventDefault()
    setMode(next)
    event.currentTarget.querySelector<HTMLElement>(`[data-mode="${next}"]`)?.focus()
  }

  return (
    <div role="radiogroup" aria-label={labels.theme} className={cn(themeToggleGroupClass, className)} onKeyDown={handleKeyDown}>
      {themeModes.map(({ value, icon }) => (
        <button
          key={value}
          type="button"
          role="radio"
          aria-checked={mode === value}
          aria-label={labels[value]}
          tabIndex={mode === value ? 0 : -1}
          data-mode={value}
          className={themeToggleItemVariants({ checked: mode === value ? 'true' : 'false' })}
          onClick={() => setMode(value)}
        >
          {icons[icon]}
        </button>
      ))}
    </div>
  )
}

function DropdownToggle({ className, labels }: LookProps) {
  const { mode, setMode } = useTheme()
  const [open, setOpen] = React.useState(false)
  const triggerRef = React.useRef<HTMLButtonElement>(null)
  const menuRef = React.useRef<HTMLDivElement>(null)
  const menuId = React.useId()

  useIsomorphicLayoutEffect(() => {
    if (!open || !menuRef.current || !triggerRef.current) return
    return openThemeMenu(menuRef.current, triggerRef.current, () => setOpen(false))
  }, [open])

  return (
    <div className={cn(themeToggleRootClass, className)}>
      <button
        ref={triggerRef}
        type="button"
        aria-label={labels.toggle}
        aria-haspopup="menu"
        aria-expanded={open}
        aria-controls={open ? menuId : undefined}
        className={themeToggleTriggerClass}
        onClick={() => setOpen(!open)}
      >
        {icons[themeModes.find(({ value }) => value === mode)?.icon ?? 'monitor']}
      </button>
      {open && (
        <div ref={menuRef} id={menuId} role="menu" aria-label={labels.theme} className={themeToggleMenuClass}>
          {themeModes.map(({ value, icon }) => (
            <button
              key={value}
              type="button"
              role="menuitemradio"
              aria-checked={mode === value}
              tabIndex={-1}
              className={themeToggleMenuItemClass}
              onClick={() => {
                setMode(value)
                setOpen(false)
                triggerRef.current?.focus()
              }}
            >
              {icons[icon]}
              {labels[value]}
              <Icon className={themeToggleCheckClass}>
                <path d="M20 6 9 17l-5-5" />
              </Icon>
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
