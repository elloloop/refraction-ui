import { GENERATED } from './css.js'
import { extraOf, type Theme } from './file.js'
import { COLORS, MODES, readShape, SHAPE, type Mode, type Resolved, type Tokens } from './tokens.js'
import { bytes, flutterBlur, layers, solid } from './values.js'

const camel = (name: string) => name.replace(/-(\w)/g, (_, next: string) => next.toUpperCase())
const title = (name: string) => name[0].toUpperCase() + name.slice(1)

/** The fonts that the Flutter package brings and uses by itself. */
const BROUGHT: Record<string, string> = { 'font-sans': 'Inter', 'font-heading': 'Inter', 'font-mono': 'JetBrains Mono' }
/** Names that mean a font of the system, which Flutter has no name for. */
const GENERIC = /^(ui-.*|system-ui|-apple-system|BlinkMacSystemFont|sans-serif|serif|monospace|cursive|fantasy|inherit|initial)$/

/** The first font of a stack, or `undefined` when that is one of the system. */
export function firstFont(stack: string): string | undefined {
  const name = stack.split(',')[0].trim().replace(/^(['"])(.*)\1$/, '$2')
  return GENERIC.test(name) ? undefined : name
}

/** The fonts that an app has to bring itself, as its pubspec has to name them. */
export function ownFonts(tokens: Tokens): string[] {
  return [...new Set(Object.keys(BROUGHT).flatMap((token) => firstFont(tokens[token]) ?? []))].filter((font) => !Object.values(BROUGHT).includes(font))
}

const text = (value: string) => `'${value.replace(/[\\'$]/g, '\\$&')}'`
/** The colour with the bytes that a browser draws it with. */
const color = (value: string) =>
  `Color(0xFF${bytes(solid(value))
    .map((part) => part.toString(16).padStart(2, '0'))
    .join('')
    .toUpperCase()})`

function shadow(value: string): string {
  const all = layers(value)
  if (!all.length) return '[]'
  const layer = ({ x, y, blur, spread, color }: (typeof all)[number]) =>
    `BoxShadow(color: Color.fromRGBO(${color.join(', ')}), offset: Offset(${x}, ${y}), blurRadius: ${flutterBlur(blur)}${spread ? `, spreadRadius: ${spread}` : ''})`
  return `[\n${all.map((one) => `    ${layer(one)},\n`).join('')}  ]`
}

const fields = (entries: [string, string | number][], indent: string) => entries.map(([name, value]) => `${indent}${name}: ${value},\n`).join('')

function themeData(tokens: Tokens): string {
  const shape = (name: string) => readShape(SHAPE[name]?.kind ?? 'number', tokens[name]) as number
  const height = shape('input-height')
  const sans = firstFont(tokens['font-sans'])
  const fonts = Object.entries({ fontBody: 'font-sans', fontDisplay: 'font-heading', fontMono: 'font-mono' }).flatMap(([field, token]): [string, string][] => {
    const font = firstFont(tokens[token])
    if (!font) return []
    const usual = field === 'fontDisplay' ? (sans ?? BROUGHT[token]) : BROUGHT[token]
    if (font === usual) return []
    // The files of this one are in the package, where an app reaches them by this name.
    return [[field, font === 'Inter' ? 'RefractionFonts.sans' : font === 'JetBrains Mono' ? 'RefractionFonts.mono' : text(font)]]
  })
  const weight = Math.min(900, Math.max(100, Math.round(shape('heading-weight') / 100) * 100))
  return `RefractionThemeData(
  colors: RefractionColors(
${fields(Object.keys(COLORS).map((name) => [camel(name), color(tokens[name])]), '    ')}  ),
  typography: RefractionTypography(
${fields([...fonts, ['headingWeight', `FontWeight.w${weight}`], ['headingLetterSpacing', shape('heading-letter-spacing')], ['headingLineHeight', shape('heading-line-height')]], '    ')}  ),
${fields(
  [
    ['borderRadius', shape('radius')],
    ['radiusLg', shape('card-radius')],
    ['buttonRadius', shape('button-radius')],
    ['badgeRadius', shape('badge-radius')],
    ['avatarRadius', shape('avatar-radius')],
    ['radiusSheet', shape('radius-sheet')],
    ['radiusPill', shape('radius-pill')],
    ['cardPadding', shape('card-padding')],
    // The three heights of a control on the web, which are all made from that of a field.
    ['controlHeightSm', height - 8],
    ['controlHeightMd', height],
    ['controlHeightLg', height + 4],
    ['borderWidth', shape('border-width')],
    ['focusRingWidth', shape('focus-ring-width')],
    ['disabledOpacity', shape('disabled-opacity')],
    ['overlayOpacity', shape('overlay-opacity')],
    ['motionDuration', `Duration(microseconds: ${Math.round(shape('transition-duration') * 1000)})`],
    ['motionCurve', `Cubic(${(readShape('curve', tokens['transition-easing']) as number[]).join(', ')})`],
    ['softShadow', shadow(tokens['shadow-sm'])],
    ['elevationMd', shadow(tokens['shadow-md'])],
    ['heavyShadow', shadow(tokens['shadow-lg'])],
    ['cardShadow', shadow(tokens['card-shadow'])],
    ['buttonShadow', shadow(tokens['button-shadow'])],
    ['dropdownShadow', shadow(tokens['dropdown-shadow'])],
    ['dialogShadow', shadow(tokens['dialog-shadow'])],
  ],
  '  ',
)})`
}

/** The themes as constants for `RefractionTheme`. */
export function dartText(source: string, themes: { name: string; theme: Theme; resolved: Resolved }[]): string {
  const id = (name: string, mode: Mode) => `${camel(name)}${title(mode)}`
  const extras = Object.keys(themes[0].theme.extra?.light ?? {})
  const own = extras.length
    ? `
/// The colours of this app that Refraction has no name for.
final class ExtraColors {
  const ExtraColors({${extras.map((name) => `required this.${camel(name)}`).join(', ')}});

${extras.map((name) => `  final Color ${camel(name)};\n`).join('')}}
`
    : ''
  const constants = themes.flatMap(({ name, theme, resolved }) =>
    MODES.flatMap((mode) => [
      `\nconst ${id(name, mode)} = ${themeData(resolved[mode])};\n`,
      ...(extras.length ? [`\nconst ${id(name, mode)}Extra = ExtraColors(\n${fields(extras.map((one) => [camel(one), color(extraOf(theme, mode)[one])]), '  ')});\n`] : []),
    ]),
  )
  const entry = ({ name }: { name: string }) =>
    `  '${name}': (${MODES.flatMap((mode) => [`${mode}: ${id(name, mode)}`, ...(extras.length ? [`${mode}Extra: ${id(name, mode)}Extra`] : [])]).join(', ')}),\n`
  return `// ${GENERATED} ${source}. Do not edit: change that file and run it again.
// dart format off
// ignore_for_file: type=lint

import 'package:flutter/widgets.dart';
import 'package:refraction_ui/refraction_ui.dart';
${own}${constants.join('')}
/// Every theme by its name, in light and in dark.
const themes = {
${themes.map(entry).join('')}};
`
}
