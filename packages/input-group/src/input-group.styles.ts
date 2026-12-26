import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an input group reads. A brand sets any of them; each falls back to the
 * theme's tokens. The group draws the frame, so an input inside keeps only its height, text and room.
 */
export const inputGroupTokens: TokenContract = {
  name: 'input-group',
  tokens: {
    bg: { variable: '--rfr-input-group-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-input-group-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill of a row with a read-only input' },
    border: { variable: '--rfr-input-group-border', fallback: 'hsl(var(--input))', description: 'Outline, and the lines between the parts' },
    'border-hover': { variable: '--rfr-input-group-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-valid': { variable: '--rfr-input-group-border-valid', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Outline and focus ring around a valid input' },
    'border-invalid': { variable: '--rfr-input-group-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring around an invalid input' },
    'border-width': { variable: '--rfr-input-group-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline and of the lines between the parts' },
    ring: { variable: '--rfr-input-group-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-input-group-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-input-group-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    height: { variable: '--rfr-input-group-height', fallback: 'var(--input-height,2.5rem)', description: 'Height of a plain input, and least height of a part in a column' },
    'padding-x': { variable: '--rfr-input-group-padding-x', fallback: '0.75rem', description: 'Room left and right in a part' },
    'font-size': { variable: '--rfr-input-group-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'text-fg': { variable: '--rfr-input-group-text-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Words beside the input' },
    'addon-bg': { variable: '--rfr-input-group-addon-bg', fallback: 'hsl(var(--muted))', description: 'Fill of an addon' },
    'addon-fg': { variable: '--rfr-input-group-addon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icons of an addon' },
    'button-bg': { variable: '--rfr-input-group-button-bg', fallback: 'transparent', description: 'Fill of a button' },
    'button-bg-hover': { variable: '--rfr-input-group-button-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a button under the pointer' },
    'button-fg': { variable: '--rfr-input-group-button-fg', fallback: 'hsl(var(--foreground))', description: 'Text and icons of a button' },
    'button-fg-hover': { variable: '--rfr-input-group-button-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text and icons of a button under the pointer' },
    'button-font-weight': { variable: '--rfr-input-group-button-font-weight', fallback: '500', description: 'Weight of a button\'s text' },
    'disabled-opacity': { variable: '--rfr-input-group-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a disabled button' },
  },
}

/*
 * How the frame works: the outline and the ring are on a pseudo-element over the parts, so they take
 * no room, no part covers them, and a group is exactly as high as the input in it. An input in the
 * group gives up its own outline, fill, shadow and ring; the group shows them. A checkbox in an addon
 * is not one of these inputs.
 * The ring goes with `!`: the one of an invalid input would win otherwise.
 * What a plain `<input>` lacks (height, room, text size) comes with no specificity, so any class wins.
 * Every part has the line height of the group, 20px at the usual text size. An even one lands on whole
 * pixels in the middle of the row, or the words beside the input sit a pixel off its text.
 * On a touch screen its text, and the words that read on into it, have the least size of `touchTextClass`.
 */
export const inputGroupVariants = cva({
  base: "relative flex items-stretch leading-[calc(var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))+0.375rem)] rounded-[var(--rfr-input-group-radius,calc(var(--radius)-2px))] bg-[var(--rfr-input-group-bg,hsl(var(--background)))] [box-shadow:var(--rfr-input-group-shadow,var(--shadow-sm))] after:pointer-events-none after:absolute after:inset-0 after:rounded-[inherit] after:border-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))] after:border-solid after:border-[color:var(--rfr-input-group-border,hsl(var(--input)))] after:transition-[border-color] after:content-[''] motion-reduce:after:transition-none hover:[&:not(:has(input[data-readonly],[aria-invalid=true],[data-slot=input-valid-icon]))]:after:border-[color:var(--rfr-input-group-border-hover,hsl(var(--foreground)/0.25))] [&:has([data-slot=input-valid-icon])]:after:border-[color:var(--rfr-input-group-border-valid,hsl(var(--success-text,var(--success))))] [&:has([aria-invalid=true])]:after:border-[color:var(--rfr-input-group-border-invalid,hsl(var(--destructive-text,var(--destructive))))] after:[outline-offset:-1px] [&:has(:is(input,select,textarea):not([data-slot=input-group-addon]_*):focus-visible)]:after:[outline:2px_solid_var(--rfr-input-group-ring,hsl(var(--ring)))] [&:has([data-slot=input-valid-icon]):has(:is(input,select,textarea):not([data-slot=input-group-addon]_*):focus-visible)]:after:[outline:2px_solid_var(--rfr-input-group-border-valid,hsl(var(--success-text,var(--success))))] [&:has([aria-invalid=true]):has(:is(input,select,textarea):not([data-slot=input-group-addon]_*):focus-visible)]:after:[outline:2px_solid_var(--rfr-input-group-border-invalid,hsl(var(--destructive-text,var(--destructive))))] [&>*]:min-w-0 [&>div>:is(input,select,textarea)]:rounded-[inherit] [&_:is(input,select,textarea):where(:not([data-slot=input-group-addon]_*))]:border-0 [&_:is(input,select,textarea):where(:not([data-slot=input-group-addon]_*))]:bg-transparent [&_:is(input,select,textarea):where(:not([data-slot=input-group-addon]_*))]:[box-shadow:none] [&_:is(input,select,textarea):where(:not([data-slot=input-group-addon]_*)):focus-visible]:![outline:none] [:where(&>:is(input,select,textarea))]:h-[var(--rfr-input-group-height,var(--input-height,2.5rem))] [:where(&>:is(input,select,textarea))]:px-[var(--rfr-input-group-padding-x,0.75rem)] [:where(&>:is(input,select,textarea))]:text-[length:var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))] [@media(pointer:coarse)]:[:where(&>:is(input,select,textarea))]:text-[length:max(var(--input-touch-font-size,16px),var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem)))] [:where(&>:is(input,select,textarea))]:placeholder:text-muted-foreground",
  variants: {
    orientation: {
      horizontal: 'flex-row [:where(&>:is(input,select,textarea))]:flex-1 [&>div:not([data-slot]):has(input)]:flex-1 [&>:first-child]:rounded-l-[var(--rfr-input-group-radius,calc(var(--radius)-2px))] [&>:last-child]:rounded-r-[var(--rfr-input-group-radius,calc(var(--radius)-2px))] [&>:not(:first-child)]:rounded-l-none [&>:not(:last-child)]:rounded-r-none [&>button]:h-auto [&>[data-slot=input-group-text]+:is(input,select)]:pl-0 [&>:is(input,select):has(+[data-slot=input-group-text])]:pr-0 [&>[data-slot=input-group-text]+div:not(:has([data-slot=input-leading-icon]))>input]:pl-0 [&>[data-slot=input-group-text]:not(:last-child)]:pr-2 [&>[data-slot=input-group-text]:not(:first-child)]:pl-2 [&>:is(input,select,textarea,div:not([data-slot]):has(>input))+:is(input,select,textarea,div:not([data-slot]):has(>input))]:border-l-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))] [&>:is(input,select,textarea,div:not([data-slot]):has(>input))+:is(input,select,textarea,div:not([data-slot]):has(>input))]:border-solid [&>:is(input,select,textarea,div:not([data-slot]):has(>input))+:is(input,select,textarea,div:not([data-slot]):has(>input))]:border-[color:var(--rfr-input-group-border,hsl(var(--input)))] [&:has(input[data-readonly])]:bg-[var(--rfr-input-group-bg-readonly,hsl(var(--muted)))] [&:has(input[data-readonly])]:[box-shadow:none] [&_input[data-readonly]]:bg-transparent',
      vertical: 'flex-col [&>:first-child]:rounded-t-[var(--rfr-input-group-radius,calc(var(--radius)-2px))] [&>:last-child]:rounded-b-[var(--rfr-input-group-radius,calc(var(--radius)-2px))] [&>:not(:first-child)]:rounded-t-none [&>:not(:last-child)]:rounded-b-none [&>[data-slot]]:min-h-[var(--rfr-input-group-height,var(--input-height,2.5rem))] [&[data-orientation=vertical]>:not(:first-child)]:border-t-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))] [&[data-orientation=vertical]>:not(:first-child)]:border-solid [&[data-orientation=vertical]>:not(:first-child)]:border-[color:var(--rfr-input-group-border,hsl(var(--input)))]',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

export const inputGroupAddonVariants = cva({
  base: 'flex shrink-0 items-center justify-center whitespace-nowrap bg-[var(--rfr-input-group-addon-bg,hsl(var(--muted)))] px-[var(--rfr-input-group-padding-x,0.75rem)] text-[length:var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-input-group-addon-fg,hsl(var(--muted-foreground)))] [&_svg]:shrink-0',
  variants: {
    orientation: {
      // A line on each side that has a part beside it, and one line, not two, between two such parts.
      horizontal: 'border-solid border-[color:var(--rfr-input-group-border,hsl(var(--input)))] [:not([data-slot=input-group-addon]):not([data-slot=input-group-button])+&]:border-l-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))] [&:not(:last-child)]:border-r-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))]',
      vertical: '',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})

/** Words that read on into the input, such as "https://": no fill and no line of their own. */
export const inputGroupTextVariants = cva({
  base: `flex shrink-0 items-center whitespace-nowrap px-[var(--rfr-input-group-padding-x,0.75rem)] text-[length:var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-input-group-text-fg,hsl(var(--muted-foreground)))] [&_svg]:shrink-0 ${touchTextClass}`,
})

export const inputGroupButtonVariants = cva({
  base: 'relative inline-flex shrink-0 items-center justify-center gap-2 whitespace-nowrap bg-[var(--rfr-input-group-button-bg,transparent)] px-[var(--rfr-input-group-padding-x,0.75rem)] text-[length:var(--rfr-input-group-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-input-group-button-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-input-group-button-font-weight,500)] transition-colors motion-reduce:transition-none hover:bg-[var(--rfr-input-group-button-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-input-group-button-fg-hover,hsl(var(--accent-foreground)))] focus-visible:z-10 focus-visible:[outline:2px_solid_var(--rfr-input-group-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] disabled:pointer-events-none disabled:opacity-[var(--rfr-input-group-disabled-opacity,var(--disabled-opacity,0.5))] [&_svg]:pointer-events-none [&_svg]:shrink-0',
  variants: {
    orientation: {
      horizontal: 'border-solid border-[color:var(--rfr-input-group-border,hsl(var(--input)))] [:not([data-slot=input-group-addon]):not([data-slot=input-group-button])+&]:border-l-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))] [&:not(:last-child)]:border-r-[length:var(--rfr-input-group-border-width,max(1px,var(--border-width,1px)))]',
      vertical: '',
    },
  },
  defaultVariants: {
    orientation: 'horizontal',
  },
})
