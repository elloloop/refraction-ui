import {
  DEFAULT_WAVEFORM_AMPLITUDE,
  DEFAULT_WAVEFORM_INTENSITY,
  getWaveformPeak,
  normalizeAmplitude,
  normalizeBarCount,
  normalizeIntensity,
  resampleWaveformSamples,
  scaleWaveformSamples,
  type WaveformSampleInput,
  type WaveformVariant,
} from './waveform.js'

export interface WaveformCanvasSize {
  width: number
  height: number
  pixelRatio?: number
}

export interface WaveformPaint {
  /** The computed colour, whatever CSS it was written in. */
  color: string
  /** Corners of the bars in pixels. */
  barRadius: number
}

export interface WaveformRenderOptions {
  variant?: WaveformVariant
  /** A colour a canvas can parse, not a `var()`. Defaults to what the canvas's own CSS says. */
  color?: string
  /** Corners of the bars in pixels. Fully round unless given. */
  barRadius?: number
  intensity?: number
  amplitude?: number
  barCount?: number
}

export function prepareWaveformCanvas(
  canvas: HTMLCanvasElement,
  size: WaveformCanvasSize,
): CanvasRenderingContext2D | null {
  const width = Math.max(1, Math.floor(size.width))
  const height = Math.max(1, Math.floor(size.height))
  const pixelRatio = Math.max(1, size.pixelRatio ?? 1)
  const pixelWidth = Math.floor(width * pixelRatio)
  const pixelHeight = Math.floor(height * pixelRatio)

  if (canvas.width !== pixelWidth) {
    canvas.width = pixelWidth
  }

  if (canvas.height !== pixelHeight) {
    canvas.height = pixelHeight
  }

  const context = canvas.getContext('2d')
  if (!context) return null

  context.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0)

  return context
}

/** What the canvas's own classes (`waveformCanvasVariants`) say it is painted with. */
export function readWaveformPaint(canvas: HTMLCanvasElement): WaveformPaint {
  const style = getComputedStyle(canvas)
  const barRadius = Number.parseFloat(style.textIndent)

  return {
    color: style.color,
    barRadius: Number.isFinite(barRadius) ? Math.max(0, barRadius) : 0,
  }
}

/**
 * Calls `repaint` when the canvas gets another colour, as after a theme change.
 * Returns the function that stops it.
 */
export function onWaveformPaintChange(canvas: HTMLCanvasElement, repaint: () => void): () => void {
  const listener = () => repaint()
  canvas.addEventListener('transitionend', listener)

  return () => canvas.removeEventListener('transitionend', listener)
}

export function drawWaveform(
  context: CanvasRenderingContext2D,
  samples: WaveformSampleInput,
  size: WaveformCanvasSize,
  options: WaveformRenderOptions = {},
): void {
  const width = Math.max(1, Math.floor(size.width))
  const height = Math.max(1, Math.floor(size.height))
  const variant = options.variant ?? 'bars'
  const color = options.color ?? readWaveformPaint(context.canvas).color
  const barRadius = options.barRadius ?? Number.POSITIVE_INFINITY
  const intensity = normalizeIntensity(options.intensity ?? DEFAULT_WAVEFORM_INTENSITY)
  const amplitude = normalizeAmplitude(options.amplitude ?? DEFAULT_WAVEFORM_AMPLITUDE)
  const barCount = normalizeBarCount(options.barCount)

  context.clearRect(0, 0, width, height)
  context.fillStyle = color
  context.strokeStyle = color

  if (variant === 'line') {
    drawLine(context, samples, width, height, intensity, amplitude)
    return
  }

  if (variant === 'rings') {
    drawRings(context, samples, width, height, intensity, amplitude)
    return
  }

  drawBars(context, samples, width, height, intensity, amplitude, barCount, barRadius)
}

function drawBars(
  context: CanvasRenderingContext2D,
  samples: WaveformSampleInput,
  width: number,
  height: number,
  intensity: number,
  amplitude: number,
  barCount: number,
  barRadius: number,
) {
  const bars = scaleWaveformSamples(resampleWaveformSamples(samples, barCount), intensity)
  const slotWidth = width / bars.length
  const barWidth = Math.max(1, slotWidth * 0.64)
  const center = height / 2

  for (let i = 0; i < bars.length; i += 1) {
    const value = Math.abs(bars[i])
    const barHeight = Math.max(value * height * amplitude, value > 0 ? 1 : 0)
    const x = i * slotWidth + (slotWidth - barWidth) / 2
    const y = center - barHeight / 2

    fillBar(context, x, y, barWidth, barHeight, barRadius)
  }
}

function fillBar(
  context: CanvasRenderingContext2D,
  x: number,
  y: number,
  width: number,
  height: number,
  barRadius: number,
) {
  const radius = Math.min(barRadius, width / 2, height / 2)

  // Browsers from before 2023 have no `roundRect`; they get square ends.
  if (radius === 0 || typeof context.roundRect !== 'function') {
    context.fillRect(x, y, width, height)
    return
  }

  context.beginPath()
  context.roundRect(x, y, width, height, radius)
  context.fill()
}

function drawLine(
  context: CanvasRenderingContext2D,
  samples: WaveformSampleInput,
  width: number,
  height: number,
  intensity: number,
  amplitudeScale: number,
) {
  const lineSamples = scaleWaveformSamples(samples, intensity)
  const center = height / 2
  const amplitude = height * 0.45 * amplitudeScale

  context.beginPath()

  for (let i = 0; i < lineSamples.length; i += 1) {
    const x = lineSamples.length <= 1 ? width / 2 : (i / (lineSamples.length - 1)) * width
    const y = center - Number(lineSamples[i]) * amplitude

    if (i === 0) {
      context.moveTo(x, y)
    } else {
      context.lineTo(x, y)
    }
  }

  context.lineWidth = Math.max(1.5, Math.min(width, height) * 0.025)
  context.lineCap = 'round'
  context.lineJoin = 'round'
  context.stroke()
}

function drawRings(
  context: CanvasRenderingContext2D,
  samples: WaveformSampleInput,
  width: number,
  height: number,
  intensity: number,
  amplitude: number,
) {
  const peak = getWaveformPeak(scaleWaveformSamples(samples, intensity)) * amplitude
  const minDimension = Math.min(width, height)
  const centerX = width / 2
  const centerY = height / 2
  const ringCount = 3
  const baseRadius = minDimension * 0.16
  // The outer ring at full level still fits inside the canvas.
  const radiusStep = minDimension * 0.11

  context.save()
  context.lineWidth = Math.max(1.5, minDimension * 0.018)

  for (let i = 0; i < ringCount; i += 1) {
    const progress = (i + 1) / ringCount
    const pulse = peak * minDimension * 0.09 * progress
    const radius = baseRadius + radiusStep * i + pulse

    context.globalAlpha = 0.28 + progress * 0.34
    context.beginPath()
    context.arc(centerX, centerY, radius, 0, Math.PI * 2)
    context.stroke()
  }

  context.restore()
}

