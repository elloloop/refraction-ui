import { buttonVariants } from '@refraction-ui/button'
import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an inline editor reads. A brand sets any of them; each
 * falls back to the theme's tokens. Its buttons are Button's and read what
 * every button reads (`--rfr-button-*`).
 */
export const inlineEditorTokens: TokenContract = {
  name: 'inline-editor',
  tokens: {
    bg: { variable: '--rfr-inline-editor-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-hover': { variable: '--rfr-inline-editor-bg-hover', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill under the pointer, while the text is only shown' },
    fg: { variable: '--rfr-inline-editor-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-inline-editor-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'What stands in for a text that is empty' },
    border: { variable: '--rfr-inline-editor-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-inline-editor-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-width': { variable: '--rfr-inline-editor-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width, and that of the lines inside' },
    ring: { variable: '--rfr-inline-editor-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-inline-editor-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-inline-editor-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow while editing' },
    'padding-x': { variable: '--rfr-inline-editor-padding-x', fallback: '0.75rem', description: 'Room left and right of the text' },
    'padding-y': { variable: '--rfr-inline-editor-padding-y', fallback: '0.625rem', description: 'Room above and below the text' },
    'font-size': { variable: '--rfr-inline-editor-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    height: { variable: '--rfr-inline-editor-height', fallback: '7rem', description: 'Least height of the text while editing' },
    'divider-bg': { variable: '--rfr-inline-editor-divider-bg', fallback: 'hsl(var(--border))', description: 'Lines between the toolbar, the text, its preview and the buttons' },
    'preview-bg': { variable: '--rfr-inline-editor-preview-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill of the preview beside the text' },
    'action-fg': { variable: '--rfr-inline-editor-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon buttons of the toolbar' },
    'action-fg-hover': { variable: '--rfr-inline-editor-action-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Those buttons under the pointer' },
    'action-bg-hover': { variable: '--rfr-inline-editor-action-bg-hover', fallback: 'hsl(var(--accent))', description: 'Their fill under the pointer' },
    'action-radius': { variable: '--rfr-inline-editor-action-radius', fallback: 'calc(var(--radius)-4px)', description: 'Their corners' },
  },
}

/** The frame. `viewing` is one big button; while `editing` the ring shows for the text, as the buttons have their own. */
export const editorVariants = cva({
  base: 'w-full overflow-hidden rounded-[var(--rfr-inline-editor-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-inline-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-inline-editor-border,hsl(var(--input)))] bg-[var(--rfr-inline-editor-bg,hsl(var(--background)))] text-[color:var(--rfr-inline-editor-fg,hsl(var(--foreground)))] hover:border-[color:var(--rfr-inline-editor-border-hover,hsl(var(--foreground)/0.25))] transition-[color,background-color,border-color] motion-reduce:transition-none',
  variants: {
    state: {
      viewing: 'cursor-pointer hover:bg-[var(--rfr-inline-editor-bg-hover,hsl(var(--muted)/0.5))] focus-visible:[outline:2px_solid_var(--rfr-inline-editor-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px]',
      editing: '[box-shadow:var(--rfr-inline-editor-shadow,var(--shadow-sm))] has-[textarea:focus-visible]:[outline:2px_solid_var(--rfr-inline-editor-ring,hsl(var(--ring)))] has-[textarea:focus-visible]:[outline-offset:-1px]',
    },
  },
  defaultVariants: {
    state: 'viewing',
  },
})

export const toolbarVariants = cva({
  base: 'flex flex-wrap items-center border-solid border-b-[length:var(--rfr-inline-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-inline-editor-divider-bg,hsl(var(--border)))]',
  variants: {
    size: {
      sm: 'gap-0.5 p-0.5',
      md: 'gap-0.5 p-1',
      lg: 'gap-1 p-2',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** A button of the toolbar: Button's quiet variant with an icon alone. The frame clips, so its ring lies inside. */
export const toolbarButtonClass =
  `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} shrink-0 cursor-pointer focus-visible:[outline-offset:-2px]! [--rfr-button-radius:var(--rfr-inline-editor-action-radius,calc(var(--radius)-4px))] [--rfr-button-ghost-fg:var(--rfr-inline-editor-action-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-inline-editor-action-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg-hover:var(--rfr-inline-editor-action-fg-hover,hsl(var(--accent-foreground)))] [--rfr-button-ring:var(--rfr-inline-editor-ring,hsl(var(--ring)))]`

/** The icon in it, 16px, in the button's colour. */
export const toolbarIconClass = 'size-4 fill-none stroke-current stroke-2 [stroke-linecap:round] [stroke-linejoin:round]'

/** What the icons are drawn from, on a field of 24 by 24. */
export const toolbarIconPaths: Record<string, string> = {
  bold: 'M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8',
  heading: 'M6 12h12M6 20V4M18 20V4',
  list: 'M3.5 6h.01M3.5 12h.01M3.5 18h.01M8 6h13M8 12h13M8 18h13',
  link: 'M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71',
}

/**
 * The text and its preview: side by side, and one above the other where there
 * is no room for both. The line between them is the ground showing through.
 */
export const editorPanesClass =
  'flex flex-wrap gap-[var(--rfr-inline-editor-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-inline-editor-divider-bg,hsl(var(--border)))]'

/** The field, without a frame of its own. */
export const editorTextareaClass =
  `block min-h-[var(--rfr-inline-editor-height,7rem)] min-w-0 flex-[1_1_14rem] resize-y bg-[var(--rfr-inline-editor-bg,hsl(var(--background)))] px-[var(--rfr-inline-editor-padding-x,0.75rem)] py-[var(--rfr-inline-editor-padding-y,0.625rem)] text-[length:var(--rfr-inline-editor-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-inline-editor-font-size,var(--font-size-sm,0.875rem))] leading-relaxed text-inherit outline-none ${touchTextClass}`

/** The preview, as the second pane. */
export const editorPreviewPaneClass =
  'min-w-0 flex-[1_1_14rem] bg-[var(--rfr-inline-editor-preview-bg,hsl(var(--surface-subtle,var(--muted))))]'

// The typography plugin brings greys of its own, which a dark theme cannot be read in.
const colours =
  '[--tw-prose-body:var(--rfr-inline-editor-fg,hsl(var(--foreground)))] [--tw-prose-headings:var(--rfr-inline-editor-fg,hsl(var(--foreground)))] [--tw-prose-bold:currentColor] [--tw-prose-code:currentColor] [--tw-prose-links:hsl(var(--primary-text,var(--primary)))] [--tw-prose-bullets:hsl(var(--muted-foreground))] [--tw-prose-counters:hsl(var(--muted-foreground))] [--tw-prose-quotes:hsl(var(--muted-foreground))] [--tw-prose-quote-borders:hsl(var(--border))] [--tw-prose-hr:hsl(var(--border))]'

/** The text as it is shown. Its line breaks stay, and an empty one is still a line high. */
export const previewVariants = cva({
  base: `prose max-w-none min-h-[calc(1lh+var(--rfr-inline-editor-padding-y,0.625rem)*2)] whitespace-pre-wrap [overflow-wrap:anywhere] leading-relaxed ${colours}`,
  variants: {
    size: {
      sm: 'prose-sm px-2 py-1.5 text-[length:var(--font-size-xs,0.75rem)]',
      md: 'prose-sm px-[var(--rfr-inline-editor-padding-x,0.75rem)] py-[var(--rfr-inline-editor-padding-y,0.625rem)] text-[length:var(--rfr-inline-editor-font-size,var(--font-size-sm,0.875rem))]',
      lg: 'prose-base px-4 py-3.5 text-[length:var(--font-size-base,1rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Shows the `data-placeholder` of the text while it is empty. */
export const previewPlaceholderClass =
  'empty:before:text-[color:var(--rfr-inline-editor-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] empty:before:content-[attr(data-placeholder)]'

/** The row of Cancel and Save. */
export const editorFooterClass =
  'flex flex-wrap justify-end gap-2 border-solid border-t-[length:var(--rfr-inline-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-inline-editor-divider-bg,hsl(var(--border)))] p-2'

/** Button in its small size, for Cancel and Save. */
export const editorButtonVariants = cva({
  base: 'cursor-pointer',
  variants: {
    variant: {
      primary: buttonVariants({ size: 'sm' }),
      ghost: buttonVariants({ variant: 'ghost', size: 'sm' }),
    },
  },
  defaultVariants: {
    variant: 'ghost',
  },
})
