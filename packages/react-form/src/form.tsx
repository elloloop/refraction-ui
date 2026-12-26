import * as React from 'react'
import {
  Controller,
  FormProvider,
  useFormContext,
  useFormState,
  type ControllerProps,
  type FieldPath,
  type FieldValues,
} from 'react-hook-form'
import { cn, devWarn } from '@refraction-ui/shared'
import { Slot } from '@refraction-ui/react-slot'
import {
  formDescriptionVariants,
  formErrorVariants,
  formItemVariants,
  formLabelVariants,
  formMessageVariants,
  formOptionalClass,
  formRequiredClass,
} from './form.styles.js'

/**
 * Form — RHF FormProvider wrapper.
 *
 * Spread the result of `useForm()` into <Form> so descendants can read the
 * form state via context. Renders no DOM of its own; consumers can place a
 * <form onSubmit={form.handleSubmit(...)}> inside.
 */
const Form = FormProvider

// -----------------------------------------------------------------------------
// Field context — bridges <FormField> and the inner Form* primitives.
// -----------------------------------------------------------------------------

type FormFieldContextValue<
  TFieldValues extends FieldValues = FieldValues,
  TName extends FieldPath<TFieldValues> = FieldPath<TFieldValues>,
> = {
  name: TName
}

const FormFieldContext = React.createContext<FormFieldContextValue | undefined>(
  undefined,
)

/** The words under a control, as far as they are on the page. */
type FormItemWords = { description: boolean; message: boolean }

type FormItemContextValue = {
  id: string
  words: FormItemWords
  required: boolean
  /** The words after the label of a field that may stay empty. */
  optionalWords?: string
  /** A description or a message says whether it is on the page. */
  report: (part: keyof FormItemWords, shown: boolean) => void
}

const FormItemContext = React.createContext<FormItemContextValue | undefined>(
  undefined,
)

/**
 * FormField — connects a named field to RHF's Controller and provides
 * field-name context to the descendants (FormLabel, FormControl, FormMessage).
 */
function FormField<
  TFieldValues extends FieldValues = FieldValues,
  TName extends FieldPath<TFieldValues> = FieldPath<TFieldValues>,
>(props: ControllerProps<TFieldValues, TName>) {
  return (
    <FormFieldContext.Provider value={{ name: props.name }}>
      <Controller {...props} />
    </FormFieldContext.Provider>
  )
}

/**
 * useFormField — read-only access to the current field context.
 *
 * Returns the per-field id collection plus the live RHF error state. Useful
 * when building custom form controls that want the same wiring as FormControl.
 */
function useFormField() {
  const fieldContext = React.useContext(FormFieldContext)
  const itemContext = React.useContext(FormItemContext)
  const formContext = useFormContext()
  // useFormState subscribes to the specific field's error state, which keeps
  // re-renders narrow and works correctly with RHF v7 lazy subscriptions.
  const { errors } = useFormState({
    control: formContext?.control,
    name: fieldContext?.name as never,
    exact: true,
  })

  if (!fieldContext) {
    devWarn(
      'react-form/use-form-field-outside-form-field',
      'useFormField (via FormLabel/FormControl/FormDescription/FormMessage) must be used inside a <FormField>. The missing FormFieldContext makes this throw.',
    )
    throw new Error('useFormField must be used within a <FormField>')
  }
  if (!itemContext) {
    devWarn(
      'react-form/use-form-field-outside-form-item',
      'useFormField (via FormLabel/FormControl/FormDescription/FormMessage) must be used inside a <FormItem>. The missing FormItemContext makes this throw.',
    )
    throw new Error('useFormField must be used within a <FormItem>')
  }

  const { id } = itemContext
  const error = getNestedError(errors, fieldContext.name)

  return {
    id,
    name: fieldContext.name,
    formItemId: `${id}-form-item`,
    formDescriptionId: `${id}-form-item-description`,
    formMessageId: `${id}-form-item-message`,
    error,
    invalid: Boolean(error),
  }
}

// Walks a dot/bracket path through RHF's errors object. Mirrors the path
// semantics of FieldPath without pulling in lodash.get.
function getNestedError(
  errors: Record<string, unknown> | undefined,
  name: string,
): { message?: string; type?: string } | undefined {
  if (!errors) return undefined
  const segments = name.replace(/\[(\w+)\]/g, '.$1').split('.')
  let cursor: unknown = errors
  for (const seg of segments) {
    if (cursor && typeof cursor === 'object' && seg in (cursor as object)) {
      cursor = (cursor as Record<string, unknown>)[seg]
    } else {
      return undefined
    }
  }
  return cursor as { message?: string; type?: string } | undefined
}

// -----------------------------------------------------------------------------
// FormItem — emits a stable id used by Label/Control/Description/Message.
// -----------------------------------------------------------------------------

interface FormItemProps extends React.HTMLAttributes<HTMLDivElement> {
  /**
   * Marks the label with an asterisk, and the control as required for a screen
   * reader. The `rules` of the field check it.
   */
  required?: boolean
  /** Says after the label that the field may stay empty. A required field never says so. */
  optional?: boolean
  /** The words `optional` shows. */
  optionalLabel?: string
}

// React 18 warns about a layout effect on the server, where none runs.
const useIsomorphicLayoutEffect =
  typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** Whether `part` is written somewhere in `node`. */
function holds(node: React.ReactNode, part: React.ElementType): boolean {
  if (Array.isArray(node)) return node.some((child) => holds(child, part))
  if (!React.isValidElement<{ children?: React.ReactNode }>(node)) return false
  return node.type === part || holds(node.props.children, part)
}

const FormItem = React.forwardRef<HTMLDivElement, FormItemProps>(
  function FormItem(
    { className, required = false, optional = false, optionalLabel = '(optional)', ...props },
    ref,
  ) {
    const id = React.useId()
    // On the server a control comes before the words under it, so it goes by what is written
    // here. Once they are on the page they say so themselves, also from inside another component.
    const [words, setWords] = React.useState<FormItemWords>(() => ({
      description: holds(props.children, FormDescription),
      message: holds(props.children, FormMessage),
    }))
    const shown = React.useRef<FormItemWords>({ description: false, message: false })
    const settle = React.useCallback(() => {
      const { description, message } = shown.current
      setWords((now) =>
        now.description === description && now.message === message ? now : { description, message },
      )
    }, [])
    const report = React.useCallback(
      (part: keyof FormItemWords, isShown: boolean) => {
        shown.current[part] = isShown
        settle()
      },
      [settle],
    )
    // After the effects of the parts, for one that is written here and never drawn.
    useIsomorphicLayoutEffect(settle, [settle])

    const optionalWords = optional && !required ? optionalLabel : undefined
    const context = React.useMemo(
      () => ({ id, words, report, required, optionalWords }),
      [id, words, report, required, optionalWords],
    )
    return (
      <FormItemContext.Provider value={context}>
        <div ref={ref} className={cn(formItemVariants(), className)} {...props} />
      </FormItemContext.Provider>
    )
  },
)

/** Tells the item around it whether these words are on the page, so that the control names them. */
function useReport(part: keyof FormItemWords, shown: boolean) {
  const report = React.useContext(FormItemContext)?.report
  useIsomorphicLayoutEffect(() => {
    report?.(part, shown)
    return () => report?.(part, false)
  }, [report, part, shown])
}

// -----------------------------------------------------------------------------
// FormLabel
// -----------------------------------------------------------------------------

interface FormLabelProps extends React.LabelHTMLAttributes<HTMLLabelElement> {}

const FormLabel = React.forwardRef<HTMLLabelElement, FormLabelProps>(
  function FormLabel({ className, children, ...props }, ref) {
    const { invalid, formItemId } = useFormField()
    const item = React.useContext(FormItemContext)
    const mark = item?.required ? (
      <span aria-hidden="true" className={formRequiredClass}>
        *
      </span>
    ) : item?.optionalWords ? (
      <span className={formOptionalClass}>{` ${item.optionalWords}`}</span>
    ) : null
    return (
      <label
        ref={ref}
        htmlFor={formItemId}
        data-invalid={invalid ? '' : undefined}
        className={cn(formLabelVariants({ invalid: invalid ? 'true' : 'false' }), className)}
        {...props}
      >
        {mark ? (
          <>
            {children}
            {mark}
          </>
        ) : (
          children
        )}
      </label>
    )
  },
)

// -----------------------------------------------------------------------------
// FormControl — Slot that injects id/aria-describedby/aria-invalid/aria-required.
// -----------------------------------------------------------------------------

interface FormControlProps extends React.HTMLAttributes<HTMLElement> {
  children?: React.ReactNode
}

const FormControl = React.forwardRef<HTMLElement, FormControlProps>(
  function FormControl({ ...props }, ref) {
    const { invalid, formItemId, formDescriptionId, formMessageId } =
      useFormField()
    const item = React.useContext(FormItemContext)
    const words = item?.words
    const describedBy = [
      words?.description && formDescriptionId,
      invalid && words?.message && formMessageId,
    ].filter(Boolean)
    return (
      <Slot
        ref={ref}
        id={formItemId}
        aria-describedby={describedBy.join(' ') || undefined}
        aria-invalid={invalid || undefined}
        aria-required={item?.required || undefined}
        {...props}
      />
    )
  },
)

// -----------------------------------------------------------------------------
// FormDescription
// -----------------------------------------------------------------------------

interface FormDescriptionProps
  extends React.HTMLAttributes<HTMLParagraphElement> {}

const FormDescription = React.forwardRef<
  HTMLParagraphElement,
  FormDescriptionProps
>(function FormDescription({ className, ...props }, ref) {
  const { formDescriptionId } = useFormField()
  useReport('description', true)
  return (
    <p
      ref={ref}
      id={formDescriptionId}
      className={cn(formDescriptionVariants(), className)}
      {...props}
    />
  )
})

// -----------------------------------------------------------------------------
// FormMessage
// -----------------------------------------------------------------------------

interface FormMessageProps extends React.HTMLAttributes<HTMLParagraphElement> {}

const FormMessage = React.forwardRef<HTMLParagraphElement, FormMessageProps>(
  function FormMessage({ className, children, ...props }, ref) {
    const { error, formMessageId } = useFormField()
    const body = error?.message ? String(error.message) : children
    useReport('message', Boolean(body))
    if (!body) return null
    return (
      <p
        ref={ref}
        id={formMessageId}
        className={cn(formMessageVariants(), className)}
        {...props}
      >
        {body}
      </p>
    )
  },
)

// -----------------------------------------------------------------------------
// FormError
// -----------------------------------------------------------------------------

interface FormErrorProps extends React.HTMLAttributes<HTMLDivElement> {}

/** The message of `root`, or of the first of its kinds, such as `root.server`. */
function getRootMessage(errors: Record<string, unknown> | undefined): string | undefined {
  const root = getNestedError(errors, 'root')
  if (root?.message) return String(root.message)
  for (const kind of Object.keys(root ?? {})) {
    const message = getNestedError(errors, `root.${kind}`)?.message
    if (message) return String(message)
  }
  return undefined
}

const ErrorIcon = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <circle cx="12" cy="12" r="10" />
    <path d="M12 8v4M12 16h.01" />
  </svg>
)

/**
 * FormError — what went wrong with the form as a whole, such as a server that
 * refused it: the message given to `setError('root', …)`, or its children while
 * there is none. A screen reader reads it out as it appears. Draws nothing when
 * both are empty.
 */
const FormError = React.forwardRef<HTMLDivElement, FormErrorProps>(
  function FormError({ className, children, ...props }, ref) {
    const { control } = useFormContext()
    const { errors } = useFormState({ control })
    const body = getRootMessage(errors) ?? children
    if (!body) return null
    return (
      <div ref={ref} role="alert" className={cn(formErrorVariants(), className)} {...props}>
        {ErrorIcon}
        <div className="min-w-0 flex-1">{body}</div>
      </div>
    )
  },
)

export {
  Form,
  FormControl,
  FormDescription,
  FormError,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
  useFormField,
}

export type {
  FormItemProps,
  FormLabelProps,
  FormControlProps,
  FormDescriptionProps,
  FormErrorProps,
  FormMessageProps,
}
