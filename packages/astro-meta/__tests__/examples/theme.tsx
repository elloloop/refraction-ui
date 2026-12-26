import { ThemeProvider, ThemeScript, ThemeToggle } from '@refraction-ui/react-theme'
import { astroOnly, type Pair } from '../to-astro'

const AstroThemeToggle = astroOnly('ThemeToggle')

/** Astro has no provider: the toggle keeps the choice itself. */
const toggle = (variant?: 'dropdown' | 'segmented', defaultMode?: 'dark'): Pair => ({
  react: (
    <ThemeProvider defaultMode={defaultMode}>
      <ThemeToggle variant={variant} />
    </ThemeProvider>
  ),
  astro: <AstroThemeToggle variant={variant} defaultMode={defaultMode} />,
})

export default toggle()
export const dropdown = toggle('dropdown')
export const darkByDefault = toggle('segmented', 'dark')

/** Draws nothing. */
export const script: Pair = { react: null, astro: <ThemeScript defaultMode="dark" /> }
