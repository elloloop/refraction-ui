import * as React from 'react'
import { ThemeProvider, ThemeToggle } from '@refraction-ui/react-theme'
import type { Examples } from '../main'

/** The provider starts in the theme that the page is already in, and keeps nothing from before. */
const Themed = ({ name, children }: { name: string; children: React.ReactNode }) => {
  const [mode] = React.useState(() => {
    window.localStorage.removeItem(`parity-${name}`)
    return document.documentElement.classList.contains('dark') ? ('dark' as const) : ('light' as const)
  })
  return (
    <ThemeProvider defaultMode={mode} storageKey={`parity-${name}`}>
      {children}
    </ThemeProvider>
  )
}

const examples: Examples = {
  segmented: () => (
    <Themed name="segmented">
      <ThemeToggle />
    </Themed>
  ),
  dropdown: () => (
    <Themed name="dropdown">
      <div className="flex w-60 justify-end">
        <ThemeToggle variant="dropdown" />
      </div>
    </Themed>
  ),
  words: () => (
    <Themed name="words">
      <ThemeToggle labels={{ theme: 'Appearance', light: 'Day', dark: 'Night', system: 'Like the device' }} />
    </Themed>
  ),
  'words-menu': () => (
    <Themed name="words-menu">
      <div className="flex w-60 justify-end">
        <ThemeToggle
          variant="dropdown"
          labels={{ toggle: 'Change appearance', theme: 'Appearance', light: 'Day', dark: 'Night', system: 'Like the device' }}
        />
      </div>
    </Themed>
  ),
  rtl: () => (
    <Themed name="rtl">
      <div dir="rtl" className="flex w-60 flex-col items-start gap-4">
        <ThemeToggle />
        <ThemeToggle variant="dropdown" />
      </div>
    </Themed>
  ),
}

export default examples
