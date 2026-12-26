import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a terminal reads. A brand sets any of them; each falls
 * back to the theme's tokens.
 */
export const terminalTokens: TokenContract = {
  name: 'terminal',
  tokens: {
    bg: { variable: '--rfr-terminal-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-terminal-fg', fallback: 'hsl(var(--foreground))', description: 'What the program prints' },
    border: { variable: '--rfr-terminal-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-terminal-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-terminal-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-terminal-shadow', fallback: 'none', description: 'Shadow' },
    ring: { variable: '--rfr-terminal-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring; the arrow keys scroll the lines' },
    'padding-x': { variable: '--rfr-terminal-padding-x', fallback: '1rem', description: 'Room left and right of the lines' },
    'padding-y': { variable: '--rfr-terminal-padding-y', fallback: '0.875rem', description: 'Room above and below the lines' },
    'font-family': { variable: '--rfr-terminal-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface' },
    'font-size': { variable: '--rfr-terminal-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'line-height': { variable: '--rfr-terminal-line-height', fallback: '1.625', description: 'Height of a line' },
    'max-height-sm': { variable: '--rfr-terminal-max-height-sm', fallback: '12rem', description: 'Greatest height, `sm`' },
    'max-height': { variable: '--rfr-terminal-max-height', fallback: '20rem', description: 'Greatest height, `md`' },
    'max-height-lg': { variable: '--rfr-terminal-max-height-lg', fallback: '32rem', description: 'Greatest height, `lg`' },
    command: { variable: '--rfr-terminal-command', fallback: 'hsl(var(--foreground))', description: 'Commands' },
    'command-font-weight': { variable: '--rfr-terminal-command-font-weight', fallback: '600', description: 'Weight of commands' },
    'command-gap': { variable: '--rfr-terminal-command-gap', fallback: '0.5rem', description: 'Room above a command that follows other lines' },
    prompt: { variable: '--rfr-terminal-prompt', fallback: 'hsl(var(--muted-foreground))', description: 'The prompt before a command' },
    stderr: { variable: '--rfr-terminal-stderr', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Errors' },
    info: { variable: '--rfr-terminal-info', fallback: 'hsl(var(--muted-foreground))', description: 'Notes and summaries' },
    success: { variable: '--rfr-terminal-success', fallback: 'hsl(var(--success-text,var(--success)))', description: 'What passed' },
  },
}

/** The panel the lines are in. It scrolls once they are taller than `maxHeight`. */
export const terminalVariants = cva({
  base: [
    'relative overflow-auto overscroll-contain rounded-[var(--rfr-terminal-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-terminal-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-terminal-border,hsl(var(--border)))] bg-[var(--rfr-terminal-bg,hsl(var(--card)))] [box-shadow:var(--rfr-terminal-shadow,none)]',
    'px-[var(--rfr-terminal-padding-x,1rem)] py-[var(--rfr-terminal-padding-y,0.875rem)]',
    '[font-family:var(--rfr-terminal-font-family,var(--font-mono,ui-monospace,monospace))] text-[length:var(--rfr-terminal-font-size,var(--font-size-sm,0.875rem))] leading-[var(--rfr-terminal-line-height,1.625)] text-[color:var(--rfr-terminal-fg,hsl(var(--foreground)))] [tab-size:4] [scrollbar-width:thin]',
    // As in a terminal, on a page that runs from right to left too.
    'text-left [direction:ltr]',
    // Without a line yet it is as tall as with one.
    "empty:before:block empty:before:h-[1lh] empty:before:content-['']",
    'focus-visible:[outline:2px_solid_var(--rfr-terminal-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  ].join(' '),
  variants: {
    maxHeight: {
      sm: 'max-h-[var(--rfr-terminal-max-height-sm,12rem)]',
      md: 'max-h-[var(--rfr-terminal-max-height,20rem)]',
      lg: 'max-h-[var(--rfr-terminal-max-height-lg,32rem)]',
      none: '',
    },
  },
  defaultVariants: {
    maxHeight: 'md',
  },
})

/** One line. An empty one keeps its height. */
export const terminalLineVariants = cva({
  base: 'min-h-[1lh] whitespace-pre-wrap [overflow-wrap:anywhere]',
  variants: {
    kind: {
      /** What was typed. It wraps beside the prompt, not under it. */
      command: 'flex [font-weight:var(--rfr-terminal-command-font-weight,600)] text-[color:var(--rfr-terminal-command,hsl(var(--foreground)))] [&:not(:first-child)]:mt-[var(--rfr-terminal-command-gap,0.5rem)]',
      /** What the program printed. */
      stdout: 'block text-[color:var(--rfr-terminal-fg,hsl(var(--foreground)))]',
      /** What it printed as an error. */
      stderr: 'block text-[color:var(--rfr-terminal-stderr,hsl(var(--destructive-text,var(--destructive))))]',
      /** A note or a summary. */
      info: 'block text-[color:var(--rfr-terminal-info,hsl(var(--muted-foreground)))]',
      /** What passed. */
      success: 'block text-[color:var(--rfr-terminal-success,hsl(var(--success-text,var(--success))))]',
    },
  },
  defaultVariants: {
    kind: 'stdout',
  },
})

/** The prompt symbol (`$`, `❯`, …) before a command. Copying the lines leaves it out. */
export const terminalPromptClass = 'mr-[1ch] shrink-0 select-none font-normal text-[color:var(--rfr-terminal-prompt,hsl(var(--muted-foreground)))]'
