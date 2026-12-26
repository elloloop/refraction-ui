/** What a brand can set of a hierarchy canvas, on any element around it. */
export const hierarchyCanvasTokens = {
  name: 'hierarchy-canvas',
  tokens: {
    height: { variable: '--rfr-hierarchy-canvas-height', fallback: 'min(68vh,680px)', description: 'Height of a canvas that is given none' },
    minHeight: { variable: '--rfr-hierarchy-canvas-min-height', fallback: '360px', description: 'The least height of such a canvas' },
    ring: { variable: '--rfr-hierarchy-canvas-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring, inside the edge' },
    lineFg: { variable: '--rfr-hierarchy-canvas-line-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Lines between cards' },
    lineOpacity: { variable: '--rfr-hierarchy-canvas-line-opacity', fallback: '0.5', description: 'How strong those lines are, all of them as one: lines of one card lie over each other' },
    lineWidth: { variable: '--rfr-hierarchy-canvas-line-width', fallback: '1.5px', description: 'Width of those lines' },
  },
};

/** The view that scrolls. It has no surface of its own; a class gives it one. */
export const hierarchyCanvasClass = [
  'relative w-full overflow-auto overscroll-contain',
  '[:where(&)]:h-[var(--rfr-hierarchy-canvas-height,min(68vh,680px))] [:where(&)]:min-h-[var(--rfr-hierarchy-canvas-min-height,360px)]',
  'outline-none focus-visible:[outline:2px_solid_var(--rfr-hierarchy-canvas-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ');

/** The tree in the view. Magnified, it keeps the corner where a line of text starts. */
export const hierarchyTreeClass = 'absolute origin-top-left rtl:origin-top-right';

/** The layer of lines behind the cards, turned around with them on a page read from the right. */
export const hierarchyLinesClass =
  'pointer-events-none absolute inset-0 opacity-[var(--rfr-hierarchy-canvas-line-opacity,0.5)] rtl:-scale-x-100';

/** One line. */
export const hierarchyLineClass =
  'fill-none [stroke:var(--rfr-hierarchy-canvas-line-fg,hsl(var(--muted-foreground)))] [stroke-width:var(--rfr-hierarchy-canvas-line-width,1.5px)]';
