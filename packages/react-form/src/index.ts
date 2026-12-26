export {
  Form,
  FormControl,
  FormDescription,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
  useFormField,
  type FormItemProps,
  type FormLabelProps,
  type FormControlProps,
  type FormDescriptionProps,
  type FormMessageProps,
} from './form.js'

export {
  formDescriptionVariants,
  formItemVariants,
  formLabelVariants,
  formMessageVariants,
  formTokens,
} from './form.styles.js'

export { Slot, type SlotProps } from '@refraction-ui/react-slot'

// Re-export the most commonly used react-hook-form bits for convenience so
// consumers don't need a second import. react-hook-form is a peer dep — these
// are passthroughs, not bundled.
export {
  useForm,
  useFormContext,
  useFormState,
  useWatch,
  useController,
  Controller,
  FormProvider,
  type UseFormReturn,
  type UseFormProps,
  type FieldValues,
  type FieldPath,
  type SubmitHandler,
  type SubmitErrorHandler,
} from 'react-hook-form'
