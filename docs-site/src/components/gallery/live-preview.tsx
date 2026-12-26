'use client'

import { Component, Suspense, lazy, memo, useEffect, useLayoutEffect, useRef, useState, type ReactNode } from 'react'
import { previews } from '@/app/components/previews.generated'
import type { CatalogComponent } from '@/app/components/catalog'
import { Sketch } from './sketch'

const lazyPreviews = Object.fromEntries(Object.entries(previews).map(([slug, load]) => [slug, lazy(load)]))

/** A preview that fails leaves the drawing in its place, and the page whole. */
class Fallback extends Component<{ instead: ReactNode; children: ReactNode }, { failed: boolean }> {
  state = { failed: false }

  static getDerivedStateFromError() {
    return { failed: true }
  }

  render() {
    return this.state.failed ? this.props.instead : this.props.children
  }
}

/** True from the moment the element comes near the screen. */
function useNear<T extends Element>() {
  const ref = useRef<T>(null)
  const [near, setNear] = useState(false)

  useEffect(() => {
    if (near || !ref.current) return
    const options = { rootMargin: '700px 0px', scrollMargin: '0px 400px' }
    const observer = new IntersectionObserver((entries) => {
      if (entries.some((entry) => entry.isIntersecting)) setNear(true)
    }, options)
    observer.observe(ref.current)
    return () => observer.disconnect()
  }, [near])

  return [ref, near] as const
}

const sizes = {
  // The width a preview is laid out in, how far it may grow, and the part of the stage it may fill.
  plain: { width: 320, grow: 1.12, across: 0.88, down: 0.84 },
  wide: { width: 560, grow: 1.2, across: 0.91, down: 0.84 },
  lead: { width: 560, grow: 1.25, across: 0.88, down: 0.86 },
}

/** A stage narrower than this, as on a phone, has the preview laid out for a narrow tile. */
const narrow = 480

/**
 * Lays the preview out at its own size, then scales it to sit well in the stage
 * around it. It is a container, so `@md:` in a preview is its form in a large tile.
 */
function Fitted({ size, children }: { size: keyof typeof sizes; children: ReactNode }) {
  const canvas = useRef<HTMLDivElement>(null)
  const { width, grow, across, down } = sizes[size]

  useLayoutEffect(() => {
    const element = canvas.current
    const stage = element?.parentElement
    if (!element || !stage) return

    const fit = () => {
      element.style.width = `${stage.clientWidth < narrow ? sizes.plain.width : width}px`
      const drawnAt = element.getBoundingClientRect().width / element.offsetWidth
      // The boxes as they are on the screen, as a drawing (svg) has no other size.
      const boxes = Array.from(element.children, (part) => part.getBoundingClientRect()).filter((box) => box.width)
      if (!boxes.length || !drawnAt || !stage.clientWidth) return
      const contentWidth =
        (Math.max(...boxes.map((box) => box.right)) - Math.min(...boxes.map((box) => box.left))) / drawnAt
      const contentHeight =
        (Math.max(...boxes.map((box) => box.bottom)) - Math.min(...boxes.map((box) => box.top))) / drawnAt
      if (!contentHeight) return
      const scale = Math.min(
        // On a phone the tiles are small, and so close that the sizes are compared.
        stage.clientWidth < 300 ? 1 : grow,
        (stage.clientWidth * across) / contentWidth,
        (stage.clientHeight * down) / contentHeight,
      )
      element.style.transform = `translate(-50%, -50%) scale(${scale.toFixed(3)})`
      element.style.opacity = '1'
    }

    // It reports each new part once before it is painted, which is the first fit.
    const observer = new ResizeObserver(fit)
    observer.observe(stage)
    const watchParts = () => Array.from(element.children).forEach((part) => observer.observe(part))
    const arrivals = new MutationObserver(() => {
      watchParts()
      fit()
    })
    arrivals.observe(element, { childList: true })
    watchParts()
    return () => {
      observer.disconnect()
      arrivals.disconnect()
    }
  }, [width, grow, across, down])

  return (
    <div
      ref={canvas}
      style={{ width, opacity: 0, transform: 'translate(-50%, -50%)' }}
      className="stage-canvas @container absolute left-1/2 top-1/2 flex items-center justify-center gap-2 text-left transition-opacity duration-300 motion-reduce:transition-none"
    >
      {children}
    </div>
  )
}

/**
 * The component itself, drawn once it comes near the screen. It can be seen
 * and not used: the tile around it is one link.
 */
export const LivePreview = memo(function LivePreview({
  component,
  size = 'plain',
}: {
  component: CatalogComponent
  size?: keyof typeof sizes
}) {
  const [stage, near] = useNear<HTMLDivElement>()
  const Preview = lazyPreviews[component.slug]
  const sketch = <Sketch kind={component.sketch} large={size === 'lead'} />

  return (
    <div ref={stage} inert aria-hidden="true" className="absolute inset-0 overflow-hidden">
      {Preview ? (
        near && (
          <Fallback instead={<div className="flex h-full items-center justify-center">{sketch}</div>}>
            <Suspense fallback={null}>
              <Fitted size={size}>
                <Preview />
              </Fitted>
            </Suspense>
          </Fallback>
        )
      ) : (
        <div className="flex h-full items-center justify-center px-6">{sketch}</div>
      )}
    </div>
  )
})
