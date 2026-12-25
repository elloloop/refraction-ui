import * as React from 'react'

/**
 * Minimal Slot implementation — the shared `asChild` primitive.
 *
 * Why not @radix-ui/react-slot? Per package policy, no external runtime deps
 * are allowed in @refraction-ui/* packages. This Slot does the small amount
 * of work we actually need:
 *   - Forwards a single React child
 *   - Merges incoming props onto that child (event handlers are chained,
 *     className is concatenated, style is shallow-merged)
 *   - Merges refs (callback refs, their cleanup functions, and ref objects)
 *
 * It is intentionally simpler than Radix Slot — no <Slottable/>, no asChild
 * recursion. `asChild` components render exactly one child element, which is
 * all we need here. Non-element children (text, arrays, null) render nothing.
 */
export interface SlotProps extends React.HTMLAttributes<HTMLElement> {
  children?: React.ReactNode
}

export const Slot = React.forwardRef<HTMLElement, SlotProps>(function Slot(
  props,
  forwardedRef,
) {
  const { children, ...slotProps } = props
  const child = React.isValidElement(children)
    ? (children as React.ReactElement<Record<string, unknown>>)
    : null
  const childRef = child ? refOf(child) : undefined
  // A new callback on every render would detach and attach both refs each time.
  const ref = React.useMemo(
    () => composeRefs(forwardedRef as React.Ref<unknown>, childRef),
    [forwardedRef, childRef],
  )

  if (!child) return null

  return React.cloneElement(child, {
    ...mergeProps(slotProps as Record<string, unknown>, child.props),
    ref,
  })
})

/**
 * In React 19 `ref` is a regular prop; in React 18 it's hoisted onto the
 * element. The element's own field is read only when the prop isn't there,
 * because React 19 warns about reading it.
 */
function refOf(child: React.ReactElement<Record<string, unknown>>): React.Ref<unknown> | undefined {
  if ('ref' in child.props) return child.props.ref as React.Ref<unknown> | undefined
  return (child as { ref?: React.Ref<unknown> }).ref
}

function mergeProps(
  slotProps: Record<string, unknown>,
  childProps: Record<string, unknown>,
): Record<string, unknown> {
  const merged: Record<string, unknown> = { ...slotProps }

  for (const key of Object.keys(childProps)) {
    const slotValue = slotProps[key]
    const childValue = childProps[key]

    // Chain event handlers: the child's own runs first, then the slot's.
    if (/^on[A-Z]/.test(key) && typeof slotValue === 'function' && typeof childValue === 'function') {
      merged[key] = (...args: unknown[]) => {
        const child = childValue as (...a: unknown[]) => unknown
        const slot = slotValue as (...a: unknown[]) => unknown
        child(...args)
        slot(...args)
      }
    } else if (key === 'className') {
      merged[key] = [slotValue, childValue].filter(Boolean).join(' ')
    } else if (key === 'style') {
      merged[key] = { ...(slotValue as object), ...(childValue as object) }
    } else if (childValue !== undefined) {
      // Child wins for non-event, non-merged props
      merged[key] = childValue
    }
  }

  return merged
}

type PossibleRef = React.Ref<unknown> | undefined

/** What a callback ref gives back: in React 19, a function that undoes it. */
type RefCleanup = void | (() => void)

function attach(ref: NonNullable<PossibleRef>, node: unknown): RefCleanup {
  if (typeof ref === 'function') return (ref as (node: unknown) => RefCleanup)(node)
  ;(ref as React.MutableRefObject<unknown>).current = node
}

/**
 * One ref that fills all of them, or none when there is none to fill, since a
 * child that takes no ref would warn about being given one. React 19 calls the
 * function a callback ref returns instead of calling the ref with `null`, so
 * once one of them returns such a function, the others are cleared with it.
 */
function composeRefs(...refs: PossibleRef[]): PossibleRef {
  const given = refs.filter((ref): ref is NonNullable<PossibleRef> => ref != null)
  if (given.length < 2) return given[0]

  return (node: unknown) => {
    const cleanups = given.map((ref) => attach(ref, node))
    if (!cleanups.some((cleanup) => typeof cleanup === 'function')) return undefined
    return () =>
      given.forEach((ref, i) => {
        const cleanup = cleanups[i]
        if (typeof cleanup === 'function') cleanup()
        else attach(ref, null)
      })
  }
}
