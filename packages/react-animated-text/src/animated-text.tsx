import * as React from 'react'
import {
  createAnimatedText,
  createTypewriter,
  animatedTextVariants,
  typewriterRestClass,
  typewriterStyles,
  typewriterVariants,
  type AnimatedTextProps as CoreAnimatedTextProps,
  type TypewriterProps as CoreTypewriterProps,
} from '@refraction-ui/animated-text'
import { cn } from '@refraction-ui/shared'

/** One stylesheet for the page, however many typewriters it has. */
const STYLE_HREF = 'refraction-ui/animated-text'

/** Asked for when a motion starts, never while rendering: a server cannot know. */
function prefersReducedMotion(): boolean {
  return (
    typeof globalThis.matchMedia === 'function' &&
    globalThis.matchMedia('(prefers-reduced-motion: reduce)').matches
  )
}

/* ------------------------------------------------------------------ */
/*  AnimatedText — word carousel                                       */
/* ------------------------------------------------------------------ */

export interface AnimatedTextProps
  extends Omit<React.HTMLAttributes<HTMLSpanElement>, 'children'>,
    CoreAnimatedTextProps {}

export const AnimatedText = React.forwardRef<HTMLSpanElement, AnimatedTextProps>(
  function AnimatedText(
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
  extends Omit<React.HTMLAttributes<HTMLSpanElement>, 'children'>,
    CoreTypewriterProps {}

export const TypewriterText = React.forwardRef<HTMLSpanElement, TypewriterTextProps>(
  function TypewriterText({ text, speed = 50, startDelay = 0, className, ...props }, ref) {
    const [typed, setTyped] = React.useState(0)

    React.useEffect(() => {
      if (prefersReducedMotion()) {
        setTyped(text.length)
        return
      }

      let count = 0
      let timer: ReturnType<typeof setTimeout>
      const type = () => {
        if (count >= text.length) return
        // A whole character: an emoji is two or more units long.
        count += String.fromCodePoint(text.codePointAt(count)!).length
        setTyped(count)
        timer = setTimeout(type, speed)
      }
      setTyped(0)
      timer = setTimeout(type, startDelay)

      return () => clearTimeout(timer)
    }, [text, speed, startDelay])

    const api = createTypewriter({ text })
    api.state.currentIndex = typed
    const visible = api.getVisibleText()

    return (
      <span ref={ref} className={cn(className)} role="img" aria-label={text} {...props}>
        <style href={STYLE_HREF} precedence="refraction-ui">
          {typewriterStyles}
        </style>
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
