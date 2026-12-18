# @refraction-ui/react

All Refraction UI React components in one package — headless, accessible, zero-dependency.

```bash
npm install @refraction-ui/react
```

```tsx
import { Button, Card, Dialog } from '@refraction-ui/react'
import { ThemeProvider } from '@refraction-ui/react/theme'
```

React Hook Form-backed primitives are opt-in so the root package does not force
every consumer to install `react-hook-form`:

```tsx
import { Form, FormField, useForm } from '@refraction-ui/react/form'
```

## Default theme stylesheet

Refraction components are headless: they read CSS custom properties for color, typography, layout, and motion. To get a complete working theme out of the box (the Linear/Vercel-inspired "Refraction" palette), import the bundled stylesheet once at your app entry point:

```ts
import '@refraction-ui/react/styles.css'
```

The stylesheet is **opt-in**. If you already define your own tokens (or use `@refraction-ui/tailwind-config`'s preset), don't import it — every component will continue to work with your tokens.

### Overriding tokens

Redeclare any variable after the import:

```css
:root {
  --primary: 280 70% 50%;
  --radius: 0.5rem;
}
```

### Dark mode

Dark tokens activate automatically when `.dark` is applied to the root element (the default `ThemeProvider` mode), or when `[data-theme="dark"]` is set (the `attribute: 'data-theme'` mode). Either configuration works without extra setup.

## Command line

The package comes with a `refraction` command. It knows the version you have installed, so what it
prints matches what you can import:

```bash
npx refraction doctor                          # why is something not styled, and how to fix it
npx refraction search "pick a date"            # find a component by what it is for
npx refraction show date-picker                # its import, props, types and an example
npx refraction preview button --theme dark     # draw it to a PNG
npx refraction check --since main              # wrong imports, plain controls and fixed colours
npx refraction init                            # set up Tailwind and the theme in this app
```

It follows fixed rules: it uses no AI model and sends nothing about your project anywhere. `doctor`
and `update` ask npm for the latest version; `doctor --offline` does not. `npx refraction help` lists
every command, and each takes `--json`.

`preview`, `screen` and `layout` use the Chrome or Chromium on your machine. Set `CHROME_PATH` to
choose another.

`check` reads its settings from `package.json`:

```json
{ "refraction": { "check": { "ignore": ["src/legacy"], "off": ["raw-color"] } } }
```

To allow one line, put `// refraction-ignore-next-line raw-control` above it.

## Smaller bundles

Import only what you use. Every component is a module of its own, so your bundler leaves out the rest.
