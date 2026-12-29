import * as React from 'react'
import {
  createAnimatedText,
  createTypewriter,
  animatedTextEnterVariants,
  animatedTextStyles,
  animatedTextVariants,
  typewriterRestClass,
  typewriterVariants,
  type AnimatedTextProps as CoreAnimatedTextProps,
  type EnteringTextProps as CoreEnteringTextProps,
  type TypewriterProps as CoreTypewriterProps,
} from '@refraction-ui/animated-text'
import { cn } from '@refraction-ui/shared'

/** One stylesheet for the page, however many texts move on it. */
const styles = (
  <style href="refraction-ui/animated-text" precedence="refraction-ui">
    {animatedTextStyles}
  </style>
)

/** Asked for when a motion starts, never while rendering: a server cannot know. */
function prefersReducedMotion(): boolean {
  return (
    typeof globalThis.matchMedia === 'function' &&
    globalThis.matchMedia('(prefers-reduced-motion: reduce)').matches
  )
}

/** What was given last, so that another function does not start a motion over. */
function useLatest<T>(value: T): React.RefObject<T> {
  const latest = React.useRef(value)
  React.useEffect(() => {
    latest.current = value
  })
  return latest
}

type SpanProps = Omit<React.HTMLAttributes<HTMLSpanElement>, 'children'>

/* ------------------------------------------------------------------ */
/*  AnimatedText — a word carousel, or a text that comes in            */
/* ------------------------------------------------------------------ */

/** Give it `words` to go through, or one `text` that comes in once. */
export interface AnimatedTextProps
  extends SpanProps,
    Partial<CoreAnimatedTextProps>,
    Partial<CoreEnteringTextProps> {}

export const AnimatedText = React.forwardRef<HTMLSpanElement, AnimatedTextProps>(
  function AnimatedText(
    { words = [], interval, transitionDuration, text, type, duration, onFinished, ...props },
    ref,
  ) {
    return text === undefined ? (
      <WordCarousel
        ref={ref}
        words={words}
        interval={interval}
        transitionDuration={transitionDuration}
        {...props}
      />
    ) : (
      <EnteringText
        ref={ref}
        text={text}
        type={type}
        duration={duration}
        onFinished={onFinished}
        {...props}
      />
    )
  },
)

const EnteringText = React.forwardRef<HTMLSpanElement, SpanProps & CoreEnteringTextProps>(
  function EnteringText(
    { text, type = 'fade', duration = 500, onFinished, className, style, ...props },
    ref,
  ) {
    const finished = useLatest(onFinished)

    React.useEffect(() => {
      const timer = setTimeout(() => finished.current?.(), prefersReducedMotion() ? 0 : duration)
      return () => clearTimeout(timer)
    }, [text, type, duration, finished])

    return (
      <span
        // Another text comes in as the first one did.
        key={`${type} ${text}`}
        ref={ref}
        className={cn(animatedTextEnterVariants({ type }), className)}
        style={{ animationDuration: `${duration}ms`, ...style }}
        {...props}
      >
        {styles}
        {text}
      </span>
    )
  },
)

const WordCarousel = React.forwardRef<HTMLSpanElement, SpanProps & CoreAnimatedTextProps>(
  function WordCarousel(
    { words, interval = 2500, transitionDuration = 1000, className, style, ...props },
    ref,
  ) {
    const [index, setIndex] = React.useState(0)
    const [isExiting, setIsExiting] = React.useState(false)
    const count = words.length

    React.useEffect(() => {
      if (count <= 1) return
      let fade: ReturnType<typeof setTimeout> | undefined
      const next = () => {
        setIndex((current) => (current + 1) % count)
        setIsExiting(false)
      }
      const tick = setInterval(() => {
        if (prefersReducedMotion()) {
          next()
        } else {
          setIsExiting(true)
          fade = setTimeout(next, transitionDuration / 2)
        }
      }, interval)

      return () => {
        clearInterval(tick)
        clearTimeout(fade)
        setIsExiting(false)
      }
    }, [count, interval, transitionDuration])

    const api = createAnimatedText({ words })
    api.state.currentIndex = count > 0 ? index % count : 0

    return (
      <span
        ref={ref}
        className={cn(animatedTextVariants({ state: isExiting ? 'exiting' : 'entering' }), className)}
        // Half of the time to leave, half to come back.
        style={{ transitionDuration: `${transitionDuration / 2}ms`, ...style }}
        aria-live="polite"
        aria-atomic="true"
        {...props}
      >
        {api.getCurrentWord()}
      </span>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  TypewriterText — char-by-char reveal                               */
/* ------------------------------------------------------------------ */

export interface TypewriterTextProps
  extends SpanProps,
    CoreTypewriterProps {}

export const TypewriterText = React.forwardRef<HTMLSpanElement, TypewriterTextProps>(
  function TypewriterText(
    { text, speed = 50, startDelay = 0, onFinished, className, ...props },
    ref,
  ) {
    const [typed, setTyped] = React.useState(0)
    const finished = useLatest(onFinished)

    React.useEffect(() => {
      const still = prefersReducedMotion()
      // A whole character as a reader sees it: an emoji can be several code points.
      const characters = Array.from(new Intl.Segmenter().segment(text), (part) => part.segment)
      let next = still ? characters.length : 0
      let count = still ? text.length : 0
      let timer: ReturnType<typeof setTimeout>
      const type = () => {
        if (count < text.length) {
          count += characters[next++]!.length
          setTyped(count)
        }
        if (count < text.length) timer = setTimeout(type, speed)
        else finished.current?.()
      }
      setTyped(count)
      timer = setTimeout(type, still ? 0 : startDelay)

      return () => clearTimeout(timer)
    }, [text, speed, startDelay, finished])

    const api = createTypewriter({ text })
    api.state.currentIndex = typed
    const visible = api.getVisibleText()

    return (
      <span ref={ref} className={cn(className)} role="img" aria-label={text} {...props}>
        {styles}
        <span className={typewriterVariants({ cursor: api.isComplete() ? 'hidden' : 'blinking' })}>
          {visible}
        </span>
        {!api.isComplete() && (
          <span className={typewriterRestClass}>{text.slice(visible.length)}</span>
        )}
      </span>
    )
  },
)
