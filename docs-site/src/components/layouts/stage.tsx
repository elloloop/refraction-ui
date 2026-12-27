'use client'

import { useCallback, useEffect, useId, useLayoutEffect, useRef, useState, type CSSProperties } from 'react'
import Link from 'next/link'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { screenHrefOf, type ScreenState } from '@/app/layouts/guides'
import { Icon } from '../icons'
import { BAR, EDGE, NARROW, devices, fit, stageHeight, type Device } from './fit'
import { framed } from './framed'
import { messageFrom, say } from './messages'
import { Sketch } from './sketch'

const stateNames: Record<ScreenState, string> = {
  ready: 'Ready',
  loading: 'Loading',
  empty: 'Empty',
  error: 'Error',
  'read-only': 'Read only',
}

function Choice<Value extends string>({
  label,
  value,
  options,
  onChange,
}: {
  label: string
  value: Value | ''
  options: readonly (readonly [Value, string])[]
  onChange: (value: Value) => void
}) {
  const id = useId()
  return (
    <div className="flex min-w-0 items-center gap-2.5">
      <span id={id} className="text-sm text-muted-foreground max-sm:sr-only">
        {label}
      </span>
      <SegmentedControl size="sm" aria-labelledby={id} value={value} onValueChange={(next) => onChange(next as Value)}>
        {options.map(([option, name]) => (
          <SegmentedControlItem key={option} value={option}>
            {name}
          </SegmentedControlItem>
        ))}
      </SegmentedControl>
    </div>
  )
}

/** The screen of a layout, to be used, in the window of a desktop or on a phone. */
export function Stage({
  id,
  title,
  states,
  tint,
  after,
}: {
  id: string
  title: string
  states: ScreenState[]
  tint: number
  /** The id of what comes after it, for who does not want to go through the whole screen with the Tab key. */
  after: string
}) {
  const box = useRef<HTMLDivElement>(null)
  const frame = useRef<HTMLIFrameElement>(null)
  const [room, setRoom] = useState(0)
  const [chosen, setChosen] = useState<Device>()
  const [state, setState] = useState<ScreenState>('ready')
  const [drawn, setDrawn] = useState<ScreenState>()

  useLayoutEffect(() => {
    const observer = new ResizeObserver(([{ contentRect }]) => setRoom(contentRect.width))
    observer.observe(box.current!)
    return () => observer.disconnect()
  }, [])

  // Kept for the listener, which asks a screen that has just been drawn for the state chosen meanwhile.
  const wanted = useRef(state)
  const show = useCallback((next: ScreenState) => {
    wanted.current = next
    setState(next)
    if (frame.current?.contentWindow) say(frame.current.contentWindow, { screen: 'show', state: next })
  }, [])

  useEffect(() => {
    const onMessage = (event: MessageEvent) => {
      const source = frame.current?.contentWindow
      const message = messageFrom(event, source)
      if (message?.screen !== 'drawn') return
      setDrawn(message.state)
      if (message.state !== wanted.current) say(source!, { screen: 'show', state: wanted.current })
    }
    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  }, [])

  const device = chosen ?? (room < NARROW ? 'phone' : 'desktop')
  const phone = device === 'phone'
  const { width, height, scale, stage } = fit(device, room)
  const edge = phone ? EDGE : 0

  return (
    <section aria-label="Live screen" className="@container relative max-sm:-mx-4">
      <a
        href={`#${after}`}
        className="sr-only z-10 rounded-[var(--button-radius)] bg-background px-4 py-2 text-sm font-medium text-foreground focus:not-sr-only focus:absolute focus:left-4 focus:top-2"
      >
        Skip the live screen
      </a>
      <div className="mb-3 flex flex-wrap items-center gap-x-6 gap-y-2.5 max-sm:px-4 max-sm:[--rfr-segmented-control-item-height-sm:2.25rem]">
        <Choice
          label="Size"
          value={room ? device : ''}
          options={Object.entries(devices).map(([key, { name }]) => [key as Device, name] as const)}
          onChange={setChosen}
        />
        {states.length > 1 && (
          <Choice label="State" value={state} options={states.map((key) => [key, stateNames[key]] as const)} onChange={show} />
        )}
        <Link
          href={screenHrefOf({ id }, state)}
          target="_blank"
          prefetch={false}
          className="flex min-h-9 items-center gap-1.5 text-sm font-medium text-foreground underline-offset-4 hover:underline max-sm:min-h-11 sm:ml-auto"
        >
          Full window
          <Icon name="outside" width={14} height={14} className="text-muted-foreground" />
          <span className="sr-only">(opens in a new tab)</span>
        </Link>
      </div>

      <div
        ref={box}
        data-size="wide"
        data-device={device}
        style={
          {
            '--tint': `var(--chart-${tint})`,
            '--narrow': stageHeight.narrow,
            '--roomy': stageHeight.roomy,
            ...(room ? { height: stage } : {}),
          } as CSSProperties
        }
        className="stage relative flex h-(--narrow) items-center justify-center overflow-hidden border-y border-border transition-[height] duration-300 ease-out motion-reduce:transition-none sm:rounded-[var(--card-radius,var(--radius))] sm:border-x @[640px]:h-(--roomy)"
      >
        {room > 0 && (
          <div
            style={{
              width: width * scale + edge * 2,
              height: height * scale + (phone ? EDGE * 2 : BAR),
              padding: edge,
              borderRadius: phone ? 40 * scale + EDGE : undefined,
            }}
            className="stage-lift relative shrink-0 overflow-hidden rounded-[max(0.5rem,var(--radius))] bg-card ring-1 ring-border transition-[width,height,border-radius] duration-300 ease-out motion-reduce:transition-none"
          >
            {!phone && (
              <div aria-hidden="true" style={{ height: BAR }} className="flex items-center gap-1.5 border-b border-border px-3.5 text-xs text-muted-foreground">
                <span className="size-2.5 rounded-full bg-border" />
                <span className="size-2.5 rounded-full bg-border" />
                <span className="size-2.5 rounded-full bg-border" />
                <span className="ml-auto tabular-nums">
                  {width} × {height}
                </span>
              </div>
            )}
            <div
              style={{ width: width * scale, height: height * scale, borderRadius: phone ? 40 * scale : undefined }}
              className="relative mx-auto overflow-hidden bg-background"
            >
              <Sketch device={device} />
              <iframe
                ref={frame}
                src={framed(screenHrefOf({ id }))}
                title={`${title}, live`}
                // Until it is drawn, so that a field of the screen that takes the focus does not take it from the page.
                inert={drawn !== state}
                data-live={drawn !== undefined}
                style={{ width, height, transform: `scale(${scale})` }}
                className="absolute left-0 top-0 max-w-none origin-top-left border-0 opacity-0 transition-opacity duration-300 data-[live=true]:opacity-100 motion-reduce:transition-none"
              />
            </div>
          </div>
        )}
      </div>
    </section>
  )
}
