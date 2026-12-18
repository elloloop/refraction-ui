import { cva } from '@refraction-ui/shared'

/** The row of swatches. */
export const swatchPickerVariants = cva({
  base: 'flex flex-wrap gap-2',
})

/** One round swatch. The radio before it is hidden, so the swatch shows its focus and its choice. */
export const swatchVariants = cva({
  base: 'flex size-7 items-center justify-center rounded-full ring-offset-2 ring-offset-background peer-focus-visible:ring-2 peer-focus-visible:ring-ring peer-disabled:opacity-50',
  variants: {
    chosen: {
      true: 'ring-2 ring-foreground',
      false: '',
    },
  },
  defaultVariants: {
    chosen: 'false',
  },
})
