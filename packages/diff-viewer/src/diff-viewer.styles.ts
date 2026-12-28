import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a diff viewer reads. A brand sets any of them; each
 * falls back to the theme's tokens. The syntax colours paint the code in the
 * editor, where classes do not reach.
 */
export const diffViewerTokens: TokenContract = {
  name: 'diff-viewer',
  tokens: {
    bg: { variable: '--rfr-diff-viewer-bg', fallback: 'hsl(var(--background))', description: 'Behind the code and the active tab' },
    fg: { variable: '--rfr-diff-viewer-fg', fallback: 'hsl(var(--foreground))', description: 'Code, and the name of the active file' },
    'muted-fg': { variable: '--rfr-diff-viewer-muted-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Other files, folders, headings, line numbers' },
    border: { variable: '--rfr-diff-viewer-border', fallback: 'hsl(var(--border))', description: 'Lines between the parts' },
    'border-width': { variable: '--rfr-diff-viewer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of those lines' },
    radius: { variable: '--rfr-diff-viewer-radius', fallback: '0px', description: 'Corners; square, since the viewer fills its parent' },
    ring: { variable: '--rfr-diff-viewer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a file' },
    indicator: { variable: '--rfr-diff-viewer-indicator', fallback: 'hsl(var(--primary))', description: 'Mark at the edge of the active file' },
    'font-size': { variable: '--rfr-diff-viewer-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Files, tabs and the status bar' },
    'code-font-size': { variable: '--rfr-diff-viewer-code-font-size', fallback: '0.8125rem', description: 'Code' },
    'code-line-height': { variable: '--rfr-diff-viewer-code-line-height', fallback: '1.25rem', description: 'Height of a line of code' },
    'sidebar-bg': { variable: '--rfr-diff-viewer-sidebar-bg', fallback: 'hsl(var(--sidebar-background,var(--muted)))', description: 'Behind the files and the tabs' },
    'item-bg-hover': { variable: '--rfr-diff-viewer-item-bg-hover', fallback: 'hsl(var(--muted))', description: 'A file under the pointer' },
    'item-bg-active': { variable: '--rfr-diff-viewer-item-bg-active', fallback: 'hsl(var(--muted))', description: 'The active file in the sidebar' },
    'tab-height': { variable: '--rfr-diff-viewer-tab-height', fallback: '2.25rem', description: 'Height of the tab bar' },
    'status-bar-bg': { variable: '--rfr-diff-viewer-status-bar-bg', fallback: 'hsl(var(--sidebar-background,var(--muted)))', description: 'Behind the status bar' },
    'status-bar-fg': { variable: '--rfr-diff-viewer-status-bar-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the status bar' },
    'status-bar-height': { variable: '--rfr-diff-viewer-status-bar-height', fallback: '1.75rem', description: 'Height of the status bar' },
    'added-fg': { variable: '--rfr-diff-viewer-added-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Counts, marks and line numbers of what was added' },
    'added-bg': { variable: '--rfr-diff-viewer-added-bg', fallback: 'hsl(var(--success)/0.12)', description: 'Behind an added line' },
    'added-word-bg': { variable: '--rfr-diff-viewer-added-word-bg', fallback: 'hsl(var(--success)/0.16)', description: 'Over the added words of a line' },
    'deleted-fg': { variable: '--rfr-diff-viewer-deleted-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Counts, marks and line numbers of what was deleted' },
    'deleted-bg': { variable: '--rfr-diff-viewer-deleted-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Behind a deleted line' },
    'deleted-word-bg': { variable: '--rfr-diff-viewer-deleted-word-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.14)', description: 'Over the deleted words of a line' },
    'modified-fg': { variable: '--rfr-diff-viewer-modified-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Mark of a modified file' },
    'renamed-fg': { variable: '--rfr-diff-viewer-renamed-fg', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Mark of a renamed file' },
    'gap-bg': { variable: '--rfr-diff-viewer-gap-bg', fallback: 'hsl(var(--muted))', description: 'Where one side has no line to show' },
    'selection-bg': { variable: '--rfr-diff-viewer-selection-bg', fallback: 'hsl(var(--primary)/0.2)', description: 'Selected code' },
    'syntax-comment': { variable: '--rfr-diff-viewer-syntax-comment', fallback: 'hsl(var(--muted-foreground))', description: 'Comments' },
    'syntax-keyword': { variable: '--rfr-diff-viewer-syntax-keyword', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Keywords and tags' },
    'syntax-string': { variable: '--rfr-diff-viewer-syntax-string', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Strings' },
    'syntax-number': { variable: '--rfr-diff-viewer-syntax-number', fallback: 'hsl(var(--pending-text,var(--warning)))', description: 'Numbers and constants' },
    'syntax-type': { variable: '--rfr-diff-viewer-syntax-type', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Types and attributes' },
    'syntax-function': { variable: '--rfr-diff-viewer-syntax-function', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Functions' },
    'syntax-punctuation': { variable: '--rfr-diff-viewer-syntax-punctuation', fallback: 'hsl(var(--muted-foreground))', description: 'Brackets and operators' },
  },
}

/** Paints the viewer in the dark palette of the theme, whatever the page around it uses. */
const darkPalette = 'dark [color-scheme:dark]'

export const diffViewerVariants = cva({
  base: 'flex flex-col overflow-hidden rounded-[var(--rfr-diff-viewer-radius,0px)] bg-[var(--rfr-diff-viewer-bg,hsl(var(--background)))] font-sans text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-diff-viewer-fg,hsl(var(--foreground)))]',
  variants: {
    theme: {
      /** The palette of the page. */
      light: '',
      dark: darkPalette,
    },
    fullscreen: {
      // As tall as the screen, or as the parent when that has a height.
      'true': 'h-screen max-h-full',
      'false': '',
    },
  },
  defaultVariants: {
    theme: 'light',
    fullscreen: 'true',
  },
})

const focusRing =
  'focus-visible:[outline:2px_solid_var(--rfr-diff-viewer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

/** The parts take their colours from the palette of the root, so `theme` changes nothing here. */
const theme = { light: '', dark: '' }

export const sidebarVariants = cva({
  base: 'shrink-0 overflow-auto border-solid border-0 border-e-[length:var(--rfr-diff-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-diff-viewer-border,hsl(var(--border)))] bg-[var(--rfr-diff-viewer-sidebar-bg,hsl(var(--sidebar-background,var(--muted))))]',
  variants: { theme },
  defaultVariants: { theme: 'light' },
})

/** "Files (3)" above the files. */
export const sidebarHeadingStyles =
  'px-3 pb-1.5 pt-2.5 text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] font-medium text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))]'

export const sidebarItemVariants = cva({
  base: `block w-full cursor-pointer border-0 px-3 py-1.5 text-start font-mono text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] leading-normal transition-colors motion-reduce:transition-none ${focusRing}`,
  variants: {
    active: {
      'true':
        'bg-[var(--rfr-diff-viewer-item-bg-active,hsl(var(--muted)))] text-[color:var(--rfr-diff-viewer-fg,hsl(var(--foreground)))] [box-shadow:inset_2px_0_0_var(--rfr-diff-viewer-indicator,hsl(var(--primary)))] rtl:[box-shadow:inset_-2px_0_0_var(--rfr-diff-viewer-indicator,hsl(var(--primary)))]',
      'false':
        'bg-transparent text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))] hover:bg-[var(--rfr-diff-viewer-item-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-diff-viewer-fg,hsl(var(--foreground)))]',
    },
    theme,
  },
  defaultVariants: {
    active: 'false',
    theme: 'light',
  },
})

/** The folder of a file, under its name. */
export const sidebarItemFolderStyles =
  'mt-0.5 block truncate ps-5 text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))]'

export const tabBarVariants = cva({
  base: 'flex shrink-0 items-stretch overflow-x-auto overflow-y-hidden [scrollbar-width:none] border-solid border-0 border-b-[length:var(--rfr-diff-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-diff-viewer-border,hsl(var(--border)))] bg-[var(--rfr-diff-viewer-sidebar-bg,hsl(var(--sidebar-background,var(--muted))))]',
  variants: { theme },
  defaultVariants: { theme: 'light' },
})

export const tabVariants = cva({
  base: `flex h-[var(--rfr-diff-viewer-tab-height,2.25rem)] shrink-0 cursor-pointer items-center gap-1.5 whitespace-nowrap border-solid border-0 border-e-[length:var(--rfr-diff-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-diff-viewer-border,hsl(var(--border)))] px-3 font-mono text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] transition-colors motion-reduce:transition-none ${focusRing}`,
  variants: {
    active: {
      'true':
        'bg-[var(--rfr-diff-viewer-bg,hsl(var(--background)))] text-[color:var(--rfr-diff-viewer-fg,hsl(var(--foreground)))] [box-shadow:inset_0_-2px_0_var(--rfr-diff-viewer-indicator,hsl(var(--primary)))]',
      'false':
        'bg-transparent text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))] hover:bg-[var(--rfr-diff-viewer-item-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-diff-viewer-fg,hsl(var(--foreground)))]',
    },
    theme,
  },
  defaultVariants: {
    active: 'false',
    theme: 'light',
  },
})

export const statusBarVariants = cva({
  base: 'flex h-[var(--rfr-diff-viewer-status-bar-height,1.75rem)] shrink-0 items-center gap-3 whitespace-nowrap border-solid border-0 border-t-[length:var(--rfr-diff-viewer-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-diff-viewer-border,hsl(var(--border)))] bg-[var(--rfr-diff-viewer-status-bar-bg,hsl(var(--sidebar-background,var(--muted))))] px-3 font-mono text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] tabular-nums text-[color:var(--rfr-diff-viewer-status-bar-fg,hsl(var(--muted-foreground)))]',
  variants: { theme },
  defaultVariants: { theme: 'light' },
})

export const addedCountStyles = 'text-[color:var(--rfr-diff-viewer-added-fg,hsl(var(--success-text,var(--success))))]'
export const deletedCountStyles = 'text-[color:var(--rfr-diff-viewer-deleted-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The mark in front of a file: a square with a plus, a minus, a dot or an arrow. */
export const fileStatusVariants = cva({
  base: 'size-3.5 shrink-0',
  variants: {
    status: {
      added: addedCountStyles,
      modified: 'text-[color:var(--rfr-diff-viewer-modified-fg,hsl(var(--warning-text,var(--warning))))]',
      deleted: deletedCountStyles,
      renamed: 'text-[color:var(--rfr-diff-viewer-renamed-fg,hsl(var(--info-text,var(--info))))]',
    },
  },
  defaultVariants: { status: 'modified' },
})

/** What stands in for the editor until it has loaded. */
export const editorLoadingStyles =
  'flex h-full items-center justify-center text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))]'

/** "Original" and "Modified" above the two sides. */
export const diffSideHeadingStyles =
  'sticky left-0 px-3 pb-1.5 font-sans text-[length:var(--rfr-diff-viewer-font-size,var(--font-size-xs,0.75rem))] font-medium text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))]'

/** One line of a diff that is drawn without an editor. */
export const diffLineVariants = cva({
  base: 'flex min-h-[var(--rfr-diff-viewer-code-line-height,1.25rem)] whitespace-pre pr-4 font-mono text-[length:var(--rfr-diff-viewer-code-font-size,0.8125rem)] leading-[var(--rfr-diff-viewer-code-line-height,1.25rem)]',
  variants: {
    type: {
      same: '',
      add: 'bg-[var(--rfr-diff-viewer-added-bg,hsl(var(--success)/0.12))]',
      del: 'bg-[var(--rfr-diff-viewer-deleted-bg,hsl(var(--destructive-text,var(--destructive))/0.08))]',
      gap: 'bg-[var(--rfr-diff-viewer-gap-bg,hsl(var(--muted)))]',
    },
  },
  defaultVariants: { type: 'same' },
})

/** The line number, and the plus or minus, in front of a line. */
export const diffGutterVariants = cva({
  base: 'inline-block shrink-0 select-none text-right tabular-nums',
  variants: {
    type: {
      same: 'text-[color:var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))]',
      add: addedCountStyles,
      del: deletedCountStyles,
      gap: '',
    },
  },
  defaultVariants: { type: 'same' },
})
