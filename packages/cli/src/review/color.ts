import type { Color } from './facts.js'

/** What is seen of `behind`, nearest first: each layer lets through what it does not cover. */
export function flattenLayers(behind: Color[]): Color {
  return behind.reduceRight((under, layer) => over(layer, under))
}

export function over(top: Color, under: Color): Color {
  const mix = (index: 0 | 1 | 2) => top[index] * top[3] + under[index] * (1 - top[3])
  return [mix(0), mix(1), mix(2), 1]
}

/** Contrast as WCAG 2 defines it, from 1 to 21. */
export function contrast(a: Color, b: Color): number {
  const [light, dark] = [luminance(a), luminance(b)].sort((one, other) => other - one)
  return (light + 0.05) / (dark + 0.05)
}

function luminance([red, green, blue]: Color): number {
  const linear = (channel: number) => {
    const value = channel / 255
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
  }
  return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
}

export function hex([red, green, blue]: Color): string {
  return `#${[red, green, blue].map((channel) => Math.round(channel).toString(16).padStart(2, '0')).join('')}`
}
