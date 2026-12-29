#!/usr/bin/env node
/**
 * Writes the values of every theme from the source of the web themes to
 *
 *   packages/tailwind-config/theme-tokens.json          the list both sides are tested against
 *   packages/flutter/lib/src/theme/web_themes.g.dart    the six themes that began on the web
 *
 *   pnpm tokens            writes them
 *   pnpm tokens --check    exits with 1 when they are not what the source gives
 *
 * The source is packages/tailwind-config/src/themes and, for what is the same
 * in every theme, packages/react-meta/src/styles.css.
 *
 * `theme-tokens.test.ts` has the same check, and `theme_tokens_test.dart`
 * compares the themes of the Flutter package with the list.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

export const LIST = 'packages/tailwind-config/theme-tokens.json'
export const DART = 'packages/flutter/lib/src/theme/web_themes.g.dart'
export const STYLES = 'packages/react-meta/src/styles.css'

/** The themes that Flutter has from the web. The others began there and are written by hand. */
const FROM_WEB = ['refraction', 'luxe', 'warm', 'signal', 'pulse', 'mono']
const MODES = ['light', 'dark']

const camel = (variable) => variable.replace(/^--/, '').replace(/-(\w)/g, (_, next) => next.toUpperCase())

/** `0.75rem`, `12px` and `0` as pixels. */
function pixels(length) {
  const [, number, unit] = /^(-?[\d.]+)(rem|px)?$/.exec(length.trim()) ?? []
  if (number === undefined || (!unit && Number(number) !== 0)) throw new Error(`Not a length in rem or px: "${length}"`)
  return round(Number(number) * (unit === 'rem' ? 16 : 1))
}
const round = (number) => Number(number.toFixed(4))

/** The layers of a `box-shadow`, the first one on top. */
function layers(shadow) {
  if (shadow === 'none') return []
  return shadow.split(/,(?![^(]*\))/).map((layer) => {
    const match = /^(.+?)\s+rgba?\(([^)]+)\)$/.exec(layer.trim())
    if (!match) throw new Error(`Not a shadow: "${layer}"`)
    const [x, y, blur = 0, spread = 0] = match[1].split(/\s+/).map(pixels)
    const [red, green, blue, alpha = 1] = match[2].split(/[\s,/]+/).map(Number)
    return { x, y, blur, spread, color: [red, green, blue, alpha] }
  })
}

function category(colors, number) {
  const name = `--category-${number}`
  return { dot: colors[name], wash: colors[`${name}-wash`], foreground: colors[`${name}-foreground`] }
}

/** The one value that all [values] are. */
function same(values, what) {
  const [first, ...others] = values.map((value) => JSON.stringify(value))
  if (others.some((other) => other !== first)) throw new Error(`Not the same in every theme: ${what}`)
  return values[0]
}

/**
 * The list, with the names Flutter has for each value and lengths in pixels.
 *
 * @param source what packages/tailwind-config exports: THEMES, CATEGORY_COUNT, getDepthVariables
 * @param styles the text of styles.css
 */
export function tokenList({ THEMES, CATEGORY_COUNT, getDepthVariables }, styles) {
  const everywhere = (name) => {
    const value = new RegExp(`\\s--${name}:\\s*([^;]+);`).exec(styles)?.[1]
    if (value === undefined) throw new Error(`No --${name} in ${STYLES}`)
    return value
  }
  const themes = Object.values(THEMES)
  const categories = (mode) =>
    Array.from({ length: CATEGORY_COUNT }, (_, i) =>
      same(themes.map((theme) => category(theme.colors[mode], i + 1)), `--category-${i + 1}, ${mode}`),
    )

  return {
    about: 'Every value of every theme, written by `pnpm tokens` from the source. Do not edit.',
    shared: {
      motionDuration: Number.parseFloat(everywhere('transition-duration')),
      motionCurve: everywhere('transition-easing').match(/[\d.]+/g).map(Number),
      focusRingWidth: pixels(everywhere('focus-ring-width')),
      focusRingOffset: pixels(everywhere('focus-ring-offset')),
      radiusSheet: pixels(everywhere('radius-sheet')),
      radiusPill: pixels(everywhere('radius-pill')),
      fontSizes: Object.fromEntries(
        ['xs', 'sm', 'base', 'lg', 'xl', '2xl', '3xl', '4xl', '5xl'].map((step) => [step, pixels(everywhere(`font-size-${step}`))]),
      ),
      categories: Object.fromEntries(MODES.map((mode) => [mode, categories(mode)])),
    },
    themes: Object.fromEntries(
      themes.map((theme) => [
        theme.name,
        {
          borderRadius: pixels(theme.radius),
          cardRadius: pixels(theme.cardRadius),
          buttonRadius: pixels(theme.buttonRadius),
          badgeRadius: pixels(theme.badgeRadius),
          avatarRadius: pixels(theme.avatarRadius),
          cardPadding: pixels(theme.cardPadding),
          inputHeight: pixels(theme.inputHeight),
          borderWidth: pixels(theme.borderWidth),
          disabledOpacity: Number(theme.disabledOpacity),
          headingWeight: Number(theme.headingWeight),
          headingLetterSpacing: Number.parseFloat(theme.headingLetterSpacing),
          headingLineHeight: Number(theme.headingLineHeight),
          ...Object.fromEntries(
            MODES.map((mode) => {
              const depth = getDepthVariables(theme, mode)
              return [
                mode,
                {
                  overlayOpacity: Number(depth['--overlay-opacity']),
                  shadows: Object.fromEntries(
                    Object.entries({
                      sm: '--shadow-sm',
                      md: '--shadow-md',
                      lg: '--shadow-lg',
                      card: '--card-shadow',
                      button: '--button-shadow',
                      dropdown: '--dropdown-shadow',
                      dialog: '--dialog-shadow',
                    }).map(([name, variable]) => [name, layers(depth[variable])]),
                  ),
                  colors: Object.fromEntries(
                    Object.entries(theme.colors[mode])
                      .filter(([name]) => name !== '--radius' && !name.startsWith('--category-'))
                      .map(([name, value]) => [camel(name), value]),
                  ),
                },
              ]
            }),
          ),
        },
      ]),
    ),
  }
}

/** The list as it is stored: a curve, a shadow or a category on one line. */
export const listText = (list) =>
  `${JSON.stringify(list, null, 2)
    .replace(/\[\n[^[\]{}]*\]/g, (numbers) => numbers.replace(/\n\s*/g, ' ').replace('[ ', '[').replace(' ]', ']'))
    .replace(/\{\n\s*"(?:x|dot)"[^{}]*\}/g, (entry) => entry.replace(/\n\s*/g, ' '))}\n`

/**
 * The `blurRadius` of Flutter that blurs as much as the blur of a `box-shadow`.
 * CSS blurs with a sigma of half its length, Flutter with one of
 * `blurRadius / √3 + 0.5`.
 */
export const flutterBlur = (css) => round(Math.max(0, css / 2 - 0.5) * Math.sqrt(3))

/** What Flutter derives when nothing is said, which is left out of the file. */
const PILL = 9999

function dartShadow(shadow) {
  if (shadow.length === 0) return 'const []'
  const one = ({ x, y, blur, spread, color }) =>
    `BoxShadow(color: Color.fromRGBO(${color.join(', ')}), offset: Offset(${x}, ${y}), blurRadius: ${flutterBlur(blur)}${spread ? `, spreadRadius: ${spread}` : ''})`
  return `const [\n${shadow.map((layer) => `    ${one(layer)},\n`).join('')}  ]`
}

function dartTheme(name, mode, theme, { radiusSheet }) {
  const { overlayOpacity, shadows, colors } = theme[mode]
  const id = `${name}${mode === 'light' ? 'Light' : 'Dark'}`
  const radius = (pixels) => (pixels >= PILL ? 999 : pixels)
  const scale = Object.entries({
    borderRadius: theme.borderRadius,
    radiusLg: theme.cardRadius,
    radiusSheet,
    buttonRadius: radius(theme.buttonRadius),
    badgeRadius: theme.badgeRadius < PILL && theme.badgeRadius,
    avatarRadius: theme.avatarRadius < PILL && theme.avatarRadius,
    cardPadding: theme.cardPadding !== 24 && theme.cardPadding,
    controlHeightSm: theme.inputHeight - 8,
    controlHeightMd: theme.inputHeight,
    controlHeightLg: theme.inputHeight + 4,
    borderWidth: theme.borderWidth,
    disabledOpacity: theme.disabledOpacity,
    overlayOpacity,
  }).filter(([, value]) => value !== false)
  const depth = {
    softShadow: shadows.sm,
    elevationMd: shadows.md,
    heavyShadow: shadows.lg,
    cardShadow: shadows.card,
    buttonShadow: shadows.button,
    dropdownShadow: shadows.dropdown,
    dialogShadow: shadows.dialog,
  }
  return `
final ${id}Colors = RefractionColors(
${Object.entries(colors)
  .filter(([role]) => !role.startsWith('chart'))
  .map(([role, value]) => `  ${role}: HslColor.parse('${value}'),\n`)
  .join('')});

RefractionThemeData ${id}() => RefractionThemeData(
  colors: RefractionColors.${id},
  typography: const RefractionTypography(headingWeight: FontWeight.w${theme.headingWeight}, headingLetterSpacing: ${theme.headingLetterSpacing}, headingLineHeight: ${theme.headingLineHeight}),
${scale.map(([field, value]) => `  ${field}: ${value},\n`).join('')}${Object.entries(depth)
    .map(([field, shadow]) => `  ${field}: ${dartShadow(shadow)},\n`)
    .join('')});
`
}

/** The six themes in Dart. The colours for series are in `chart_ramps.dart`. */
export const dartText = ({ shared, themes }) =>
  `// Generated by scripts/theme-tokens.mjs from the themes of the web components.
// Do not edit: run \`pnpm tokens\` in the root of the repository.
// dart format off

import 'package:flutter/painting.dart';

import 'hsl_color.dart';
import 'refraction_colors.dart';
import 'refraction_theme_data.dart';
import 'refraction_typography.dart';
${FROM_WEB.flatMap((name) => MODES.map((mode) => dartTheme(name, mode, themes[name], shared))).join('')}`

/** What each file has to hold. */
export function outputs(source, styles) {
  const list = tokenList(source, styles)
  return { [LIST]: listText(list), [DART]: dartText(list) }
}

if (process.argv[1] && import.meta.url === pathToFileURL(fs.realpathSync(process.argv[1])).href) {
  const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
  // Here and not above: the test has its own way to read the sources.
  const { registerHooks } = await import('node:module')
  // The sources name each other as they are once built, with `.js`.
  registerHooks({
    resolve: (specifier, context, next) =>
      next(context.parentURL?.endsWith('.ts') && specifier.startsWith('.') ? specifier.replace(/\.js$/, '.ts') : specifier, context),
  })
  const source = {
    ...(await import('../packages/tailwind-config/src/themes/glassa.ts')),
    ...(await import('../packages/tailwind-config/src/themes/categories.ts')),
  }
  const wanted = outputs(source, fs.readFileSync(path.join(root, STYLES), 'utf8'))
  const stale = Object.entries(wanted).filter(([file, text]) => {
    const full = path.join(root, file)
    return !fs.existsSync(full) || fs.readFileSync(full, 'utf8') !== text
  })
  if (!process.argv.includes('--check')) {
    for (const [file, text] of stale) fs.writeFileSync(path.join(root, file), text)
    console.log(stale.length ? `Wrote ${stale.map(([file]) => file).join(', ')}` : 'Nothing has changed')
  } else if (stale.length) {
    console.error(`Out of date, run \`pnpm tokens\`: ${stale.map(([file]) => file).join(', ')}`)
    process.exitCode = 1
  }
}
