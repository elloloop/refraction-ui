import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a sheet reads. A brand sets any of them; each falls back to the theme's tokens. */
export const sheetTokens: TokenContract = {
  name: 'sheet',
  tokens: {
    'overlay-bg': { variable: '--rfr-sheet-overlay-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,0_0%_0%))/var(--overlay-opacity,0.5))', description: 'Shade over the page behind the sheet' },
    bg: { variable: '--rfr-sheet-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-sheet-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    border: { variable: '--rfr-sheet-border', fallback: 'hsl(var(--border))', description: 'Line where the sheet meets the page' },
    'border-width': { variable: '--rfr-sheet-border-width', fallback: 'var(--border-width,1px)', description: 'Width of that line' },
    radius: { variable: '--rfr-sheet-radius', fallback: 'var(--radius-sheet,1.5rem)', description: 'Free corners of a sheet from the top or the bottom' },
    'radius-side': { variable: '--rfr-sheet-radius-side', fallback: '0px', description: 'Free corners of a sheet from the left or the right' },
    shadow: { variable: '--rfr-sheet-shadow', fallback: 'var(--dialog-shadow,var(--shadow-lg))', description: 'Shadow' },
    width: { variable: '--rfr-sheet-width', fallback: '24rem', description: 'Widest a sheet from the left or the right gets; part of the page always stays in view' },
    height: { variable: '--rfr-sheet-height', fallback: 'auto', description: 'Height of a sheet from the top or the bottom, which is that of its content otherwise; part of the page always stays in view' },
    'padding-x': { variable: '--rfr-sheet-padding-x', fallback: 'var(--card-padding,1.5rem)', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-sheet-padding-y', fallback: 'var(--card-padding,1.5rem)', description: 'Room above and below' },
    gap: { variable: '--rfr-sheet-gap', fallback: '1.25rem', description: 'Room between header, body and footer' },
    duration: { variable: '--rfr-sheet-duration', fallback: 'calc(var(--transition-duration,150ms)*2)', description: 'How long it takes to slide in' },
    'handle-bg': { variable: '--rfr-sheet-handle-bg', fallback: 'hsl(var(--muted-foreground)/0.3)', description: 'Bar that says the sheet can be dragged' },
    'title-gap': { variable: '--rfr-sheet-title-gap', fallback: '0.375rem', description: 'Room between the title and the description' },
    'title-fg': { variable: '--rfr-sheet-title-fg', fallback: 'inherit', description: 'Title' },
    'title-font-size': { variable: '--rfr-sheet-title-font-size', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-sheet-title-font-weight', fallback: '600', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-sheet-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description' },
    'description-font-size': { variable: '--rfr-sheet-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'footer-gap': { variable: '--rfr-sheet-footer-gap', fallback: '0.5rem', description: 'Room between the buttons' },
  },
}

export const sheetOverlayStyles =
  'fixed inset-0 z-50 bg-[var(--rfr-sheet-overlay-bg,hsl(var(--overlay,var(--neutral-foreground,0_0%_0%))/var(--overlay-opacity,0.5)))] transition-opacity duration-[var(--rfr-sheet-duration,calc(var(--transition-duration,150ms)*2))] ease-out starting:opacity-0 motion-reduce:transition-none'

/**
 * The size, padding and scrolling have no specificity (`:where()`), so a class
 * passed to the sheet always wins over them. The padding keeps clear of a
 * phone's notch and home bar, on the edges that the sheet touches.
 */
export const sheetContentVariants = cva({
  base: 'fixed z-50 [:where(&)]:gap-[var(--rfr-sheet-gap,1.25rem)] [:where(&)]:overflow-y-auto [&:has(>[data-slot=sheet-body])]:flex [&:has(>[data-slot=sheet-body])]:flex-col [:where(&)]:px-[var(--rfr-sheet-padding-x,var(--card-padding,1.5rem))] overscroll-contain border-solid border-[color:var(--rfr-sheet-border,hsl(var(--border)))] bg-[var(--rfr-sheet-bg,hsl(var(--popover)))] text-[color:var(--rfr-sheet-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-sheet-shadow,var(--dialog-shadow,var(--shadow-lg)))] outline-none transition-[translate] duration-[var(--rfr-sheet-duration,calc(var(--transition-duration,150ms)*2))] ease-out motion-reduce:transition-none',
  variants: {
    side: {
      top: 'inset-x-0 top-0 [:where(&)]:pt-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px))] [:where(&)]:pb-[var(--rfr-sheet-padding-y,var(--card-padding,1.5rem))] [:where(&)]:h-[var(--rfr-sheet-height,auto)] [:where(&)]:max-h-[calc(100dvh-4rem)] rounded-b-[var(--rfr-sheet-radius,var(--radius-sheet,1.5rem))] border-b-[length:var(--rfr-sheet-border-width,var(--border-width,1px))] starting:-translate-y-full',
      right:
        'inset-y-0 right-0 [:where(&)]:pt-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px))] [:where(&)]:pb-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-bottom,0px))] [:where(&)]:h-full [:where(&)]:w-[85%] [:where(&)]:max-w-[var(--rfr-sheet-width,24rem)] rounded-l-[var(--rfr-sheet-radius-side,0px)] border-l-[length:var(--rfr-sheet-border-width,var(--border-width,1px))] starting:translate-x-full',
      bottom:
        'inset-x-0 bottom-0 [:where(&)]:pt-[var(--rfr-sheet-padding-y,var(--card-padding,1.5rem))] [:where(&)]:pb-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-bottom,0px))] [:where(&)]:h-[var(--rfr-sheet-height,auto)] [:where(&)]:max-h-[calc(100dvh-4rem)] rounded-t-[var(--rfr-sheet-radius,var(--radius-sheet,1.5rem))] border-t-[length:var(--rfr-sheet-border-width,var(--border-width,1px))] starting:translate-y-full',
      left: 'inset-y-0 left-0 [:where(&)]:pt-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px))] [:where(&)]:pb-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-bottom,0px))] [:where(&)]:h-full [:where(&)]:w-[85%] [:where(&)]:max-w-[var(--rfr-sheet-width,24rem)] rounded-r-[var(--rfr-sheet-radius-side,0px)] border-r-[length:var(--rfr-sheet-border-width,var(--border-width,1px))] starting:-translate-x-full',
    },
  },
  defaultVariants: {
    side: 'right',
  },
})

/**
 * The strip along the free edge of a sheet that it is dragged by. It covers the
 * sheet's own padding, and stays in view while the sheet scrolls.
 * What sticks in it is kept inside that padding, hence the offsets.
 */
export const sheetHandleVariants = cva({
  base: 'sticky z-10 flex cursor-grab touch-none select-none justify-center bg-[var(--rfr-sheet-bg,hsl(var(--popover)))] [:where(&)]:mx-[calc(-1*var(--rfr-sheet-padding-x,var(--card-padding,1.5rem)))] active:cursor-grabbing',
  variants: {
    side: {
      top: '[:has(>[data-slot=sheet-body])>&]:-mt-[var(--rfr-sheet-gap,1.25rem)] bottom-[calc(-1*var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)))] pb-3 pt-4 [:where(&)]:-mb-[var(--rfr-sheet-padding-y,var(--card-padding,1.5rem))]',
      right: '[:has(>[data-slot=sheet-body])>&]:-mb-[var(--rfr-sheet-gap,1.25rem)] top-[calc(-1*max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px)))] pb-4 pt-[calc(0.75rem+env(safe-area-inset-top,0px))] [:where(&)]:-mt-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px))]',
      bottom: '[:has(>[data-slot=sheet-body])>&]:-mb-[var(--rfr-sheet-gap,1.25rem)] top-[calc(-1*var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)))] pb-4 pt-3 [:where(&)]:-mt-[var(--rfr-sheet-padding-y,var(--card-padding,1.5rem))]',
      left: '[:has(>[data-slot=sheet-body])>&]:-mb-[var(--rfr-sheet-gap,1.25rem)] top-[calc(-1*max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px)))] pb-4 pt-[calc(0.75rem+env(safe-area-inset-top,0px))] [:where(&)]:-mt-[max(var(--rfr-sheet-padding-y,var(--card-padding,1.5rem)),env(safe-area-inset-top,0px))]',
    },
  },
  defaultVariants: {
    side: 'right',
  },
})

/** The bar in the middle of that strip. */
export const sheetHandleBarStyles = 'h-1 w-8 rounded-full bg-[var(--rfr-sheet-handle-bg,hsl(var(--muted-foreground)/0.3))]'

/**
 * Header and footer keep their distance from the body themselves, so a body
 * with margins of its own does not get both. In a flex or grid sheet the gap
 * does it.
 */
export const sheetHeaderStyles =
  'flex min-w-0 flex-col gap-[var(--rfr-sheet-title-gap,0.375rem)] text-center sm:text-start [:where(:not(.flex,.grid,:has(>[data-slot=sheet-body]))>&:not(:last-child))]:mb-[var(--rfr-sheet-gap,1.25rem)]'

/**
 * What a sheet holds between its header and its footer. Where there is more of
 * it than room, it scrolls and they stay in view. The margin and padding leave
 * room for the focus ring of a field at its edge.
 */
export const sheetBodyStyles = '-m-1 min-h-0 min-w-0 overflow-y-auto overscroll-contain p-1'

/** Buttons side by side, or one above the other with the main one first where there is no room. */
export const sheetFooterStyles =
  'flex flex-col-reverse gap-[var(--rfr-sheet-footer-gap,0.5rem)] sm:flex-row sm:flex-wrap sm:justify-end [:where(:not(.flex,.grid,:has(>[data-slot=sheet-body]))>&:not(:first-child))]:mt-[var(--rfr-sheet-gap,1.25rem)]'

export const sheetTitleStyles =
  'text-[length:var(--rfr-sheet-title-font-size,var(--font-size-lg,1.125rem))] [font-weight:var(--rfr-sheet-title-font-weight,600)] leading-tight tracking-tight text-balance break-words text-[color:var(--rfr-sheet-title-fg,inherit)]'

export const sheetDescriptionStyles =
  'text-[length:var(--rfr-sheet-description-font-size,var(--font-size-sm,0.875rem))] leading-normal text-pretty break-words text-[color:var(--rfr-sheet-description-fg,hsl(var(--muted-foreground)))]'
