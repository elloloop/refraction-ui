import * as React from 'react'
import {
  createField,
  fieldControlClass,
  fieldErrorId,
  fieldHintId,
  fieldLabelId,
  fieldOptionalClass,
  fieldRequiredClass,
  fieldWordsClass,
  mergeDescribedBy,
  type FieldLayout,
  type FieldLabelTone,
} from '@refraction-ui/field'
import { cn, devWarn } from '@refraction-ui/shared'

export type { FieldLayout, FieldLabelTone }

/** Props a render-function child spreads onto its control. */
export interface FieldControlProps {
  id: string
  'aria-describedby'?: string
  'aria-invalid'?: true
  'aria-required'?: true
}

export interface FieldProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'children'> {
  /** The visible label — also the control's accessible name. */
  label: React.ReactNode
  /**
   * The control. A single element is given an id (its own, or a generated
   * one) that the label points at, and is described by the hint or the
   * error. For a control nested inside a wrapper, pass a function: it
   * receives the `id` and the ARIA attributes to spread onto the control.
   */
  children: React.ReactNode | ((control: FieldControlProps) => React.ReactNode)
  /** Helper copy under the control. Its id is `<control id>-hint`. */
  hint?: React.ReactNode
  /**
   * What is wrong with the value. Takes the place of the hint, marks the
   * control as invalid and is read out when it appears. Its id is
   * `<control id>-error`.
   */
  error?: React.ReactNode
  /** Marks the label with an asterisk, and the control as required for a screen reader. */
  required?: boolean
  /** Says after the label that the field may stay empty. A required field never says so. */
  optional?: boolean
  /** The words `optional` shows. */
  optionalLabel?: string
  /**
   * The id of the control the label names. Use it when the control is not
   * the direct child; the child is then left untouched.
   */
  htmlFor?: string
  /**
   * `stacked` (default) puts the label above; `inline` beside a checkbox or
   * switch; `horizontal` at the start of a row that ends in the control, as in
   * a list of settings. A control that finds no room there goes below.
   */
  layout?: FieldLayout
  /** Grow to fill spare room in a wrapping row. */
  grow?: boolean
  /** Label typography: a regular form label, or a small uppercase eyebrow. */
  labelTone?: FieldLabelTone
}

type ControlElement = React.ReactElement<
  { id?: string } & Pick<React.AriaAttributes, 'aria-describedby' | 'aria-invalid' | 'aria-required'>
>

/** Whether there is anything to read: `error={touched && message}` gives false or '' while all is well. */
function hasWords(node: React.ReactNode): boolean {
  if (typeof node === 'string') return node.trim() !== ''
  return node != null && typeof node !== 'boolean'
}

function isControlElement(node: React.ReactNode): node is ControlElement {
  return React.isValidElement(node) && node.type !== React.Fragment
}

/**
 * Field — a labelled form control with an optional hint or error. Works with
 * any control and any (or no) form library. The label points at the control by
 * id rather than wrapping it, so a control with its own buttons (a password
 * reveal, a clear button) keeps a clean accessible name.
 */
export const Field = React.forwardRef<HTMLDivElement, FieldProps>(function Field(
  {
    label,
    children,
    hint,
    error,
    required = false,
    optional = false,
    optionalLabel = '(optional)',
    htmlFor,
    layout = 'stacked',
    grow = false,
    labelTone = 'default',
    className,
    ...props
  },
  ref,
) {
  const invalid = hasWords(error)
  const api = createField({ layout, grow, labelTone, invalid })
  const autoId = React.useId()
  const generatedId = `${autoId}control`
  const hasHint = !invalid && hasWords(hint)

  /** The words under a control with this id. */
  const wordsId = (id: string) =>
    invalid ? fieldErrorId(id) : hasHint ? fieldHintId(id) : undefined

  let controlId: string | undefined
  let control: React.ReactNode

  if (typeof children === 'function') {
    controlId = htmlFor ?? generatedId
    control = children({
      id: controlId,
      'aria-describedby': wordsId(controlId),
      'aria-invalid': invalid || undefined,
      'aria-required': required || undefined,
    })
  } else if (
    isControlElement(children) &&
    (htmlFor === undefined || children.props.id === htmlFor)
  ) {
    controlId = htmlFor ?? children.props.id ?? generatedId
    control = React.cloneElement(children, {
      id: controlId,
      'aria-describedby': mergeDescribedBy(
        children.props['aria-describedby'],
        wordsId(controlId),
      ),
      // Only what the field knows: a control may bring its own.
      ...(invalid ? { 'aria-invalid': children.props['aria-invalid'] ?? true } : {}),
      ...(required ? { 'aria-required': children.props['aria-required'] ?? true } : {}),
    })
  } else {
    controlId = htmlFor
    control = children
  }

  if (controlId === undefined) {
    devWarn(
      'react-field/unlabelled-control',
      'Field could not find the control its label names. Pass a single control element, a render function, or htmlFor with the control id.',
    )
  }

  // A `label` names a form control by itself. A group of several, such as a
  // radio group, is an element that no `label` can name, so it takes the id.
  const labelId = fieldLabelId(controlId ?? generatedId)
  React.useEffect(() => {
    const group = controlId === undefined ? null : document.getElementById(controlId)
    if (!group || 'labels' in group || group.hasAttribute('aria-label') || group.hasAttribute('aria-labelledby')) return
    group.setAttribute('aria-labelledby', labelId)
    return () => {
      if (group.getAttribute('aria-labelledby') === labelId) group.removeAttribute('aria-labelledby')
    }
  })

  const labelNode = (
    <label data-slot="field-label" id={labelId} htmlFor={controlId} className={api.labelClass}>
      {label}
      {required && (
        <span aria-hidden="true" data-slot="field-required" className={fieldRequiredClass}>
          *
        </span>
      )}
      {optional && !required && (
        <span data-slot="field-optional" className={fieldOptionalClass}>{` ${optionalLabel}`}</span>
      )}
    </label>
  )

  // Keyed, so that an error is a new element, which a screen reader reads out.
  const words = invalid ? (
    <p
      key="error"
      role="alert"
      data-slot="field-error"
      id={fieldErrorId(controlId ?? generatedId)}
      className={api.errorClass}
    >
      {error}
    </p>
  ) : hasHint ? (
    <p
      key="hint"
      data-slot="field-hint"
      id={fieldHintId(controlId ?? generatedId)}
      className={api.hintClass}
    >
      {hint}
    </p>
  ) : null

  return (
    <div
      ref={ref}
      className={cn(api.rootClass, className)}
      {...api.dataAttributes}
      {...props}
    >
      {layout === 'horizontal' ? (
        <>
          <div data-slot="field-words" className={fieldWordsClass}>
            {labelNode}
            {words}
          </div>
          <div data-slot="field-control" className={fieldControlClass}>
            {control}
          </div>
        </>
      ) : layout === 'inline' ? (
        <>
          {control}
          {labelNode}
          {words}
        </>
      ) : (
        <>
          {labelNode}
          {control}
          {words}
        </>
      )}
    </div>
  )
})
