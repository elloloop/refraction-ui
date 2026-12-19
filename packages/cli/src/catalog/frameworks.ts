import type { Framework } from './types.js'

/** The app template each framework's package starts new apps from, in `templates/`. */
export const TEMPLATE: Record<Framework, string> = { react: 'vite', astro: 'astro', flutter: 'flutter' }

/** The skill for coding agents each framework's package brings, in `skills/`. */
export const SKILL: Record<Framework, string> = { react: 'refraction-ui', astro: 'refraction-ui', flutter: 'refraction-ui-flutter' }
