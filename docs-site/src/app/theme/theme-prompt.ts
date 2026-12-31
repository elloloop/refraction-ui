import { ADVANCED_THEME_TEMPLATE, SIMPLE_THEME_TEMPLATE } from './complete-template'

export type PromptMode = 'simple' | 'advanced'

const DEFAULT_BRAND = '[DESCRIBE YOUR BRAND HERE - e.g., "a luxury hotel booking platform with warm, inviting aesthetics"]'

const rules = [
  'Give every variable in both blocks: `:root` is light mode and `.dark` is dark mode. Leave none out, add none, and do not rename any.',
  'Write colors as plain HSL numbers, such as `250 50% 50%`: no `hsl()`, no hex, no `var()`.',
  'Each `X-foreground` is text on `X`, and `foreground` is text on `background`: at least 4.5:1 contrast (WCAG AA), in light and in dark.',
  'Each `X-text`, `muted-foreground` and `placeholder` is text on `background` and on `card`: at least 4.5:1 there.',
  '`primary-hover` and `primary-active` are steps further from the background. `X-soft` is a pale tint of `X`, and a deep one in dark mode.',
  '`tertiary` is a second brand color that is easy to tell from `primary`.',
  'Design dark mode on its own: dark surfaces that get lighter as they come closer, and a lighter `primary`. Do not just invert light mode.',
  'Make the colors one cohesive set that fits my brand description.',
]

const advancedRules = [
  'The five chart colors are easy to tell apart, also for color-blind people, with at least 3:1 contrast on `card`.',
  'Choose type, radius, shadows and sizes that fit the brand. Keep the units: rem or px for lengths, plain numbers for weight and opacity.',
]

export function buildThemePrompt(mode: PromptMode, brandDescription: string): string {
  const advanced = mode === 'advanced'
  const requirements = [
    ...rules,
    ...(advanced ? advancedRules : []),
    'Fonts: name one first and end with a generic family, such as `serif`.',
    'Output ONLY the CSS, with both blocks. No explanation.',
  ]
  return `I need a CSS theme configuration for a UI component library called Refraction UI.

My brand is: ${brandDescription.trim() || DEFAULT_BRAND}

Generate CSS custom properties in this EXACT format. Replace the values, which are those of the default theme, with values that fit my brand:

${advanced ? ADVANCED_THEME_TEMPLATE : SIMPLE_THEME_TEMPLATE}

Requirements:
${requirements.map((rule, i) => `${i + 1}. ${rule}`).join('\n')}`
}
