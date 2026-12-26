import { buttonVariants } from '@refraction-ui/button'
import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a code editor reads. A brand sets any of them; each falls back to the theme's tokens. */
export const codeEditorTokens: TokenContract = {
  name: 'code-editor',
  tokens: {
    bg: { variable: '--rfr-code-editor-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-code-editor-bg-readonly', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-code-editor-fg', fallback: 'hsl(var(--foreground))', description: 'Code' },
    placeholder: { variable: '--rfr-code-editor-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-readonly': { variable: '--rfr-code-editor-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    border: { variable: '--rfr-code-editor-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-code-editor-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-width': { variable: '--rfr-code-editor-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline and of the line under the header' },
    ring: { variable: '--rfr-code-editor-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-code-editor-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-code-editor-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    height: { variable: '--rfr-code-editor-height', fallback: '12.5rem', description: 'Least height of the code' },
    'padding-x': { variable: '--rfr-code-editor-padding-x', fallback: '0.75rem', description: 'Room left and right of the code and the header' },
    'padding-y': { variable: '--rfr-code-editor-padding-y', fallback: '0.75rem', description: 'Room above and below the code' },
    'font-family': { variable: '--rfr-code-editor-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of the code' },
    'font-size-sm': { variable: '--rfr-code-editor-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the code, sm' },
    'font-size': { variable: '--rfr-code-editor-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the code, default' },
    'font-size-lg': { variable: '--rfr-code-editor-font-size-lg', fallback: 'var(--font-size-base,1rem)', description: 'Size of the code, lg' },
    'line-height': { variable: '--rfr-code-editor-line-height', fallback: '1.6', description: 'Height of a line of code' },
    'header-bg': { variable: '--rfr-code-editor-header-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill of the header' },
    'header-fg': { variable: '--rfr-code-editor-header-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name of the language' },
    'header-border': { variable: '--rfr-code-editor-header-border', fallback: 'hsl(var(--border))', description: 'Line under the header' },
    'header-height': { variable: '--rfr-code-editor-header-height', fallback: '2.25rem', description: 'Height of the header' },
    'header-font-size': { variable: '--rfr-code-editor-header-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the header and its actions' },
    'action-fg': { variable: '--rfr-code-editor-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of an action' },
    'action-fg-hover': { variable: '--rfr-code-editor-action-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text of an action under the pointer' },
    'action-bg-hover': { variable: '--rfr-code-editor-action-bg-hover', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of an action under the pointer' },
    'action-radius': { variable: '--rfr-code-editor-action-radius', fallback: 'calc(var(--button-radius,var(--radius))-2px)', description: 'Corners of an action' },
  },
}

export const codeEditorVariants = cva({
  // The ring is the frame's while the code has the focus. It lies over the
  // outline, so nothing moves and no gap shows.
  base: 'group/code-editor flex flex-col overflow-hidden rounded-[var(--rfr-code-editor-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-code-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-code-editor-border,hsl(var(--input)))] bg-[var(--rfr-code-editor-bg,hsl(var(--background)))] font-mono text-[color:var(--rfr-code-editor-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-code-editor-shadow,var(--shadow-sm))] transition-[border-color] motion-reduce:transition-none hover:[&:not([data-readonly])]:border-[color:var(--rfr-code-editor-border-hover,hsl(var(--foreground)/0.25))] has-[textarea:focus-visible]:[outline:2px_solid_var(--rfr-code-editor-ring,hsl(var(--ring)))] has-[textarea:focus-visible]:[outline-offset:-1px] data-[readonly]:bg-[var(--rfr-code-editor-bg-readonly,hsl(var(--surface-subtle,var(--muted))))] data-[readonly]:[box-shadow:none]',
  variants: {
    theme: {
      /** The palette of the page. */
      light: '',
      /** The dark palette of the theme, whatever the page around it uses. */
      dark: 'dark [color-scheme:dark]',
    },
    size: {
      sm: 'text-[length:var(--rfr-code-editor-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: 'text-[length:var(--rfr-code-editor-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'text-[length:var(--rfr-code-editor-font-size-lg,var(--font-size-base,1rem))]',
    },
  },
  defaultVariants: {
    theme: 'light',
    size: 'default',
  },
})

/** The language on the left, the actions on the right. */
export const codeEditorHeaderStyles =
  'flex min-h-[var(--rfr-code-editor-header-height,2.25rem)] shrink-0 items-center justify-between gap-3 border-0 border-solid border-b-[length:var(--rfr-code-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-code-editor-header-border,hsl(var(--border)))] bg-[var(--rfr-code-editor-header-bg,hsl(var(--surface-subtle,var(--muted))))] px-[var(--rfr-code-editor-padding-x,0.75rem)] font-sans text-[length:var(--rfr-code-editor-header-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-code-editor-header-fg,hsl(var(--muted-foreground)))]'

/** Around the actions. Their fill reaches past the edge of the code, their text does not. */
export const codeEditorActionsStyles = '-me-2 flex shrink-0 items-center gap-0.5'

/** An action: Button's quiet variant in its smallest size. The frame clips, so its ring lies inside. */
export const codeEditorActionStyles =
  `${buttonVariants({ variant: 'ghost', size: 'xs' })} cursor-pointer font-sans focus-visible:[outline-offset:-2px]! [--rfr-button-radius:var(--rfr-code-editor-action-radius,calc(var(--button-radius,var(--radius))-2px))] [--rfr-button-font-size-xs:var(--rfr-code-editor-header-font-size,var(--font-size-xs,0.75rem))] [--rfr-button-ghost-fg:var(--rfr-code-editor-action-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-code-editor-action-bg-hover,hsl(var(--foreground)/0.07))] [--rfr-button-ghost-fg-hover:var(--rfr-code-editor-action-fg-hover,hsl(var(--foreground)))] [--rfr-button-ring:var(--rfr-code-editor-ring,hsl(var(--ring)))]`

/** The code, which runs from left to right on every page. */
export const codeEditorInputStyles =
  `block text-left [direction:ltr] min-h-[var(--rfr-code-editor-height,12.5rem)] w-full flex-1 resize-none border-0 bg-transparent px-[var(--rfr-code-editor-padding-x,0.75rem)] py-[var(--rfr-code-editor-padding-y,0.75rem)] [font-family:var(--rfr-code-editor-font-family,var(--font-mono,ui-monospace,monospace))] [font-size:inherit] leading-[var(--rfr-code-editor-line-height,1.6)] text-inherit [outline:none] [tab-size:2] placeholder:text-[color:var(--rfr-code-editor-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] group-data-[readonly]/code-editor:placeholder:text-[color:var(--rfr-code-editor-placeholder-readonly,hsl(var(--muted-foreground)))] ${touchTextClass}`
