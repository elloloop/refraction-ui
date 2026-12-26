import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a file tree, on any element around it. */
export const fileTreeTokens = {
  name: 'file-tree',
  tokens: {
    height: { variable: '--rfr-file-tree-height', fallback: '1.75rem', description: 'Least height of a row; under a finger it is at least 44px' },
    paddingX: { variable: '--rfr-file-tree-padding-x', fallback: '0.5rem', description: 'Room at the start and end of a row' },
    indent: { variable: '--rfr-file-tree-indent', fallback: '1rem', description: 'How much further in each level starts' },
    gap: { variable: '--rfr-file-tree-gap', fallback: '0.375rem', description: 'Room between chevron, icon and name' },
    radius: { variable: '--rfr-file-tree-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of a row' },
    fontSize: { variable: '--rfr-file-tree-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the names' },
    fontWeight: { variable: '--rfr-file-tree-font-weight', fallback: '400', description: 'Weight of the names' },
    fontWeightSelected: { variable: '--rfr-file-tree-font-weight-selected', fallback: '500', description: 'Weight of the selected name' },
    fg: { variable: '--rfr-file-tree-fg', fallback: 'hsl(var(--foreground))', description: 'Names' },
    fgSelected: { variable: '--rfr-file-tree-fg-selected', fallback: 'hsl(var(--accent-foreground))', description: 'Name and icons of the selected row' },
    bgHover: { variable: '--rfr-file-tree-bg-hover', fallback: 'hsl(var(--muted))', description: 'Row under the pointer' },
    bgActive: { variable: '--rfr-file-tree-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Row being pressed' },
    bgSelected: { variable: '--rfr-file-tree-bg-selected', fallback: 'hsl(var(--accent))', description: 'Selected row' },
    iconFg: { variable: '--rfr-file-tree-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevrons, folders and files' },
    iconSize: { variable: '--rfr-file-tree-icon-size', fallback: '1rem', description: 'Width and height of the icons' },
    ring: { variable: '--rfr-file-tree-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring, inside the row' },
    'ring-width': { variable: '--rfr-file-tree-ring-width', fallback: '2px', description: 'Width of that ring' },
    disabledOpacity: { variable: '--rfr-file-tree-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Rows that cannot be chosen' },
    duration: { variable: '--rfr-file-tree-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover, and the turn of a chevron' },
  },
} satisfies TokenContract

/** Tree container. */
export const fileTreeVariants = cva({
  base: 'w-full text-[length:var(--rfr-file-tree-font-size,var(--font-size-sm,0.875rem))]',
})

/** The lists the rows sit in: the tree itself and each opened folder. */
export const fileTreeListClass = 'm-0 list-none p-0'

/**
 * A single tree row (treeitem). The `selected` variant carries the
 * selected-row treatment so adapters never inline these classes.
 */
export const fileTreeItemVariants = cva({
  base: [
    'group/row flex w-full cursor-pointer select-none items-center leading-snug',
    'min-h-[var(--rfr-file-tree-height,1.75rem)] [@media(pointer:coarse)]:min-h-[max(2.75rem,var(--rfr-file-tree-height,1.75rem))]',
    'py-1 pe-[var(--rfr-file-tree-padding-x,0.5rem)]',
    'gap-[var(--rfr-file-tree-gap,0.375rem)] rounded-[var(--rfr-file-tree-radius,calc(var(--radius)-2px))]',
    'transition-[color,background-color] duration-[var(--rfr-file-tree-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
    // Inside the row: a scrolling sidebar would cut an outer ring off.
    'outline-none focus-visible:[outline:var(--rfr-file-tree-ring-width,2px)_solid_var(--rfr-file-tree-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
    'data-[disabled]:pointer-events-none data-[disabled]:opacity-[var(--rfr-file-tree-disabled-opacity,var(--disabled-opacity,0.5))]',
  ].join(' '),
  variants: {
    selected: {
      true: [
        'bg-[var(--rfr-file-tree-bg-selected,hsl(var(--accent)))] text-[color:var(--rfr-file-tree-fg-selected,hsl(var(--accent-foreground)))]',
        '[font-weight:var(--rfr-file-tree-font-weight-selected,500)]',
      ].join(' '),
      false: [
        'text-[color:var(--rfr-file-tree-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-file-tree-font-weight,400)]',
        'hover:bg-[var(--rfr-file-tree-bg-hover,hsl(var(--muted)))]',
        'active:bg-[var(--rfr-file-tree-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
      ].join(' '),
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

const icon =
  'h-[var(--rfr-file-tree-icon-size,1rem)] w-[var(--rfr-file-tree-icon-size,1rem)] shrink-0 group-aria-[selected=false]/row:text-[color:var(--rfr-file-tree-icon-fg,hsl(var(--muted-foreground)))]'

/** Folder or file icon preceding the label. */
export const fileTreeGlyphClass = icon

/** The room of an icon of the node's own, which fills it. */
export const fileTreeOwnGlyphClass = `${icon} inline-flex items-center justify-center [&>svg]:h-full [&>svg]:w-full`

/** The chevron of a folder. A file has the same room left empty, so that names line up. */
export const fileTreeChevronVariants = cva({
  base: `${icon} transition-transform duration-[var(--rfr-file-tree-duration,var(--transition-duration,150ms))] motion-reduce:transition-none`,
  variants: {
    expanded: {
      true: 'rotate-90',
      false: 'rtl:rotate-180',
    },
  },
  defaultVariants: {
    expanded: 'false',
  },
})

/** The room of a missing chevron. */
export const fileTreeChevronSpaceClass = 'w-[var(--rfr-file-tree-icon-size,1rem)] shrink-0'

/** The name; one that is too long ends in an ellipsis. */
export const fileTreeLabelClass = 'min-w-0 flex-1 truncate'

/** `padding-inline-start` of a row at a 1-based depth. */
export function fileTreeIndent(depth: number): string {
  return `calc(var(--rfr-file-tree-padding-x, 0.5rem) + ${depth - 1} * var(--rfr-file-tree-indent, 1rem))`
}

/** The icons, each the paths of a 24 × 24 drawing in 1.75 wide strokes. */
export const fileTreeIconPaths = {
  chevron: ['m9 6 6 6-6 6'],
  folder: ['M3 7a2 2 0 0 1 2-2h4l2 2.5h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z'],
  folderOpen: [
    'M5.5 19 8 12.2a1.8 1.8 0 0 1 1.7-1.2h11.1a1 1 0 0 1 .95 1.3l-1.9 5.4A1.9 1.9 0 0 1 18.05 19H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h4l2 2.5h7a2 2 0 0 1 2 2V11',
  ],
  file: ['M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z', 'M14 3v5h5'],
} as const
