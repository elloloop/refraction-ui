import * as React from 'react'
import {
  eventCalendarChipMetaClass,
  eventCalendarCoveredClass,
  eventCalendarEventBodyClass,
  eventCalendarEventLeadClass,
  eventCalendarEventMetaClass,
  eventCalendarEventTitleClass,
  eventCalendarEventVariants,
  type EventCalendarEvent,
  type EventCalendarEventAppearance,
  type EventCalendarEventText,
} from '@refraction-ui/event-calendar'
import { cn } from '@refraction-ui/shared'

/** Shared wiring every rendered event needs from the calendar root. */
export interface EventCalendarEventWiring {
  /** Register the button under its focus key (for arrow-key roving between events). */
  register: (key: string, node: HTMLButtonElement | null) => void
  onSelect: (event: EventCalendarEvent, element: HTMLButtonElement) => void
  /** Whether a press on an event does something. */
  opens: boolean
  onKeyDown: (event: React.KeyboardEvent<HTMLButtonElement>, key: string, date: string) => void
}

export interface EventCalendarEventButtonProps {
  event: EventCalendarEvent
  text: EventCalendarEventText
  layout: 'timed' | 'bar' | 'chip'
  /** Unique key of this rendered piece (an event may render once per day). */
  focusKey: string
  /** Day this piece is drawn on (Escape returns the keyboard cursor there). */
  date: string
  wiring: EventCalendarEventWiring
  continuesBefore?: boolean
  continuesAfter?: boolean
  appearance?: EventCalendarEventAppearance
  /** The block leaves room below its words for a "+N more" on it. */
  roomBelow?: boolean
  /** How high the words of a timed block may be, when another event lies over its lower part. */
  wordsHeight?: string
  /** Short leading text for chips (e.g. the start time). */
  lead?: string
  style?: React.CSSProperties
}

/**
 * One event as a button. Its accessible name is the full description
 * (title, time range, day, category); the visible text repeats title, time
 * and category, so the colour fill is never the only signal.
 */
export function EventCalendarEventButton({
  event,
  text,
  layout,
  focusKey,
  date,
  wiring,
  continuesBefore = false,
  continuesAfter = false,
  appearance = 'solid',
  roomBelow = false,
  wordsHeight,
  lead,
  style,
}: EventCalendarEventButtonProps) {
  const register = React.useCallback(
    (node: HTMLButtonElement | null) => wiring.register(focusKey, node),
    [wiring, focusKey],
  )
  const color = event.color ?? 'primary'
  const meta = layout === 'timed' ? [text.time, event.category].filter(Boolean).join(' · ') : event.category

  const words = (
    <>
      <span className={eventCalendarEventTitleClass}>{event.title}</span>
      {meta && (
        <span className={layout === 'chip' ? eventCalendarChipMetaClass : eventCalendarEventMetaClass}>{meta}</span>
      )}
    </>
  )

  // A narrow block has no room for the arrows: the words come first.
  const markRoom =
    continuesBefore && continuesAfter
      ? '[@container_(max-width:4.49rem)]:hidden'
      : '[@container_(max-width:2.24rem)]:hidden'

  return (
    <button
      ref={register}
      type="button"
      aria-label={text.label}
      // It can still be reached and read.
      aria-disabled={wiring.opens ? undefined : true}
      data-event-key={focusKey}
      data-event-id={event.id}
      data-color={color}
      data-continues-before={continuesBefore ? '' : undefined}
      data-continues-after={continuesAfter ? '' : undefined}
      data-appearance={appearance}
      className={cn(
        eventCalendarEventVariants({ color, layout, appearance, opens: wiring.opens ? 'true' : 'false' }),
        roomBelow && 'pb-6',
      )}
      style={style}
      onClick={(press) => wiring.onSelect(event, press.currentTarget)}
      onKeyDown={(keyEvent) => wiring.onKeyDown(keyEvent, focusKey, date)}
    >
      {continuesBefore && (
        <span aria-hidden="true" className={markRoom}>
          {'‹'}
        </span>
      )}
      {lead && layout !== 'timed' && <span className={eventCalendarEventLeadClass}>{lead}</span>}
      {layout !== 'timed' ? (
        words
      ) : wordsHeight ? (
        // A box as high as what shows, so that whole lines are chosen by its height.
        <span data-covered="" className={eventCalendarCoveredClass} style={{ height: wordsHeight, maxHeight: '100%' }}>
          <span className={eventCalendarEventBodyClass}>{words}</span>
        </span>
      ) : (
        <span className={eventCalendarEventBodyClass}>{words}</span>
      )}
      {continuesAfter && (
        <span aria-hidden="true" className={cn('ms-auto', markRoom)}>
          {'›'}
        </span>
      )}
    </button>
  )
}
