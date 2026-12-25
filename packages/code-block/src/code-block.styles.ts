import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a code block reads. A brand sets any of them; each
 * falls back to the theme's tokens. The syntax colours paint what a
 * highlighter puts into the block: Prism's and highlight.js's class names, and
 * the variables of Shiki's `css-variables` theme.
 */
export const codeBlockTokens: TokenContract = {
  name: 'code-block',
  tokens: {
    bg: { variable: '--rfr-code-block-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill' },
    fg: { variable: '--rfr-code-block-fg', fallback: 'hsl(var(--foreground))', description: 'Code' },
    border: { variable: '--rfr-code-block-border', fallback: 'hsl(var(--border))', description: 'Outline, and the line under the header' },
    'border-width': { variable: '--rfr-code-block-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of both' },
    radius: { variable: '--rfr-code-block-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-code-block-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-code-block-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the code, which the arrow keys scroll' },
    'padding-x': { variable: '--rfr-code-block-padding-x', fallback: '1rem', description: 'Room left and right of the code and the header' },
    'padding-y': { variable: '--rfr-code-block-padding-y', fallback: '0.875rem', description: 'Room above and below the code' },
    'font-family': { variable: '--rfr-code-block-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of the code' },
    'font-size': { variable: '--rfr-code-block-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the code' },
    'line-height': { variable: '--rfr-code-block-line-height', fallback: '1.625', description: 'Height of a line of code' },
    'header-bg': { variable: '--rfr-code-block-header-bg', fallback: 'transparent', description: 'Fill of the header' },
    'header-fg': { variable: '--rfr-code-block-header-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the header' },
    'header-height': { variable: '--rfr-code-block-header-height', fallback: '2.5rem', description: 'Least height of the header' },
    'header-font-size': { variable: '--rfr-code-block-header-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the header' },
    'syntax-comment': { variable: '--rfr-code-block-syntax-comment', fallback: 'hsl(var(--muted-foreground))', description: 'Comments' },
    'syntax-keyword': { variable: '--rfr-code-block-syntax-keyword', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Keywords and tags' },
    'syntax-string': { variable: '--rfr-code-block-syntax-string', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Strings' },
    'syntax-number': { variable: '--rfr-code-block-syntax-number', fallback: 'hsl(var(--pending-text,var(--warning)))', description: 'Numbers and constants' },
    'syntax-type': { variable: '--rfr-code-block-syntax-type', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Types and attributes' },
    'syntax-function': { variable: '--rfr-code-block-syntax-function', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Functions' },
    'syntax-punctuation': { variable: '--rfr-code-block-syntax-punctuation', fallback: 'hsl(var(--muted-foreground))', description: 'Brackets and operators' },
  },
}

export const codeBlockVariants = cva({
  base: 'relative overflow-hidden rounded-[var(--rfr-code-block-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-code-block-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-code-block-border,hsl(var(--border)))] bg-[var(--rfr-code-block-bg,hsl(var(--surface-subtle,var(--muted))))] text-[color:var(--rfr-code-block-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-code-block-shadow,none)]',
})

export const codeBlockHeaderVariants = cva({
  base: 'flex items-center justify-between gap-3 min-h-[var(--rfr-code-block-header-height,2.5rem)] border-0 border-solid border-b-[length:var(--rfr-code-block-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-code-block-border,hsl(var(--border)))] bg-[var(--rfr-code-block-header-bg,transparent)] px-[var(--rfr-code-block-padding-x,1rem)] text-[length:var(--rfr-code-block-header-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-code-block-header-fg,hsl(var(--muted-foreground)))]',
})

/** What Prism and highlight.js mark up. */
const markedCode =
  '[&_:is(.token.punctuation,.token.operator,.hljs-punctuation,.hljs-operator)]:text-[color:var(--rfr-code-block-syntax-punctuation,hsl(var(--muted-foreground)))] [&_:is(.token.comment,.token.prolog,.token.doctype,.hljs-comment,.hljs-quote,.hljs-meta)]:text-[color:var(--rfr-code-block-syntax-comment,hsl(var(--muted-foreground)))] [&_:is(.token.keyword,.token.atrule,.token.tag,.token.selector,.hljs-keyword,.hljs-name,.hljs-selector-tag)]:text-[color:var(--rfr-code-block-syntax-keyword,hsl(var(--primary-text,var(--primary))))] [&_:is(.token.string,.token.char,.token.regex,.token.attr-value,.hljs-string,.hljs-regexp)]:text-[color:var(--rfr-code-block-syntax-string,hsl(var(--success-text,var(--success))))] [&_:is(.token.number,.token.boolean,.token.constant,.token.symbol,.hljs-number,.hljs-literal,.hljs-symbol)]:text-[color:var(--rfr-code-block-syntax-number,hsl(var(--pending-text,var(--warning))))] [&_:is(.token.class-name,.token.builtin,.token.attr-name,.token.property,.hljs-type,.hljs-attr,.hljs-attribute,[class*=hljs-built])]:text-[color:var(--rfr-code-block-syntax-type,hsl(var(--info-text,var(--info))))] [&_:is(.token.function,.hljs-title)]:text-[color:var(--rfr-code-block-syntax-function,hsl(var(--info-text,var(--info))))]'

/** Shiki writes these variables with its `css-variables` theme. */
const shikiCode =
  '[--shiki-background:transparent] [--shiki-foreground:var(--rfr-code-block-fg,hsl(var(--foreground)))] [--shiki-token-comment:var(--rfr-code-block-syntax-comment,hsl(var(--muted-foreground)))] [--shiki-token-keyword:var(--rfr-code-block-syntax-keyword,hsl(var(--primary-text,var(--primary))))] [--shiki-token-link:var(--rfr-code-block-syntax-keyword,hsl(var(--primary-text,var(--primary))))] [--shiki-token-string:var(--rfr-code-block-syntax-string,hsl(var(--success-text,var(--success))))] [--shiki-token-string-expression:var(--rfr-code-block-syntax-string,hsl(var(--success-text,var(--success))))] [--shiki-token-constant:var(--rfr-code-block-syntax-number,hsl(var(--pending-text,var(--warning))))] [--shiki-token-parameter:var(--rfr-code-block-fg,hsl(var(--foreground)))] [--shiki-token-function:var(--rfr-code-block-syntax-function,hsl(var(--info-text,var(--info))))] [--shiki-token-punctuation:var(--rfr-code-block-syntax-punctuation,hsl(var(--muted-foreground)))]'

export const codeBlockContentVariants = cva({
  base: `m-0 overflow-x-auto px-[var(--rfr-code-block-padding-x,1rem)] py-[var(--rfr-code-block-padding-y,0.875rem)] [font-family:var(--rfr-code-block-font-family,var(--font-mono,ui-monospace,monospace))] text-[length:var(--rfr-code-block-font-size,var(--font-size-sm,0.875rem))] leading-[var(--rfr-code-block-line-height,1.625)] [tab-size:2] [scrollbar-width:thin] focus-visible:[outline:2px_solid_var(--rfr-code-block-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] ${markedCode} ${shikiCode}`,
})
