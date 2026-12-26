import * as React from 'react'
import {
  createMarqueeStrip,
  marqueeStripStyles,
  marqueeStripVariants,
  marqueeStripInnerClass,
  marqueeStripScrollOuterClass,
  marqueeStripScrollTrackClass,
  marqueeStripScrollGroupVariants,
  marqueeStripLabelClass,
  marqueeStripItemClass,
} from '@refraction-ui/marquee-strip'
import { cn } from '@refraction-ui/shared'

/** One stylesheet for the page, however many strips it has. */
const STYLE_HREF = 'refraction-ui/marquee-strip'

export interface MarqueeStripProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** Eyebrow label shown before the items (static mode only). */
  label?: string
  /** List of text items to display. */
  items: string[]
  /**
   * When `true` the items move from one end to the other, over and over. They
   * stop under the pointer, and stand still for someone who asked for less
   * motion.
   *
   * @default false
   */
  scroll?: boolean
}

/**
 * MarqueeStrip — a full-width label + tag strip, optionally scrolling.
 *
 * Static mode (`scroll={false}`, default): items flex-wrap in a row after the
 * label. Scroll mode: items loop continuously; they are rendered twice for a
 * seamless loop, the second time hidden from screen readers. Logic and
 * data attributes come from the headless `@refraction-ui/marquee-strip` core.
 */
export const MarqueeStrip = React.forwardRef<HTMLDivElement, MarqueeStripProps>(
  function MarqueeStrip({ label, items, scroll = false, className, ...props }, ref) {
    const api = createMarqueeStrip({ scroll })
    const texts = items.map((item, index) => (
      <span key={index} className={marqueeStripItemClass}>
        {item}
      </span>
    ))

    return (
      <div
        ref={ref}
        className={cn(marqueeStripVariants({ scroll: scroll ? 'true' : 'false' }), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {scroll ? (
          <div className={marqueeStripScrollOuterClass}>
            <style href={STYLE_HREF} precedence="refraction-ui">
              {marqueeStripStyles}
            </style>
            <div className={marqueeStripScrollTrackClass}>
              <div className={marqueeStripScrollGroupVariants()}>{texts}</div>
              <div aria-hidden="true" className={marqueeStripScrollGroupVariants({ copy: 'true' })}>
                {texts}
              </div>
            </div>
          </div>
        ) : (
          <div className={marqueeStripInnerClass}>
            {label != null && (
              <span className={marqueeStripLabelClass}>{label}</span>
            )}
            {texts}
          </div>
        )}
      </div>
    )
  },
)
