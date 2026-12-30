import type { ThemeVariables } from '../../lib/theme-css'

/** The colours that `RefractionColors` cannot do without. */
export const REQUIRED_COLORS = [
  'primary', 'primary-foreground', 'secondary', 'secondary-foreground', 'destructive', 'destructive-foreground',
  'muted', 'muted-foreground', 'accent', 'accent-foreground', 'background', 'foreground', 'card', 'card-foreground',
  'popover', 'popover-foreground', 'border', 'input', 'ring', 'success', 'warning', 'info',
]

/** The colours it works out from the others when they are left out. */
export const OPTIONAL_COLORS = [
  'primary-hover', 'primary-active', 'primary-soft', 'primary-soft-foreground', 'tertiary', 'tertiary-foreground',
  'tertiary-soft', 'tertiary-soft-foreground', 'placeholder', 'surface-subtle', 'border-subtle', 'positive',
  'positive-foreground', 'caution', 'caution-foreground', 'done', 'neutral', 'neutral-foreground', 'pending',
  'pending-foreground', 'primary-text', 'destructive-text', 'success-text', 'warning-text', 'info-text',
  'pending-text', 'success-foreground', 'warning-foreground', 'info-foreground', 'chart-1', 'chart-2', 'chart-3',
  'chart-4', 'chart-5', 'overlay', 'sidebar-background', 'sidebar-foreground', 'sidebar-primary',
  'sidebar-primary-foreground', 'sidebar-accent', 'sidebar-accent-foreground', 'sidebar-border', 'sidebar-ring',
]

const COLOR = /^\d+(\.\d+)? \d+(\.\d+)?% \d+(\.\d+)?%$/

/** Whether a value is a colour as the tokens write it: `250 50% 50%`. */
export const isColor = (value: string | undefined): value is string => COLOR.test(value?.trim() ?? '')

/** The colour in Dart, with what Flutter itself has. */
function dartColor(value: string) {
  const [hue, saturation, lightness] = value.split(' ').map(parseFloat)
  const part = (percent: number) => Number((percent / 100).toFixed(4))
  return `HSLColor.fromAHSL(1, ${hue}, ${part(saturation)}, ${part(lightness)}).toColor()`
}

const camel = (name: string) => name.replace(/-(\w)/g, (_, next: string) => next.toUpperCase())

/** `0.75rem`, `12px` and `0` as pixels. */
export function pixels(length = '') {
  const [, number, unit] = /^([\d.]+)(rem|px)?$/.exec(length.trim()) ?? []
  const value = Number(number) * (unit === 'rem' ? 16 : 1)
  return number && Number.isFinite(value) && (unit || value === 0) ? Number(value.toFixed(2)) : undefined
}

const plain = (value = '') => (/^-?[\d.]+$/.test(value.trim()) ? Number(value) : undefined)

/** A length of letters in ems. */
const ems = (value = '') => (/^-?[\d.]+em$/.test(value.trim()) ? parseFloat(value) : plain(value))

const text = (value: string) => `'${value.replace(/[\\'$]/g, '\\$&')}'`

/** The first font of a stack, which Flutter takes alone. The system's own has no name there. */
function family(stack = '') {
  const first = stack.split(',')[0].replace(/['"]/g, '').trim()
  return first && !/^(system-ui|-apple-system|ui-\w+(-\w+)?|sans-serif|serif|monospace)$/.test(first) ? text(first) : undefined
}

const field = (indent: string) => ([name, value]: [string, string | number | undefined]) =>
  value === undefined ? [] : [`${indent}${name}: ${value},`]

function theme(name: string, of: (variable: string) => string | undefined) {
  const colors = [...REQUIRED_COLORS, ...OPTIONAL_COLORS].flatMap((token) => {
    const value = of(token)?.trim()
    return isColor(value) ? [`    ${camel(token)}: ${dartColor(value)},`] : []
  })
  const weight = plain(of('heading-weight'))
  const type = (
    [
      ['fontDisplay', family(of('font-heading'))],
      ['fontMono', family(of('font-mono'))],
      ['headingWeight', weight && weight % 100 === 0 && weight >= 100 && weight <= 900 ? `FontWeight.w${weight}` : undefined],
      ['headingLetterSpacing', ems(of('heading-letter-spacing'))],
      ['headingLineHeight', plain(of('heading-line-height'))],
    ] as [string, string | number | undefined][]
  ).flatMap(field('    '))
  const rest = (
    [
      ['fontFamily', family(of('font-sans'))],
      ['borderRadius', pixels(of('radius'))],
      ['radiusLg', pixels(of('card-radius'))],
      ['buttonRadius', pixels(of('button-radius'))],
      ['badgeRadius', pixels(of('badge-radius'))],
      ['avatarRadius', pixels(of('avatar-radius'))],
      ['controlHeightMd', pixels(of('input-height'))],
      ['cardPadding', pixels(of('card-padding'))],
      ['borderWidth', pixels(of('border-width'))],
      ['disabledOpacity', plain(of('disabled-opacity'))],
      ['overlayOpacity', plain(of('overlay-opacity'))],
    ] as [string, string | number | undefined][]
  ).flatMap(field('  '))
  return [
    `final ${name} = RefractionThemeData(`,
    ...rest,
    ...(type.length ? ['  typography: const RefractionTypography(', ...type, '  ),'] : []),
    '  colors: RefractionColors(',
    ...colors,
    '  ),',
    ');',
  ].join('\n')
}

/** Dart code for a theme in light and dark. What dark does not have of its own is as in light. */
export function dartThemeOf({ light, dark }: ThemeVariables) {
  return `import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

${theme('brandLight', (name) => light[`--${name}`])}

${theme('brandDark', (name) => dark[`--${name}`] ?? light[`--${name}`])}

// RefractionThemeProvider(light: brandLight, dark: brandDark, child: const App())`
}
