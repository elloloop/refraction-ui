import { cva } from '@refraction-ui/shared'

/** The bar: a raised popover surface at the bottom-start corner, above the page. */
export const snackbarVariants = cva({
  base: 'fixed bottom-4 start-4 end-4 z-50 flex items-center gap-3 rounded-md border border-border bg-popover px-4 py-3 text-sm text-popover-foreground shadow-lg sm:end-auto sm:max-w-md',
})

/** The message takes the room the buttons leave. */
export const snackbarMessageVariants = cva({
  base: 'min-w-0 flex-1',
})

/** The action, in the primary colour and set apart by weight. */
export const snackbarActionVariants = cva({
  base: 'shrink-0 rounded px-2 py-1 font-semibold text-primary hover:bg-muted focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring',
})

export const snackbarDismissVariants = cva({
  base: 'shrink-0 rounded p-1 text-muted-foreground hover:bg-muted hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring',
})
