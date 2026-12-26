import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a graph view, on any element around it. */
export const graphViewTokens = {
  name: 'graph-view',
  tokens: {
    bg: { variable: '--rfr-graph-view-bg', fallback: 'hsl(var(--background))', description: 'The canvas' },
    border: { variable: '--rfr-graph-view-border', fallback: 'hsl(var(--border))', description: 'Line around the graph' },
    borderWidth: { variable: '--rfr-graph-view-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the lines around the graph and its nodes' },
    radius: { variable: '--rfr-graph-view-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the graph' },
    height: { variable: '--rfr-graph-view-height', fallback: '20rem', description: 'Height of a graph that is given none' },
    ring: { variable: '--rfr-graph-view-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a node' },
    'ring-width': { variable: '--rfr-graph-view-ring-width', fallback: '2px', description: 'Width of that ring' },
    duration: { variable: '--rfr-graph-view-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover changes' },
    edgeFg: { variable: '--rfr-graph-view-edge-fg', fallback: 'hsl(var(--muted-foreground)/0.5)', description: 'Lines between nodes, with their arrowheads' },
    edgeWidth: { variable: '--rfr-graph-view-edge-width', fallback: '1.5px', description: 'Width of those lines' },
    nodeRadius: { variable: '--rfr-graph-view-node-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of a node' },
    nodePaddingX: { variable: '--rfr-graph-view-node-padding-x', fallback: '0.625rem', description: 'Room left and right in a node' },
    nodePaddingY: { variable: '--rfr-graph-view-node-padding-y', fallback: '0.3125rem', description: 'Room above and below in a node' },
    nodeFontSize: { variable: '--rfr-graph-view-node-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the text in a node' },
    nodeFontWeight: { variable: '--rfr-graph-view-node-font-weight', fallback: '500', description: 'Weight of that text' },
    nodeShadow: { variable: '--rfr-graph-view-node-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a node' },
    masteredBg: { variable: '--rfr-graph-view-node-mastered-bg', fallback: 'hsl(var(--primary))', description: 'Node that is mastered' },
    masteredFg: { variable: '--rfr-graph-view-node-mastered-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Its text' },
    masteredBorder: { variable: '--rfr-graph-view-node-mastered-border', fallback: 'hsl(var(--primary))', description: 'Its line' },
    inProgressBg: { variable: '--rfr-graph-view-node-in-progress-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Node that is in progress' },
    inProgressFg: { variable: '--rfr-graph-view-node-in-progress-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'Its text' },
    inProgressBorder: { variable: '--rfr-graph-view-node-in-progress-border', fallback: 'hsl(var(--primary)/0.4)', description: 'Its line' },
    notStartedBg: { variable: '--rfr-graph-view-node-not-started-bg', fallback: 'hsl(var(--muted))', description: 'Node that is not started' },
    notStartedFg: { variable: '--rfr-graph-view-node-not-started-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Its text' },
    notStartedBorder: { variable: '--rfr-graph-view-node-not-started-border', fallback: 'hsl(var(--muted-foreground)/0.4)', description: 'Its line' },
    highlightBg: { variable: '--rfr-graph-view-node-highlight-bg', fallback: 'hsl(var(--card))', description: 'Node to look at' },
    highlightFg: { variable: '--rfr-graph-view-node-highlight-fg', fallback: 'hsl(var(--card-foreground))', description: 'Its text' },
    highlightBorder: { variable: '--rfr-graph-view-node-highlight-border', fallback: 'hsl(var(--primary))', description: 'Its line' },
    highlightShadow: { variable: '--rfr-graph-view-node-highlight-shadow', fallback: '0 0 0 3px hsl(var(--primary)/0.2)', description: 'Glow around it' },
    legendBg: { variable: '--rfr-graph-view-legend-bg', fallback: 'hsl(var(--card))', description: 'Panel of the legend' },
    legendFg: { variable: '--rfr-graph-view-legend-fg', fallback: 'hsl(var(--card-foreground))', description: 'Names of the states' },
    legendBorder: { variable: '--rfr-graph-view-legend-border', fallback: 'hsl(var(--border))', description: 'Line around the legend' },
    legendRadius: { variable: '--rfr-graph-view-legend-radius', fallback: 'var(--radius)', description: 'Corners of the legend' },
    legendShadow: { variable: '--rfr-graph-view-legend-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the legend' },
    legendFontSize: { variable: '--rfr-graph-view-legend-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of the text in the legend' },
    legendCountFg: { variable: '--rfr-graph-view-legend-count-fg', fallback: 'hsl(var(--muted-foreground))', description: 'How many nodes are in a state' },
  },
} satisfies TokenContract

/** Outer wrapper for the graph canvas area. */
export const graphViewVariants = cva({
  base: [
    'relative flex w-full overflow-hidden bg-[var(--rfr-graph-view-bg,hsl(var(--background)))]',
    'rounded-[var(--rfr-graph-view-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-graph-view-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-graph-view-border,hsl(var(--border)))]',
  ].join(' '),
  variants: {},
  defaultVariants: {},
})

/**
 * The height of a graph nobody gave one, for a wrapper whose content is a
 * canvas and has no height of its own. Any height set by class or style wins.
 */
export const graphViewHeightClass = '[:where(&)]:h-[var(--rfr-graph-view-height,20rem)]'

/** The canvas in the wrapper. It fills it, however the wrapper got its height. */
export const graphCanvasClass =
  'min-w-0 flex-1 [--rfr-infinite-canvas-bg:var(--rfr-graph-view-bg,hsl(var(--background)))]'

/** A graph drawn at its own size, which scrolls where there is less room. */
export const graphScrollClass = [
  'min-w-0 flex-1 overflow-auto outline-none',
  'focus-visible:[outline:var(--rfr-graph-view-ring-width,2px)_solid_var(--rfr-graph-view-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ')

/**
 * Node chip: a concept, centred on its place and coloured by mastery state.
 *
 * - mastered      → filled in the primary colour
 * - in-progress   → a soft tint of it, with a line
 * - not-started   → muted
 * - highlight     → a primary line with a glow
 */
export const graphNodeVariants = cva({
  base: [
    'absolute inline-flex items-center justify-center -translate-x-1/2 -translate-y-1/2 select-none',
    'px-[var(--rfr-graph-view-node-padding-x,0.625rem)] py-[var(--rfr-graph-view-node-padding-y,0.3125rem)]',
    'rounded-[var(--rfr-graph-view-node-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-graph-view-border-width,max(1px,var(--border-width,1px)))] border-solid',
    'text-[length:var(--rfr-graph-view-node-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-graph-view-node-font-weight,500)] leading-4',
  ].join(' '),
  variants: {
    state: {
      mastered: [
        'bg-[var(--rfr-graph-view-node-mastered-bg,hsl(var(--primary)))] text-[color:var(--rfr-graph-view-node-mastered-fg,hsl(var(--primary-foreground)))]',
        'border-[color:var(--rfr-graph-view-node-mastered-border,hsl(var(--primary)))] [box-shadow:var(--rfr-graph-view-node-shadow,var(--shadow-sm))]',
      ].join(' '),
      'in-progress': [
        'bg-[var(--rfr-graph-view-node-in-progress-bg,hsl(var(--primary-soft,var(--accent))))] text-[color:var(--rfr-graph-view-node-in-progress-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))]',
        'border-[color:var(--rfr-graph-view-node-in-progress-border,hsl(var(--primary)/0.4))] [box-shadow:var(--rfr-graph-view-node-shadow,var(--shadow-sm))]',
      ].join(' '),
      'not-started': [
        'bg-[var(--rfr-graph-view-node-not-started-bg,hsl(var(--muted)))] text-[color:var(--rfr-graph-view-node-not-started-fg,hsl(var(--muted-foreground)))]',
        'border-[color:var(--rfr-graph-view-node-not-started-border,hsl(var(--muted-foreground)/0.4))] [box-shadow:var(--rfr-graph-view-node-shadow,var(--shadow-sm))]',
      ].join(' '),
      highlight: [
        'bg-[var(--rfr-graph-view-node-highlight-bg,hsl(var(--card)))] text-[color:var(--rfr-graph-view-node-highlight-fg,hsl(var(--card-foreground)))]',
        'border-[color:var(--rfr-graph-view-node-highlight-border,hsl(var(--primary)))] [box-shadow:var(--rfr-graph-view-node-highlight-shadow,0_0_0_3px_hsl(var(--primary)/0.2))]',
      ].join(' '),
    },
    interactive: {
      // Hover is a veil in the colour of the text: it shows on every state,
      // and the lines behind the node still do not shine through.
      true: [
        'cursor-pointer after:pointer-events-none after:absolute after:inset-0 after:rounded-[inherit] after:bg-current after:opacity-0',
        'hover:after:opacity-[0.08] active:after:opacity-[0.16]',
        'after:transition-opacity after:duration-[var(--rfr-graph-view-duration,var(--transition-duration,150ms))] motion-reduce:after:transition-none',
        'outline-none focus-visible:[outline:var(--rfr-graph-view-ring-width,2px)_solid_var(--rfr-graph-view-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    state: 'not-started',
    interactive: 'false',
  },
})

/** Label text rendered inside each node chip (already embedded in the chip). */
export const graphNodeLabelClass = 'pointer-events-none whitespace-nowrap'

/** SVG edge line/path classes. */
export const graphEdgeClass =
  'fill-none [stroke:var(--rfr-graph-view-edge-fg,hsl(var(--muted-foreground)/0.5))] [stroke-width:var(--rfr-graph-view-edge-width,1.5px)] [stroke-linejoin:round]'

/** The panel of the legend, clear of the zoom buttons in the other corner. */
export const graphLegendClass = [
  'absolute bottom-3 start-3 z-10 flex max-w-[calc(100%-9rem)] [@media(pointer:coarse)]:max-w-[calc(100%-11.75rem)] flex-wrap gap-x-4 gap-y-1.5 px-3 py-2',
  'rounded-[var(--rfr-graph-view-legend-radius,var(--radius))] border-[length:var(--rfr-graph-view-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-graph-view-legend-border,hsl(var(--border)))]',
  'bg-[var(--rfr-graph-view-legend-bg,hsl(var(--card)))] [box-shadow:var(--rfr-graph-view-legend-shadow,var(--shadow-sm))]',
].join(' ')

/** One state in the legend: a swatch in the colours of its nodes, and its name. */
export const graphLegendChipVariants = cva({
  base: [
    'inline-flex items-center gap-1.5 whitespace-nowrap leading-4',
    'text-[length:var(--rfr-graph-view-legend-font-size,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-graph-view-legend-fg,hsl(var(--card-foreground)))]',
    'before:h-2.5 before:w-2.5 before:shrink-0 before:rounded-full before:border-[length:var(--rfr-graph-view-border-width,max(1px,var(--border-width,1px)))] before:border-solid',
  ].join(' '),
  variants: {
    state: {
      mastered:
        'before:bg-[var(--rfr-graph-view-node-mastered-bg,hsl(var(--primary)))] before:border-[color:var(--rfr-graph-view-node-mastered-border,hsl(var(--primary)))]',
      'in-progress':
        'before:bg-[var(--rfr-graph-view-node-in-progress-bg,hsl(var(--primary-soft,var(--accent))))] before:border-[color:var(--rfr-graph-view-node-in-progress-border,hsl(var(--primary)/0.4))]',
      'not-started':
        'before:bg-[var(--rfr-graph-view-node-not-started-bg,hsl(var(--muted)))] before:border-[color:var(--rfr-graph-view-node-not-started-border,hsl(var(--muted-foreground)/0.4))]',
      highlight:
        'before:bg-[var(--rfr-graph-view-node-highlight-bg,hsl(var(--card)))] before:border-[color:var(--rfr-graph-view-node-highlight-border,hsl(var(--primary)))]',
    },
  },
  defaultVariants: {
    state: 'not-started',
  },
})

/** How many nodes are in a state. */
export const graphLegendCountClass =
  'tabular-nums text-[color:var(--rfr-graph-view-legend-count-fg,hsl(var(--muted-foreground)))]'
