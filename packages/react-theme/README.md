# @refraction-ui/react-theme

Theme provider and utilities for React. Part of [Refraction UI](https://elloloop.github.io/refraction-ui/).

## Install

```bash
pnpm add @refraction-ui/react-theme
```

## Usage

```tsx
import { ThemeProvider, ThemeToggle } from '@refraction-ui/react-theme'

function App() {
  return (
    <ThemeProvider defaultMode="system">
      <ThemeToggle />
      <YourApp />
    </ThemeProvider>
  )
}
```

`ThemeToggle` shows light, dark and system side by side; `variant="dropdown"` puts them in a menu behind one button, and `labels` gives its words in another language. For a control of your own, `useTheme()` gives `mode`, `resolved` and `setMode`.

## Make it yours

The toggle looks like its relatives: its segments read what a segmented control reads, its button what an icon button reads and its menu what every menu reads. Set on the toggle's own element, any of those properties changes the toggle alone.

```css
.my-theme-toggle {
  --rfr-segmented-control-radius: 999px;
  --rfr-segmented-control-item-bg-checked: hsl(var(--primary));
  --rfr-segmented-control-item-fg-checked: hsl(var(--primary-foreground));
  --rfr-theme-toggle-item-width: 2.75rem;
  --rfr-theme-toggle-icon-size: 1.125rem;
}
```

`themeToggleTokens` lists the properties that only the toggle has.

## Exports

ThemeProvider, useTheme, ThemeToggle, themeToggleTokens, ThemeScript

## License

MIT
