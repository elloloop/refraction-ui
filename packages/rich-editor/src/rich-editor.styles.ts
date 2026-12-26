import { buttonVariants } from '@refraction-ui/button'
import { inputVariants } from '@refraction-ui/input'
import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a rich editor reads. A brand sets any of them; each
 * falls back to the theme's tokens. Its buttons are Button's and the field for a
 * link's address is Input's, which read what those read everywhere.
 */
export const richEditorTokens: TokenContract = {
  name: 'rich-editor',
  tokens: {
    bg: { variable: '--rfr-rich-editor-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'readonly-bg': { variable: '--rfr-rich-editor-readonly-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill of a text that can only be read' },
    fg: { variable: '--rfr-rich-editor-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-rich-editor-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Words of the empty editor' },
    link: { variable: '--rfr-rich-editor-link', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links in the text' },
    'code-bg': { variable: '--rfr-rich-editor-code-bg', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of code in the text' },
    border: { variable: '--rfr-rich-editor-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-rich-editor-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-width': { variable: '--rfr-rich-editor-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width, and that of the lines inside' },
    ring: { variable: '--rfr-rich-editor-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-rich-editor-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-rich-editor-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-rich-editor-padding-x', fallback: '0.75rem', description: 'Room left and right of the text' },
    'padding-y': { variable: '--rfr-rich-editor-padding-y', fallback: '0.625rem', description: 'Room above and below the text' },
    'font-size': { variable: '--rfr-rich-editor-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size. Headings, code and gaps follow it' },
    height: { variable: '--rfr-rich-editor-height', fallback: '8rem', description: 'Least height of the text' },
    'divider-bg': { variable: '--rfr-rich-editor-divider-bg', fallback: 'hsl(var(--border))', description: 'Lines between the toolbar, the text and the count, and between groups of buttons' },
    'toolbar-bg': { variable: '--rfr-rich-editor-toolbar-bg', fallback: 'transparent', description: 'Fill of the toolbar' },
    'action-fg': { variable: '--rfr-rich-editor-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon buttons of the toolbar' },
    'action-fg-hover': { variable: '--rfr-rich-editor-action-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Those buttons under the pointer' },
    'action-bg-hover': { variable: '--rfr-rich-editor-action-bg-hover', fallback: 'hsl(var(--accent))', description: 'Their fill under the pointer' },
    'action-fg-active': { variable: '--rfr-rich-editor-action-fg-active', fallback: 'hsl(var(--accent-foreground))', description: 'The button of a format the text at the caret has' },
    'action-bg-active': { variable: '--rfr-rich-editor-action-bg-active', fallback: 'hsl(var(--accent))', description: 'Its fill' },
    'action-radius': { variable: '--rfr-rich-editor-action-radius', fallback: 'calc(var(--radius)-4px)', description: 'Their corners' },
    'count-fg': { variable: '--rfr-rich-editor-count-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The count of characters and words' },
  },
}

/** The frame. Its ring shows for the text; the buttons have one of their own. */
export const richEditorVariants = cva({
  base: 'overflow-hidden rounded-[var(--rfr-rich-editor-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-rich-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-rich-editor-border,hsl(var(--input)))] text-[color:var(--rfr-rich-editor-fg,hsl(var(--foreground)))] has-[[role=textbox]:focus-visible]:[outline:2px_solid_var(--rfr-rich-editor-ring,hsl(var(--ring)))] has-[[role=textbox]:focus-visible]:[outline-offset:-1px] transition-[color,background-color,border-color] motion-reduce:transition-none',
  variants: {
    state: {
      editable: 'bg-[var(--rfr-rich-editor-bg,hsl(var(--background)))] [box-shadow:var(--rfr-rich-editor-shadow,var(--shadow-sm))] hover:border-[color:var(--rfr-rich-editor-border-hover,hsl(var(--foreground)/0.25))]',
      readOnly: 'bg-[var(--rfr-rich-editor-readonly-bg,hsl(var(--surface-subtle,var(--muted))))]',
    },
  },
  defaultVariants: {
    state: 'editable',
  },
})

export const richEditorToolbarClass =
  'flex flex-wrap items-center gap-0.5 border-solid border-b-[length:var(--rfr-rich-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-rich-editor-divider-bg,hsl(var(--border)))] bg-[var(--rfr-rich-editor-toolbar-bg,transparent)] p-1'

/**
 * A button of the toolbar: Button's quiet variant with an icon alone. `aria-pressed` marks a format that
 * the text at the caret has. The frame clips, so the ring lies inside.
 */
export const richEditorActionClass =
  `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} shrink-0 cursor-pointer focus-visible:[outline-offset:-2px]! [--rfr-button-radius:var(--rfr-rich-editor-action-radius,calc(var(--radius)-4px))] [--rfr-button-ghost-fg:var(--rfr-rich-editor-action-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-rich-editor-action-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg-hover:var(--rfr-rich-editor-action-fg-hover,hsl(var(--accent-foreground)))] [--rfr-button-ring:var(--rfr-rich-editor-ring,hsl(var(--ring)))] aria-pressed:bg-[var(--rfr-rich-editor-action-bg-active,hsl(var(--accent)))] aria-pressed:text-[color:var(--rfr-rich-editor-action-fg-active,hsl(var(--accent-foreground)))]`

/** The icon in it, 16px, in the button's colour. */
export const richEditorIconClass = 'size-4 fill-none stroke-current stroke-2 [stroke-linecap:round] [stroke-linejoin:round]'

/** What the icons are drawn from, on a field of 24 by 24. */
export const richEditorIconPaths: Record<string, string> = {
  bold: 'M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8',
  italic: 'M19 4h-9M14 20H5M15 4 9 20',
  strikethrough: 'M16 4H9a3 3 0 0 0-2.83 4M14 12a4 4 0 0 1 0 8H6M4 12h16',
  code: 'm16 18 6-6-6-6M8 6l-6 6 6 6',
  link: 'M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71',
  heading: 'M6 12h12M6 20V4M18 20V4',
  blockquote:
    'M16 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2zM5 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2z',
  'list-item': 'M3.5 6h.01M3.5 12h.01M3.5 18h.01M8 6h13M8 12h13M8 18h13',
  'ordered-list': 'M10 6h11M10 12h11M10 18h11M4 6h1v4M4 10h2M6 18H4c0-1 2-2 2-3s-1-1.5-2-1',
  undo: 'M9 14 4 9l5-5M4 9h10.5a5.5 5.5 0 0 1 0 11H11',
  redo: 'm15 14 5-5-5-5M20 9H9.5a5.5 5.5 0 0 0 0 11H13',
}

/** The line between two groups of buttons. */
export const richEditorSeparatorClass =
  'mx-1 h-4 w-[var(--rfr-rich-editor-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-rich-editor-divider-bg,hsl(var(--border)))]'

/** The row for a link's address, below the toolbar while there is a link to make or to change. */
export const richEditorLinkRowClass =
  'flex flex-wrap items-center gap-2 border-solid border-b-[length:var(--rfr-rich-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-rich-editor-divider-bg,hsl(var(--border)))] p-2'

/** The address in it: Input in its small size. `aria-invalid` marks one that leads nowhere safe. */
export const richEditorLinkInputClass = `${inputVariants({ size: 'sm' })} flex-[1_1_10rem]`

/** Button in its small size: `apply` makes the link, `remove` takes it away and leaves its words. */
export const richEditorLinkButtonVariants = cva({
  base: 'shrink-0 cursor-pointer',
  variants: {
    action: {
      apply: buttonVariants({ variant: 'secondary', size: 'sm' }),
      remove: buttonVariants({ variant: 'ghost', size: 'sm' }),
    },
  },
  defaultVariants: {
    action: 'apply',
  },
})

// The typography plugin brings greys of its own, which a dark theme cannot be read in.
const colours =
  '[--tw-prose-body:var(--rfr-rich-editor-fg,hsl(var(--foreground)))] [--tw-prose-headings:var(--rfr-rich-editor-fg,hsl(var(--foreground)))] [--tw-prose-bold:currentColor] [--tw-prose-links:var(--rfr-rich-editor-link,hsl(var(--primary-text,var(--primary))))] [--tw-prose-bullets:hsl(var(--muted-foreground))] [--tw-prose-counters:hsl(var(--muted-foreground))] [--tw-prose-quotes:hsl(var(--muted-foreground))] [--tw-prose-quote-borders:var(--rfr-rich-editor-divider-bg,hsl(var(--border)))] [--tw-prose-hr:var(--rfr-rich-editor-divider-bg,hsl(var(--border)))] [--tw-prose-code:currentColor] [--tw-prose-pre-code:currentColor] [--tw-prose-pre-bg:var(--rfr-rich-editor-code-bg,hsl(var(--foreground)/0.07))]'

// The plugin writes quotation marks and backticks that are not in the text.
const blocks =
  'prose-headings:[font-family:var(--font-heading,inherit)] prose-headings:[font-weight:var(--heading-weight,600)] prose-blockquote:font-normal prose-blockquote:not-italic [&_:where(blockquote,blockquote_p)]:before:content-none [&_:where(blockquote,blockquote_p)]:after:content-none prose-pre:rounded-[calc(var(--radius)-2px)] prose-code:[font-family:var(--font-mono,ui-monospace,monospace)] prose-code:font-normal prose-code:before:content-none prose-code:after:content-none [&_:where(:not(pre)>code)]:rounded-[min(var(--radius),0.375em)] [&_:where(:not(pre)>code)]:bg-[var(--rfr-rich-editor-code-bg,hsl(var(--foreground)/0.07))] [&_:where(:not(pre)>code)]:px-[0.375em] [&_:where(:not(pre)>code)]:py-[0.125em] [&_:where(:not(pre)>code)]:[box-decoration-break:clone]'

/** The words of the empty text, from `data-placeholder`, while it has `data-empty`. */
const placeholder =
  'data-[empty]:before:pointer-events-none data-[empty]:before:float-left data-[empty]:before:h-0 data-[empty]:before:text-[color:var(--rfr-rich-editor-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] data-[empty]:before:content-[attr(data-placeholder)]'

/** The text itself. */
export const richEditorContentClass = `prose prose-sm max-w-none min-h-[var(--rfr-rich-editor-height,8rem)] px-[var(--rfr-rich-editor-padding-x,0.75rem)] py-[var(--rfr-rich-editor-padding-y,0.625rem)] text-[length:var(--rfr-rich-editor-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-rich-editor-font-size,var(--font-size-sm,0.875rem))] leading-relaxed whitespace-pre-wrap [overflow-wrap:anywhere] outline-none ${colours} ${blocks} ${placeholder} ${touchTextClass}`

export const richEditorCountClass =
  'flex justify-end gap-3 border-solid border-t-[length:var(--rfr-rich-editor-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-rich-editor-divider-bg,hsl(var(--border)))] px-[var(--rfr-rich-editor-padding-x,0.75rem)] py-1.5 text-[length:var(--font-size-xs,0.75rem)] tabular-nums text-[color:var(--rfr-rich-editor-count-fg,hsl(var(--muted-foreground)))]'
