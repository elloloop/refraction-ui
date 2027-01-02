# Refraction UI

A headless core UI library with framework-specific wrappers. Zero external runtime dependencies.

## Supported Frameworks

- **React** (`@refraction-ui/react`) - ✅ Fully Supported
- **Astro** (`@refraction-ui/astro`) - ✅ Fully Supported
- **Flutter** (`refraction_ui` on pub.dev) - ✅ Fully Supported

## Community Help Wanted

We'd love to see Refraction UI support the following frameworks! If you're interested in building the wrappers for these, please open an issue or PR:
- **Svelte** (`@refraction-ui/svelte`)
- **Solid** (`@refraction-ui/solid`)

## Components

**Core UI**
- ✅ Accordion, Avatar, Badge, Button, Calendar, Card, Carousel, Charts, Checkbox, Code Editor, Collapsible, Command, Data Table, Date Picker, Dialog, Dropdown Menu, Input, Popover, Radio, Resizable Layout, Rich Editor, Select, Skeleton, Slide Viewer, Slider, Switch, Tabs, Textarea, Toast, Tooltip.
- 🚧 *Planned:* Context Menu, Hover Card, Menubar, Navigation Menu, Scroll Area.

**Layout & Navigation**
- ✅ App Shell, Bottom Nav, Breadcrumbs, Footer, Mobile Nav, Navbar, Pagination, Sidebar, Stepper.

### App Shell Composition

When using the App Shell components, the header must be placed inside the `AppShellMain` container, not as a direct sibling of the sidebar. This ensures the flex layout calculates the main column correctly.

```astro
<AppShell>
  <AppShellSidebar>...</AppShellSidebar>
  <AppShellMain>
    <AppShellHeader>...</AppShellHeader>
    <AppShellContent>...</AppShellContent>
  </AppShellMain>
  <AppShellOverlay />
</AppShell>
```

**Advanced & Utilities**
- ✅ Auth, Content Protection, Diff Viewer, Emoji Picker, Feedback Dialog, File Upload, I18n, Inline Editor, Install Prompt, Keyboard Shortcut, Language Selector, Markdown Renderer, Presence Indicator, Progress Display, Reaction Bar, Search Bar, Status Indicator, Theme, Thread View, Version Selector, Video Player.

## Quick Start

```bash
# Install the library for your framework of choice
npm install @refraction-ui/react
# or
npm install @refraction-ui/astro
# or (Flutter)
flutter pub add refraction_ui
```

### Command line

The React, Astro and Flutter packages each come with the `refraction` command, for people and for coding agents:

| Command | What it does |
| --- | --- |
| `refraction create <folder>` | Starts a new app that uses Refraction |
| `refraction init` | Sets up Tailwind and the theme in an app you have, or says what a Flutter app still needs |
| `refraction doctor` | Finds what is wrong with the setup, and says how to fix it |
| `refraction list`, `search`, `show`, `tokens` | Look up components, props and theme tokens |
| `refraction theme build`, `theme import` | Write one theme file as CSS for the web and as Dart for Flutter, or make that file from the CSS you have |
| `refraction preview <component>` | Draws a component to a PNG (React) |
| `refraction check` | Finds imports that fail, plain HTML controls or Material widgets, and fixed colours |
| `refraction describe`, `info` | Say what a project uses, and which versions |
| `refraction update` | Lists what a newer version changes for the components you use |
| `refraction screen <url>`, `layout <url>` | Photograph a running app, or print what is on the page |
| `refraction skills add` | Teaches coding agents in a project to use the command |

Run it with `npx refraction`, or `pnpm refraction`. In a Flutter app run it with
`dart run refraction_ui:refraction`, which needs Node.js 22 or newer. It works by fixed rules and uses no AI model.

## Features

- **Headless core** -- pure TypeScript, framework-agnostic
- **Framework wrappers** -- thin adapters with proper types for React, Astro, and more
- **Full brand theming** -- CSS variables control every visual detail
- **Accessible** -- WCAG AA, colorblind-safe, keyboard navigable
- **Zero external runtime deps** -- we implement everything ourselves

## Documentation

- [Component Docs](https://elloloop.github.io/refraction-ui/)
- [Theme Editor](https://elloloop.github.io/refraction-ui/theme/editor)
- [Example Websites](https://elloloop.github.io/refraction-ui/examples)

## Theming

### Simple (colors + fonts)

```css
:root {
  --primary: 250 50% 50%;
  --font-sans: 'Figtree', sans-serif;
  --font-heading: 'Figtree', sans-serif;
  --radius: 0.375rem;
}
```

### Fonts

Inter for text and JetBrains Mono for code come with the packages, and every theme uses them.
Set `--font-sans`, `--font-heading` and `--font-mono` for fonts of your own; in Flutter,
`fontFamily` and `typography` of `RefractionThemeData`. See the
[React](packages/react-meta/README.md#fonts), [Astro](packages/astro-meta/README.md#fonts) and
[Flutter](packages/flutter/README.md#fonts) notes.

### Advanced (full brand control)

See [Theme Reference](https://elloloop.github.io/refraction-ui/theme/reference)

## Development

```bash
# Install dependencies
pnpm install

# Build all packages
pnpm build

# Run tests
pnpm test

# Typecheck
pnpm typecheck
```

## License

MIT
