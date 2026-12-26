import * as React from 'react'
import { ThemeProvider, ThemeToggle } from '@refraction-ui/react-theme'

const meta = { title: 'Utilities/ThemeToggle', component: ThemeToggle }
export default meta

/** Starts from the page's own mode, as these toggles really change it. */
function Themed({ children }: { children: React.ReactNode }) {
  const [mode] = React.useState(() => (document.documentElement.classList.contains('dark') ? ('dark' as const) : ('light' as const)))
  return (
    <ThemeProvider defaultMode={mode} storageKey="rfr-theme-toggle-story">
      {children}
    </ThemeProvider>
  )
}

/** Opens the menu inside it, as a press on its button does. */
function Opened({ children }: { children: React.ReactNode }) {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => ref.current?.querySelector('button')?.click(), [])
  return <div ref={ref} className="flex min-h-40 items-start">{children}</div>
}

export const Segmented = {
  render: () => (
    <Themed>
      <ThemeToggle />
    </Themed>
  ),
}

export const Dropdown = {
  render: () => (
    <Themed>
      <ThemeToggle variant="dropdown" />
    </Themed>
  ),
}

/** Its words in another language, in a menu that is open. */
export const Translated = {
  render: () => (
    <Themed>
      <Opened>
        <ThemeToggle variant="dropdown" labels={{ theme: 'Thème', toggle: 'Changer de thème', light: 'Clair', dark: 'Sombre', system: 'Système' }} />
      </Opened>
    </Themed>
  ),
}

/** Both looks on the page, on a card and at the end of a bar. */
export const Everything = {
  render: () => (
    <Themed>
      <div className="flex max-w-xl flex-col gap-6">
        <div className="flex items-center gap-6">
          <ThemeToggle />
          <ThemeToggle variant="dropdown" />
        </div>
        <div className="flex w-fit items-center gap-6 rounded-[var(--card-radius)] border border-border bg-card p-4">
          <ThemeToggle />
          <ThemeToggle variant="dropdown" />
        </div>
        <div className="flex items-center gap-2 border-b border-border pb-2 text-sm">
          <span>Harbour</span>
          <ThemeToggle variant="dropdown" className="ml-auto" />
        </div>
      </div>
    </Themed>
  ),
}

export const Open = {
  render: () => (
    <Themed>
      <Opened>
        <ThemeToggle variant="dropdown" />
      </Opened>
    </Themed>
  ),
}

/** One brand, from custom properties around the toggles. */
export const Branded = {
  render: () => (
    <Themed>
      <div
        className="flex items-center gap-6"
        style={
          {
            '--rfr-segmented-control-radius': '999px',
            '--rfr-segmented-control-bg': 'hsl(var(--primary))',
            '--rfr-segmented-control-item-fg': 'hsl(var(--primary-foreground))',
            '--rfr-segmented-control-item-bg-hover': 'transparent',
            '--rfr-segmented-control-item-fg-hover': 'hsl(var(--primary-foreground))',
            '--rfr-segmented-control-item-border-checked': 'transparent',
            '--rfr-theme-toggle-item-width': '2.75rem',
            '--rfr-theme-toggle-icon-size': '1.125rem',
            '--rfr-icon-button-radius': '999px',
            '--rfr-button-ghost-bg': 'hsl(var(--primary))',
            '--rfr-button-ghost-fg': 'hsl(var(--primary-foreground))',
          } as React.CSSProperties
        }
      >
        <ThemeToggle />
        <ThemeToggle variant="dropdown" />
      </div>
    </Themed>
  ),
}
