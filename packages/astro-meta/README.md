# @refraction-ui/astro

Refraction UI components for Astro, in one package.

```bash
npm install @refraction-ui/astro
```

```astro
---
import { Button } from '@refraction-ui/astro'
import '@refraction-ui/astro/styles.css'
---

<Button>Save</Button>
```

`styles.css` holds the default theme. Leave it out if you define the tokens yourself, or redeclare a
variable after it to change one.

## Command line

The package comes with a `refraction` command. It knows the version you have installed, so what it
prints matches what you can import:

```bash
npx refraction doctor                          # why is something not styled, and how to fix it
npx refraction search "pick a date"            # find a component by what it is for
npx refraction show date-picker                # its import, props, types and an example
npx refraction check --since main              # wrong imports, plain controls and fixed colours
npx refraction init                            # set up Tailwind and the theme in this app
```

It follows fixed rules: it uses no AI model and sends nothing about your project anywhere. `doctor`
and `update` ask npm for the latest version; `doctor --offline` does not. `npx refraction help` lists
every command, and each takes `--json`.
