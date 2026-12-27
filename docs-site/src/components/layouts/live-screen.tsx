'use client'

import { memo, useEffect, useRef, useState, type RefObject } from 'react'
import { screenHrefOf } from '@/app/layouts/guides'
import { devices, type Device } from './fit'
import { framed } from './framed'
import { messageFrom } from './messages'
import { Sketch } from './sketch'
import { createTurns } from './turns'

/** Whole pages, so only two of them load at a time. */
const takeTurn = createTurns(2)

/** A screen that has not said by then that it is drawn does not hold up the next one. */
const PATIENCE = 8000

/** True while the element is near the part of the page that is seen, and until it is far from it. */
function useNear(ref: RefObject<Element | null>) {
  const [near, setNear] = useState(false)

  useEffect(() => {
    if (!ref.current) return
    const watch = (rootMargin: string, tell: (inside: boolean) => void) => {
      const observer = new IntersectionObserver((entries) => tell(entries[entries.length - 1].isIntersecting), { rootMargin })
      observer.observe(ref.current!)
      return observer
    }
    const observers = [
      watch('250px 0px', (inside) => inside && setNear(true)),
      watch('1400px 0px', (inside) => !inside && setNear(false)),
    ]
    return () => observers.forEach((observer) => observer.disconnect())
  }, [ref])

  return near
}

/**
 * The screen itself, as it is on a desktop or a phone, drawn small. It is a
 * page in a frame, so that it is laid out for its own width and not for the
 * reader's. It can be seen and not used, and is let go again far from the screen.
 */
export const LiveScreen = memo(function LiveScreen({ id, device = 'desktop' }: { id: string; device?: Device }) {
  const box = useRef<HTMLDivElement>(null)
  const frame = useRef<HTMLIFrameElement>(null)
  const near = useNear(box)
  const [shown, setShown] = useState<'sketch' | 'loading' | 'drawn'>('sketch')
  const [scale, setScale] = useState(0)
  const { width, height } = devices[device]

  useEffect(() => {
    if (!box.current) return
    const observer = new ResizeObserver(([{ contentRect }]) => setScale(contentRect.width / width))
    observer.observe(box.current)
    return () => observer.disconnect()
  }, [width])

  useEffect(() => {
    if (!near) return
    let patience: ReturnType<typeof setTimeout> | undefined
    const giveBack = takeTurn(() => {
      setShown('loading')
      patience = setTimeout(() => giveBack(), PATIENCE)
    })
    const onMessage = (event: MessageEvent) => {
      if (messageFrom(event, frame.current?.contentWindow)?.screen !== 'drawn') return
      setShown('drawn')
      giveBack()
    }
    window.addEventListener('message', onMessage)
    return () => {
      window.removeEventListener('message', onMessage)
      clearTimeout(patience)
      giveBack()
      setShown('sketch')
    }
  }, [near])

  return (
    <div
      ref={box}
      inert
      aria-hidden="true"
      style={{ aspectRatio: `${width} / ${height}` }}
      className="relative w-full overflow-hidden bg-background"
    >
      <Sketch device={device} />
      {shown !== 'sketch' && scale > 0 && (
        <iframe
          ref={frame}
          src={framed(screenHrefOf({ id }))}
          title=""
          tabIndex={-1}
          data-live={shown === 'drawn'}
          style={{ width, height, transform: `scale(${scale})` }}
          className="absolute left-0 top-0 max-w-none origin-top-left border-0 opacity-0 transition-opacity duration-300 data-[live=true]:opacity-100 motion-reduce:transition-none"
        />
      )}
    </div>
  )
})
