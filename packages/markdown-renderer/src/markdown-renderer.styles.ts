import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property rendered markdown reads. A brand sets any of them;
 * each falls back to the theme's tokens. The syntax colours paint blocks of
 * code, and what Prism or highlight.js puts into them.
 */
export const markdownRendererTokens: TokenContract = {
  name: 'markdown-renderer',
  tokens: {
    bg: { variable: '--rfr-markdown-renderer-bg', fallback: 'transparent', description: 'Fill' },
    fg: { variable: '--rfr-markdown-renderer-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    marker: { variable: '--rfr-markdown-renderer-marker', fallback: 'hsl(var(--muted-foreground))', description: 'Bullets and numbers of lists' },
    'font-size-sm': { variable: '--rfr-markdown-renderer-font-size-sm', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, small. Headings, code and gaps follow it' },
    'font-size': { variable: '--rfr-markdown-renderer-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size' },
    'font-size-lg': { variable: '--rfr-markdown-renderer-font-size-lg', fallback: 'var(--font-size-lg,1.125rem)', description: 'Text size, large' },
    'line-height': { variable: '--rfr-markdown-renderer-line-height', fallback: '1.625', description: 'Height of a line of text' },
    'strong-font-weight': { variable: '--rfr-markdown-renderer-strong-font-weight', fallback: '600', description: 'Weight of bold text' },
    'heading-fg': { variable: '--rfr-markdown-renderer-heading-fg', fallback: 'hsl(var(--foreground))', description: 'Headings' },
    'heading-font-family': { variable: '--rfr-markdown-renderer-heading-font-family', fallback: 'var(--font-heading,inherit)', description: 'Typeface of headings' },
    'heading-font-weight': { variable: '--rfr-markdown-renderer-heading-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of headings' },
    'heading-letter-spacing': { variable: '--rfr-markdown-renderer-heading-letter-spacing', fallback: '-0.015em', description: 'Letter spacing of headings' },
    link: { variable: '--rfr-markdown-renderer-link', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links' },
    'link-hover': { variable: '--rfr-markdown-renderer-link-hover', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links under the pointer' },
    'link-font-weight': { variable: '--rfr-markdown-renderer-link-font-weight', fallback: '500', description: 'Weight of links' },
    ring: { variable: '--rfr-markdown-renderer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of links and blocks of code' },
    border: { variable: '--rfr-markdown-renderer-border', fallback: 'hsl(var(--border))', description: 'Rules, and the lines of tables' },
    'border-width': { variable: '--rfr-markdown-renderer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of rules, and of the lines of tables' },
    'table-head-fg': { variable: '--rfr-markdown-renderer-table-head-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the first row of a table' },
    'table-head-font-weight': { variable: '--rfr-markdown-renderer-table-head-font-weight', fallback: '600', description: 'Weight of that text' },
    'quote-bg': { variable: '--rfr-markdown-renderer-quote-bg', fallback: 'transparent', description: 'Fill of a quote' },
    'quote-fg': { variable: '--rfr-markdown-renderer-quote-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of a quote' },
    'quote-border': { variable: '--rfr-markdown-renderer-quote-border', fallback: 'hsl(var(--border))', description: 'Line beside a quote' },
    'quote-border-width': { variable: '--rfr-markdown-renderer-quote-border-width', fallback: '3px', description: 'Width of that line' },
    'task-radius': { variable: '--rfr-markdown-renderer-task-radius', fallback: 'min(var(--radius),3px)', description: 'Corners of a task checkbox' },
    'code-bg': { variable: '--rfr-markdown-renderer-code-bg', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of code in a sentence' },
    'code-fg': { variable: '--rfr-markdown-renderer-code-fg', fallback: 'hsl(var(--foreground))', description: 'Code in a sentence' },
    'code-radius': { variable: '--rfr-markdown-renderer-code-radius', fallback: 'min(var(--radius),0.375em)', description: 'Corners of code in a sentence' },
    'code-font-family': { variable: '--rfr-markdown-renderer-code-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of all code' },
    'code-font-size': { variable: '--rfr-markdown-renderer-code-font-size', fallback: '0.875em', description: 'Size of all code, in the size of the text around it' },
    'code-padding-x': { variable: '--rfr-markdown-renderer-code-padding-x', fallback: '0.375em', description: 'Room left and right of code in a sentence' },
    'code-block-bg': { variable: '--rfr-markdown-renderer-code-block-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill of a block of code' },
    'code-block-fg': { variable: '--rfr-markdown-renderer-code-block-fg', fallback: 'hsl(var(--foreground))', description: 'Text of a block of code' },
    'code-block-border': { variable: '--rfr-markdown-renderer-code-block-border', fallback: 'hsl(var(--border))', description: 'Outline of a block of code' },
    'code-block-border-width': { variable: '--rfr-markdown-renderer-code-block-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that outline' },
    'code-block-radius': { variable: '--rfr-markdown-renderer-code-block-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a block of code' },
    'code-block-padding-x': { variable: '--rfr-markdown-renderer-code-block-padding-x', fallback: '1rem', description: 'Room left and right in a block of code' },
    'code-block-padding-y': { variable: '--rfr-markdown-renderer-code-block-padding-y', fallback: '0.875rem', description: 'Room above and below in a block of code' },
    'syntax-comment': { variable: '--rfr-markdown-renderer-syntax-comment', fallback: 'hsl(var(--muted-foreground))', description: 'Comments' },
    'syntax-keyword': { variable: '--rfr-markdown-renderer-syntax-keyword', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Keywords and tags' },
    'syntax-string': { variable: '--rfr-markdown-renderer-syntax-string', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Strings' },
    'syntax-number': { variable: '--rfr-markdown-renderer-syntax-number', fallback: 'hsl(var(--pending-text,var(--warning)))', description: 'Numbers and constants' },
    'syntax-type': { variable: '--rfr-markdown-renderer-syntax-type', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Types and attributes' },
    'syntax-function': { variable: '--rfr-markdown-renderer-syntax-function', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Functions' },
    'syntax-punctuation': { variable: '--rfr-markdown-renderer-syntax-punctuation', fallback: 'hsl(var(--muted-foreground))', description: 'Brackets and operators' },
  },
}

// The colours of the typography plugin, which are greys of its own.
const colours =
  '[--tw-prose-body:var(--rfr-markdown-renderer-fg,hsl(var(--foreground)))] [--tw-prose-lead:var(--rfr-markdown-renderer-fg,hsl(var(--foreground)))] [--tw-prose-headings:var(--rfr-markdown-renderer-heading-fg,hsl(var(--foreground)))] [--tw-prose-bold:currentColor] [--tw-prose-links:var(--rfr-markdown-renderer-link,hsl(var(--primary-text,var(--primary))))] [--tw-prose-bullets:var(--rfr-markdown-renderer-marker,hsl(var(--muted-foreground)))] [--tw-prose-counters:var(--rfr-markdown-renderer-marker,hsl(var(--muted-foreground)))] [--tw-prose-captions:var(--rfr-markdown-renderer-quote-fg,hsl(var(--muted-foreground)))] [--tw-prose-quotes:var(--rfr-markdown-renderer-quote-fg,hsl(var(--muted-foreground)))] [--tw-prose-quote-borders:var(--rfr-markdown-renderer-quote-border,hsl(var(--border)))] [--tw-prose-hr:var(--rfr-markdown-renderer-border,hsl(var(--border)))] [--tw-prose-th-borders:var(--rfr-markdown-renderer-border,hsl(var(--border)))] [--tw-prose-td-borders:var(--rfr-markdown-renderer-border,hsl(var(--border)))] [--tw-prose-code:var(--rfr-markdown-renderer-code-fg,hsl(var(--foreground)))] [--tw-prose-kbd:var(--rfr-markdown-renderer-code-fg,hsl(var(--foreground)))] [--tw-prose-pre-code:var(--rfr-markdown-renderer-code-block-fg,hsl(var(--foreground)))] [--tw-prose-pre-bg:var(--rfr-markdown-renderer-code-block-bg,hsl(var(--surface-subtle,var(--muted))))]'

// The plugin leaves the fifth and sixth level looking like plain text, and far
// from the text under them. The last three are no larger than the text, so in a
// theme of light headings they get some weight.
const headings =
  'prose-headings:[font-family:var(--rfr-markdown-renderer-heading-font-family,var(--font-heading,inherit))] prose-headings:[font-weight:var(--rfr-markdown-renderer-heading-font-weight,var(--heading-weight,600))] prose-headings:[letter-spacing:var(--rfr-markdown-renderer-heading-letter-spacing,-0.015em)] prose-headings:text-balance [&_:where(h4,h5,h6)]:[font-weight:var(--rfr-markdown-renderer-heading-font-weight,max(500,var(--heading-weight,600)))] prose-h5:mt-[1.5em] prose-h5:mb-[0.5em] prose-h5:text-[length:0.875em] prose-h5:text-[color:var(--tw-prose-headings)] prose-h6:mt-[1.5em] prose-h6:mb-[0.5em] prose-h6:text-[length:0.875em] prose-h6:text-[color:var(--tw-prose-captions)] [&_:is(h5,h6)+*]:mt-0'

const text =
  'prose-strong:[font-weight:var(--rfr-markdown-renderer-strong-font-weight,600)] prose-li:my-[0.375em] prose-hr:my-[2em] prose-hr:border-t-[length:var(--rfr-markdown-renderer-border-width,max(1px,var(--border-width,1px)))] prose-blockquote:bg-[var(--rfr-markdown-renderer-quote-bg,transparent)] prose-blockquote:border-solid prose-blockquote:border-s-[length:var(--rfr-markdown-renderer-quote-border-width,3px)] prose-blockquote:font-normal prose-blockquote:not-italic [&_:where(blockquote_p)]:before:content-none [&_:where(blockquote_p)]:after:content-none'

// The box of a task stands where the bullet of the others does.
// The box is drawn here, so that it looks the same in every browser. The space
// after it in the markup makes up the rest of the room before the words.
const tasks =
  "[&_.task-list-item]:list-none [&_.task-list-item_input]:me-[0.12em] [&_.task-list-item_input]:ms-[-1.4em] [&_.task-list-item_input]:size-[1em] [&_.task-list-item_input]:align-[-0.125em] [&_.task-list-item_input]:appearance-none [&_.task-list-item_input]:relative [&_.task-list-item_input]:rounded-[var(--rfr-markdown-renderer-task-radius,min(var(--radius),3px))] [&_.task-list-item_input]:border-2 [&_.task-list-item_input]:border-solid [&_.task-list-item_input]:border-[color:var(--rfr-markdown-renderer-marker,hsl(var(--muted-foreground)))] [&_.task-list-item_input:checked]:bg-[var(--rfr-markdown-renderer-marker,hsl(var(--muted-foreground)))] [&_.task-list-item_input:checked]:after:content-[''] [&_.task-list-item_input:checked]:after:absolute [&_.task-list-item_input:checked]:after:left-[0.2em] [&_.task-list-item_input:checked]:after:top-0 [&_.task-list-item_input:checked]:after:h-[0.55em] [&_.task-list-item_input:checked]:after:w-[0.28em] [&_.task-list-item_input:checked]:after:rotate-45 [&_.task-list-item_input:checked]:after:border-solid [&_.task-list-item_input:checked]:after:border-0 [&_.task-list-item_input:checked]:after:border-r-2 [&_.task-list-item_input:checked]:after:border-b-2 [&_.task-list-item_input:checked]:after:border-[color:hsl(var(--background))]"

// Tables read in the size of the text, with the same room in every cell.
const tables =
  'prose-table:text-[length:1em] prose-table:[line-height:inherit] prose-thead:border-b-[length:var(--rfr-markdown-renderer-border-width,max(1px,var(--border-width,1px)))] prose-tr:border-b-[length:var(--rfr-markdown-renderer-border-width,max(1px,var(--border-width,1px)))] prose-tr:border-solid prose-tr:border-[color:var(--rfr-markdown-renderer-border,hsl(var(--border)))] [&_:is(th,td)]:p-2 [&_:is(th,td)]:align-middle prose-th:[font-family:inherit] prose-th:[letter-spacing:normal] prose-th:text-[color:var(--rfr-markdown-renderer-table-head-fg,hsl(var(--foreground)))] prose-th:[font-weight:var(--rfr-markdown-renderer-table-head-font-weight,600)] [&_[align=center]]:text-center [&_[align=left]]:text-left [&_[align=right]]:text-right'

const pictures = 'prose-img:my-0 prose-img:inline-block prose-img:max-w-full'

const links =
  'prose-a:rounded-sm prose-a:[font-weight:var(--rfr-markdown-renderer-link-font-weight,500)] prose-a:underline prose-a:decoration-current/40 prose-a:underline-offset-[0.2em] prose-a:transition-colors prose-a:hover:text-[color:var(--rfr-markdown-renderer-link-hover,hsl(var(--primary-text,var(--primary))))] prose-a:hover:decoration-current prose-a:focus-visible:[outline:2px_solid_var(--rfr-markdown-renderer-ring,hsl(var(--ring)))] prose-a:focus-visible:[outline-offset:2px] motion-reduce:prose-a:transition-none'

// The plugin's sizes shrink code in a block twice: the block, and the code in it.
const code =
  'prose-code:[font-family:var(--rfr-markdown-renderer-code-font-family,var(--font-mono,ui-monospace,monospace))] prose-code:font-normal prose-code:before:content-none prose-code:after:content-none [&_:where(:not(pre)>code)]:rounded-[var(--rfr-markdown-renderer-code-radius,min(var(--radius),0.375em))] [&_:where(:not(pre)>code)]:bg-[var(--rfr-markdown-renderer-code-bg,hsl(var(--foreground)/0.07))] [&_:where(:not(pre)>code)]:px-[var(--rfr-markdown-renderer-code-padding-x,0.375em)] [&_:where(:not(pre)>code)]:py-[0.125em] [&_:where(:not(pre)>code)]:text-[length:var(--rfr-markdown-renderer-code-font-size,0.875em)] [&_:where(:not(pre)>code)]:[box-decoration-break:clone] [&_:where(pre>code)]:[font-size:inherit] prose-code:[direction:ltr] prose-code:[unicode-bidi:isolate]'

const codeBlocks =
  'prose-pre:rounded-[var(--rfr-markdown-renderer-code-block-radius,var(--card-radius,var(--radius)))] prose-pre:border-solid prose-pre:border-[length:var(--rfr-markdown-renderer-code-block-border-width,max(1px,var(--border-width,1px)))] prose-pre:border-[color:var(--rfr-markdown-renderer-code-block-border,hsl(var(--border)))] prose-pre:px-[var(--rfr-markdown-renderer-code-block-padding-x,1rem)] prose-pre:py-[var(--rfr-markdown-renderer-code-block-padding-y,0.875rem)] prose-pre:text-[length:var(--rfr-markdown-renderer-code-font-size,0.875em)] prose-pre:leading-relaxed prose-pre:text-left prose-pre:[direction:ltr] prose-pre:[tab-size:2] prose-pre:[scrollbar-width:thin] prose-pre:focus-visible:[outline:2px_solid_var(--rfr-markdown-renderer-ring,hsl(var(--ring)))] prose-pre:focus-visible:[outline-offset:-2px]'

/** What `highlight`, Prism and highlight.js mark up. */
const markedCode =
  '[&_:is(.token.punctuation,.token.operator,.hljs-punctuation,.hljs-operator)]:text-[color:var(--rfr-markdown-renderer-syntax-punctuation,hsl(var(--muted-foreground)))] [&_:is(.token.comment,.token.prolog,.token.doctype,.hljs-comment,.hljs-quote,.hljs-meta)]:text-[color:var(--rfr-markdown-renderer-syntax-comment,hsl(var(--muted-foreground)))] [&_:is(.token.keyword,.token.atrule,.token.tag,.token.selector,.hljs-keyword,.hljs-name,.hljs-selector-tag)]:text-[color:var(--rfr-markdown-renderer-syntax-keyword,hsl(var(--primary-text,var(--primary))))] [&_:is(.token.string,.token.char,.token.regex,.token.attr-value,.hljs-string,.hljs-regexp)]:text-[color:var(--rfr-markdown-renderer-syntax-string,hsl(var(--success-text,var(--success))))] [&_:is(.token.number,.token.boolean,.token.constant,.token.symbol,.hljs-number,.hljs-literal,.hljs-symbol)]:text-[color:var(--rfr-markdown-renderer-syntax-number,hsl(var(--pending-text,var(--warning))))] [&_:is(.token.class-name,.token.builtin,.token.attr-name,.token.property,.hljs-type,.hljs-attr,.hljs-attribute,[class*=hljs-built])]:text-[color:var(--rfr-markdown-renderer-syntax-type,hsl(var(--info-text,var(--info))))] [&_:is(.token.function,.hljs-title)]:text-[color:var(--rfr-markdown-renderer-syntax-function,hsl(var(--info-text,var(--info))))]'

export const proseVariants = cva({
  base: `prose max-w-none [overflow-wrap:break-word] leading-[var(--rfr-markdown-renderer-line-height,1.625)] ${colours} ${headings} ${text} ${tasks} ${tables} ${pictures} ${links} ${code} ${codeBlocks} ${markedCode}`,
  variants: {
    size: {
      sm: 'prose-sm text-[length:var(--rfr-markdown-renderer-font-size-sm,var(--font-size-sm,0.875rem))]',
      default: 'prose-base text-[length:var(--rfr-markdown-renderer-font-size,var(--font-size-base,1rem))]',
      lg: 'prose-lg text-[length:var(--rfr-markdown-renderer-font-size-lg,var(--font-size-lg,1.125rem))]',
    },
    /** `page` shows the surface it lies on. The others bring their own, `dark` with the dark colours of the theme. */
    theme: {
      page: 'bg-[var(--rfr-markdown-renderer-bg,transparent)]',
      light: 'bg-[var(--rfr-markdown-renderer-bg,hsl(var(--background)))]',
      dark: 'dark [color-scheme:dark] bg-[var(--rfr-markdown-renderer-bg,hsl(var(--background)))]',
    },
  },
  defaultVariants: {
    size: 'default',
    theme: 'page',
  },
})
