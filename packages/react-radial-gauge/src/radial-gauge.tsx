'use client'

import * as React from 'react'
import {
  clampValue,
  valueToFraction,
  gaugeStrokeDashoffset,
  formatGaugeValue,
  gaugeValueText,
  gaugeTextScale,
  gaugeTextTransform,
  resolveZoneTone,
  createRadialGauge,
  radialGaugeRootVariants,
  gaugeTrackClass,
  gaugeArcClass,
  gaugeArcToneVariants,
  gaugeLabelClass,
  gaugeLabelSizeVariants,
  gaugeSublabelClass,
  gaugeSublabelSizeVariants,
  GAUGE_SIZE_PX,
  GAUGE_DEFAULT_NAME,
  GAUGE_LABEL_FONT_SIZE,
  GAUGE_SUBLABEL_FONT_SIZE,
  type GaugeSize,
  type GaugeTone,
  type GaugeZone,
} from '@refraction-ui/radial-gauge'
import { cn } from '@refraction-ui/shared'

export type { GaugeSize, GaugeTone, GaugeZone }

export interface RadialGaugeProps extends React.SVGAttributes<SVGSVGElement> {
  /** Current value. */
  value: number
  /** Minimum value. Defaults to 0. */
  min?: number
  /** Maximum value. Defaults to 100. */
  max?: number
  /** Visual size of the gauge. Defaults to 'md'. */
  size?: GaugeSize
  /** Stroke thickness in px. Defaults to 8. */
  thickness?: number
  /** Primary center label. When omitted and `showValue` is true, the numeric value is shown. */
  label?: React.ReactNode
  /** Secondary label shown below the primary label. */
  sublabel?: React.ReactNode
  /**
   * Threshold zones that colour the arc based on the current value.
   * List in ascending `upTo` order for clarity (internally sorted).
   */
  zones?: GaugeZone[]
  /** Show the numeric value in the center when no explicit label is given. Defaults to true. */
  showValue?: boolean
  /** Accessible name for the gauge. */
  'aria-label'?: string
}

/**
 * RadialGauge — a circular progress / gauge component.
 *
 * Renders an SVG with a background track ring and a value arc whose length is
 * proportional to the current value fraction. Center text shows the value or a
 * custom label. Supports semantic zone colouring (success / warning / danger)
 * so the arc hue communicates health at a glance — ideal for score cards,
 * interview report rings, and dashboard KPIs.
 *
 * Accessibility: `role="meter"` with `aria-valuenow/min/max` on the SVG.
 */
export const RadialGauge = React.forwardRef<SVGSVGElement, RadialGaugeProps>(
  function RadialGauge(
    {
      value,
      min = 0,
      max = 100,
      size = 'md',
      thickness = 8,
      label,
      sublabel,
      zones,
      showValue = true,
      className,
      ...props
    },
    ref,
  ) {
    const diameter = GAUGE_SIZE_PX[size]
    const cx = diameter / 2
    const cy = diameter / 2
    // Radius inset by half the stroke width so it stays within the viewBox.
    const r = cx - thickness / 2

    const clamped = clampValue(value, min, max)
    const fraction = valueToFraction(clamped, min, max)

    const circumference = 2 * Math.PI * r
    const dashoffset = gaugeStrokeDashoffset(fraction, circumference, thickness)

    const tone = zones && zones.length > 0 ? resolveZoneTone(clamped, zones, max) : 'default'

    const api = createRadialGauge({ value, min, max, size })

    // Primary center content: explicit label wins; else show numeric value if requested.
    const centerLabel = label ?? (showValue ? formatGaugeValue(clamped) : null)
    const labelFontSize = GAUGE_LABEL_FONT_SIZE[size]
    const sublabelFontSize = GAUGE_SUBLABEL_FONT_SIZE[size]

    // Vertical offset for the label. When a sublabel is present, nudge up slightly.
    const labelDy = sublabel ? -sublabelFontSize * 0.8 : 0
    const sublabelDy = labelDy + labelFontSize * 1.1

    // A text too long for the ring shrinks to fit; an element is the caller's own.
    const inner = r - thickness
    const labelRef = React.useRef<SVGTextElement>(null)
    const sublabelRef = React.useRef<SVGTextElement>(null)
    const [widths, setWidths] = React.useState<(number | undefined)[]>([])
    // The drawn width of each text, which depends on its letters. A server and a
    // test without a layout know none: the estimate stands there.
    React.useLayoutEffect(() => {
      const measure = () => {
        const next = [labelRef, sublabelRef].map((text) => text.current?.getComputedTextLength?.() || undefined)
        setWidths((last) => (last[0] === next[0] && last[1] === next[1] ? last : next))
      }
      measure()
      // Again with the letters of the page, once they have arrived.
      document.fonts?.ready.then(measure)
    })
    const fit = (text: React.ReactNode, fontSize: number, dy: number, measured?: number) =>
      typeof text === 'string' || typeof text === 'number'
        ? gaugeTextTransform(cx, cy + dy, gaugeTextScale(String(text), fontSize, inner, dy, measured))
        : undefined

    return (
      <svg
        ref={ref}
        viewBox={`0 0 ${diameter} ${diameter}`}
        role="meter"
        aria-valuenow={Number(api.ariaProps['aria-valuenow'])}
        aria-valuemin={Number(api.ariaProps['aria-valuemin'])}
        aria-valuemax={Number(api.ariaProps['aria-valuemax'])}
        aria-valuetext={gaugeValueText(clamped, label, sublabel)}
        aria-label={props['aria-labelledby'] ? undefined : GAUGE_DEFAULT_NAME}
        className={cn(radialGaugeRootVariants({ size }), className)}
        {...api.dataAttributes}
        {...props}
      >
        {/* Background track */}
        <circle
          cx={cx}
          cy={cy}
          r={r}
          strokeWidth={thickness}
          className={gaugeTrackClass}
        />

        {/* Value arc — ring style: rotate -90° to start at 12-o'clock */}
        <circle
          cx={cx}
          cy={cy}
          r={r}
          strokeWidth={thickness}
          strokeDasharray={`${circumference} ${circumference}`}
          strokeDashoffset={dashoffset}
          // Without a value there is no arc, and a round end would still leave a dot.
          strokeLinecap={fraction > 0 ? 'round' : 'butt'}
          transform={`rotate(-90 ${cx} ${cy})`}
          className={cn(gaugeArcClass, gaugeArcToneVariants({ tone }))}
        />

        {/* Center label */}
        {centerLabel != null && (
          <text
            ref={labelRef}
            x={cx}
            y={cy}
            textAnchor="middle"
            dominantBaseline="central"
            dy={labelDy}
            transform={fit(centerLabel, labelFontSize, labelDy, widths[0])}
            className={cn(gaugeLabelClass, gaugeLabelSizeVariants({ size }))}
          >
            {centerLabel}
          </text>
        )}

        {/* Sub-label */}
        {sublabel != null && (
          <text
            ref={sublabelRef}
            x={cx}
            y={cy}
            textAnchor="middle"
            dominantBaseline="central"
            dy={sublabelDy}
            transform={fit(sublabel, sublabelFontSize, sublabelDy, widths[1])}
            className={cn(gaugeSublabelClass, gaugeSublabelSizeVariants({ size }))}
          >
            {sublabel}
          </text>
        )}
      </svg>
    )
  },
)
