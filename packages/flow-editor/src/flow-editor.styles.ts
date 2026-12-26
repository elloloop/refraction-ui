import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a flow editor, on any element around it. */
export const flowEditorTokens = {
  name: 'flow-editor',
  tokens: {
    bg: { variable: '--rfr-flow-editor-bg', fallback: 'hsl(var(--background))', description: 'The canvas' },
    border: { variable: '--rfr-flow-editor-border', fallback: 'hsl(var(--border))', description: 'Line around the editor' },
    borderWidth: { variable: '--rfr-flow-editor-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line, and of the one around a node' },
    radius: { variable: '--rfr-flow-editor-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the editor' },
    heightSm: { variable: '--rfr-flow-editor-height-sm', fallback: '16rem', description: 'Height of a small editor that is given none' },
    heightMd: { variable: '--rfr-flow-editor-height-md', fallback: '24rem', description: 'Height of a medium one' },
    heightLg: { variable: '--rfr-flow-editor-height-lg', fallback: '32rem', description: 'Height of a large one' },
    ring: { variable: '--rfr-flow-editor-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a node' },
    'ring-width': { variable: '--rfr-flow-editor-ring-width', fallback: '2px', description: 'Width of that ring' },
    duration: { variable: '--rfr-flow-editor-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover and selection changes' },
    gridFg: { variable: '--rfr-flow-editor-grid-fg', fallback: 'hsl(var(--muted-foreground)/0.35)', description: 'Dots of the grid' },
    edgeFg: { variable: '--rfr-flow-editor-edge-fg', fallback: 'hsl(var(--muted-foreground)/0.6)', description: 'Lines between nodes, with their arrowheads' },
    edgeWidth: { variable: '--rfr-flow-editor-edge-width', fallback: '1.5px', description: 'Width of those lines' },
    labelFg: { variable: '--rfr-flow-editor-label-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text on a line' },
    labelFontSize: { variable: '--rfr-flow-editor-label-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of that text' },
    nodeBg: { variable: '--rfr-flow-editor-node-bg', fallback: 'hsl(var(--card))', description: 'Fill of a node' },
    nodeFg: { variable: '--rfr-flow-editor-node-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of a node' },
    nodeBorder: { variable: '--rfr-flow-editor-node-border', fallback: 'hsl(var(--border))', description: 'Line around a node' },
    nodeBorderHover: { variable: '--rfr-flow-editor-node-border-hover', fallback: 'hsl(var(--muted-foreground)/0.5)', description: 'That line under the pointer' },
    nodeBorderWidth: { variable: '--rfr-flow-editor-node-border-width', fallback: 'var(--rfr-flow-editor-border-width,max(1px,var(--border-width,1px)))', description: 'Width of that line' },
    nodeBorderSelected: { variable: '--rfr-flow-editor-node-border-selected', fallback: 'hsl(var(--primary))', description: 'That line, drawn twice as wide, of the selected node' },
    nodeRadius: { variable: '--rfr-flow-editor-node-radius', fallback: 'var(--radius)', description: 'Corners of a node' },
    nodeShadow: { variable: '--rfr-flow-editor-node-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a node' },
    nodeShadowHover: { variable: '--rfr-flow-editor-node-shadow-hover', fallback: 'var(--shadow-md)', description: 'What it becomes under the pointer' },
    nodeShadowSelected: { variable: '--rfr-flow-editor-node-shadow-selected', fallback: 'var(--shadow-md)', description: 'What it is on the selected node' },
    nodePaddingX: { variable: '--rfr-flow-editor-node-padding-x', fallback: '0.75rem', description: 'Room left and right in a node' },
    nodeFontSize: { variable: '--rfr-flow-editor-node-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of the text in a node' },
    nodeFontWeight: { variable: '--rfr-flow-editor-node-font-weight', fallback: '500', description: 'Weight of that text' },
  },
} satisfies TokenContract

/**
 * Root wrapper for the flow editor canvas: as wide as its container and as
 * high as its size, unless a class or style gives it another height.
 */
export const flowEditorVariants = cva({
  base: [
    'relative flex w-full overflow-hidden bg-[var(--rfr-flow-editor-bg,hsl(var(--background)))]',
    'rounded-[var(--rfr-flow-editor-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-flow-editor-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-flow-editor-border,hsl(var(--border)))]',
  ].join(' '),
  variants: {
    size: {
      sm: '[:where(&)]:h-[var(--rfr-flow-editor-height-sm,16rem)]',
      md: '[:where(&)]:h-[var(--rfr-flow-editor-height-md,24rem)]',
      lg: '[:where(&)]:h-[var(--rfr-flow-editor-height-lg,32rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** The canvas in the wrapper: it fills it, in the editor's own colours. */
export const flowCanvasClass = [
  'min-w-0 flex-1 [--rfr-infinite-canvas-bg:var(--rfr-flow-editor-bg,hsl(var(--background)))]',
  '[--rfr-infinite-canvas-grid-fg:var(--rfr-flow-editor-grid-fg,hsl(var(--muted-foreground)/0.35))]',
].join(' ')

/** A diagram that does not pan: it scrolls, and its grid scrolls with it. */
export const flowScrollClass = [
  'min-w-0 flex-1 overflow-auto bg-local bg-[size:1.5rem_1.5rem] bg-[position:0.75rem_0.75rem]',
  'bg-[image:radial-gradient(circle,var(--rfr-flow-editor-grid-fg,hsl(var(--muted-foreground)/0.35))_1px,transparent_1.5px)]',
  'outline-none focus-visible:[outline:var(--rfr-flow-editor-ring-width,2px)_solid_var(--rfr-flow-editor-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ')

/**
 * A single node box. A selected one has a primary line twice as wide; focus is
 * a ring outside, with a gap, so both can be seen at once.
 */
export const flowNodeVariants = cva({
  base: [
    'absolute flex items-center justify-center select-none',
    'rounded-[var(--rfr-flow-editor-node-radius,var(--radius))] border-[length:var(--rfr-flow-editor-node-border-width,var(--rfr-flow-editor-border-width,max(1px,var(--border-width,1px))))] border-solid',
    'bg-[var(--rfr-flow-editor-node-bg,hsl(var(--card)))] text-[color:var(--rfr-flow-editor-node-fg,hsl(var(--card-foreground)))]',
    'text-[length:var(--rfr-flow-editor-node-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-flow-editor-node-font-weight,500)]',
    'transition-[border-color,box-shadow] duration-[var(--rfr-flow-editor-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  ].join(' '),
  variants: {
    selected: {
      true: [
        'border-[color:var(--rfr-flow-editor-node-border-selected,hsl(var(--primary)))]',
        '[box-shadow:0_0_0_var(--rfr-flow-editor-node-border-width,var(--rfr-flow-editor-border-width,max(1px,var(--border-width,1px))))_var(--rfr-flow-editor-node-border-selected,hsl(var(--primary))),var(--rfr-flow-editor-node-shadow-selected,var(--shadow-md))]',
      ].join(' '),
      false:
        'border-[color:var(--rfr-flow-editor-node-border,hsl(var(--border)))] [box-shadow:var(--rfr-flow-editor-node-shadow,var(--shadow-sm))]',
    },
    interactive: {
      true: [
        'cursor-pointer outline-none focus-visible:[outline:var(--rfr-flow-editor-ring-width,2px)_solid_var(--rfr-flow-editor-ring,hsl(var(--ring)))] focus-visible:[outline-offset:3px]',
        '[&:not([aria-pressed=true])]:hover:border-[color:var(--rfr-flow-editor-node-border-hover,hsl(var(--muted-foreground)/0.5))] [&:not([aria-pressed=true])]:hover:[box-shadow:var(--rfr-flow-editor-node-shadow-hover,var(--shadow-md))]',
      ].join(' '),
      false: '',
    },
    draggable: {
      // The finger moves the node, not the page.
      true: 'touch-none data-[dragging]:cursor-grabbing',
      false: '',
    },
  },
  defaultVariants: {
    selected: 'false',
    interactive: 'true',
    draggable: 'false',
  },
})

/** The label of a node, on two lines at most. */
export const flowNodeLabelClass =
  'pointer-events-none min-w-0 line-clamp-2 break-words text-center px-[var(--rfr-flow-editor-node-padding-x,0.75rem)]'

/** SVG `<path>` element class for an edge. */
export const flowEdgePathClass =
  'fill-none [stroke:var(--rfr-flow-editor-edge-fg,hsl(var(--muted-foreground)/0.6))] [stroke-width:var(--rfr-flow-editor-edge-width,1.5px)] [stroke-linejoin:round]'

/**
 * Text label at the midpoint of an edge. It lies on the line, so a rim in the
 * colour of the canvas keeps the line away from the letters.
 */
export const flowEdgeLabelClass = [
  'pointer-events-none select-none [dominant-baseline:central]',
  '[fill:var(--rfr-flow-editor-label-fg,hsl(var(--muted-foreground)))] text-[length:var(--rfr-flow-editor-label-font-size,var(--font-size-xs,0.75rem))] font-medium',
  '[paint-order:stroke] [stroke:var(--rfr-flow-editor-bg,hsl(var(--background)))] [stroke-linejoin:round] [stroke-width:6px]',
].join(' ')
