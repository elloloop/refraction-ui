import { contrastRatio, hslToLuminance, parseHSL } from '../src/contrast.js'

/** How a color is seen: as it is, without the cones for red, or without those for green. */
export const VISIONS = ['normal', 'protanopia', 'deuteranopia'] as const
export type Vision = (typeof VISIONS)[number]

type Triple = readonly [number, number, number]
type Matrix = readonly [Triple, Triple, Triple]

/** Machado, Oliveira and Fernandes (2009), at full severity, for linear RGB. */
const SEEN_AS: Record<Vision, Matrix> = {
  normal: [
    [1, 0, 0],
    [0, 1, 0],
    [0, 0, 1],
  ],
  protanopia: [
    [0.152286, 1.052583, -0.204868],
    [0.114503, 0.786281, 0.099216],
    [-0.003882, -0.048116, 1.051998],
  ],
  deuteranopia: [
    [0.367322, 0.860646, -0.227968],
    [0.280085, 0.672501, 0.047413],
    [-0.01182, 0.04294, 0.968881],
  ],
}

/** Linear RGB to the cones of OKLab, and those, after a cube root, to its three axes. */
const TO_CONES: Matrix = [
  [0.4122214708, 0.5363325363, 0.0514459929],
  [0.2119034982, 0.6806995451, 0.1073969566],
  [0.0883024619, 0.2817188376, 0.6299787005],
]
const TO_OKLAB: Matrix = [
  [0.2104542553, 0.793617785, -0.0040720468],
  [1.9779984951, -2.428592205, 0.4505937099],
  [0.0259040371, 0.7827717662, -0.808675766],
]

const times = (matrix: Matrix, [x, y, z]: Triple): Triple => {
  const [a, b, c] = matrix.map((row) => row[0] * x + row[1] * y + row[2] * z)
  return [a, b, c]
}

const each = ([x, y, z]: Triple, change: (value: number) => number): Triple => [change(x), change(y), change(z)]

/** "H S% L%" to linear RGB. */
function linear(color: string): Triple {
  const { h, s, l } = parseHSL(color)
  const reach = (s / 100) * Math.min(l / 100, 1 - l / 100)
  const channel = (offset: number) => {
    const turn = (offset + h / 30) % 12
    return l / 100 - reach * Math.max(-1, Math.min(turn - 3, 9 - turn, 1))
  }
  return each([channel(0), channel(8), channel(4)], (value) =>
    value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4,
  )
}

function seen(color: string, vision: Vision): Triple {
  const light = each(times(SEEN_AS[vision], linear(color)), (value) => Math.min(1, Math.max(0, value)))
  return times(TO_OKLAB, each(times(TO_CONES, light), Math.cbrt))
}

/** How far apart two colors look: their distance in OKLab, where black and white are 100 apart. */
export function distance(a: string, b: string, vision: Vision): number {
  const [first, second] = [seen(a, vision), seen(b, vision)]
  return 100 * Math.hypot(first[0] - second[0], first[1] - second[1], first[2] - second[2])
}

/** The WCAG contrast of two "H S% L%" colors. */
export function contrast(a: string, b: string): number {
  const [first, second] = [parseHSL(a), parseHSL(b)]
  return contrastRatio(
    hslToLuminance(first.h, first.s, first.l),
    hslToLuminance(second.h, second.s, second.l),
  )
}
