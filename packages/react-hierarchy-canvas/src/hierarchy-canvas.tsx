'use client';
import { useState, forwardRef, useEffect, useMemo, useRef, type HTMLAttributes, type ReactNode, type RefObject } from 'react';
import {
  hierarchyCanvasClass,
  hierarchyLayout,
  hierarchyLineClass,
  hierarchyLinesClass,
  hierarchyTreeClass,
  type HierarchyGeometry,
  type HierarchyItem,
  type HierarchyOrientation,
} from '@refraction-ui/hierarchy-canvas';

export interface HierarchyCanvasProps extends Omit<HTMLAttributes<HTMLDivElement>, 'children'> {
  items: HierarchyItem[];
  /** The way the levels follow each other: downwards, or from the start of a line to its end. */
  orientation?: HierarchyOrientation;
  /** Magnifies the whole tree. */
  scale?: number;
  geometry?: Partial<HierarchyGeometry>;
  renderItem: (id: string) => ReactNode;
  /** What a screen reader says after a card, from its level, 1 at the top. */
  levelLabel?: (level: number) => string;
}

const level = (number: number) => `Level ${number}`;

/** Whether the element has something to scroll to. Only then is it a tab stop. Before it is measured, as on a server, it counts as one. */
function useScrolls(ref: RefObject<HTMLElement | null>): boolean {
  const [scrolls, setScrolls] = useState(true);
  useEffect(() => {
    const element = ref.current;
    if (!element) return;
    const read = () =>
      setScrolls(element.scrollWidth > element.clientWidth || element.scrollHeight > element.clientHeight);
    read();
    if (typeof ResizeObserver === 'undefined') return;
    const observer = new ResizeObserver(read);
    observer.observe(element);
    return () => observer.disconnect();
  });
  return scrolls;
}

/**
 * Cards arranged as a tree, joined by lines, in a view that scrolls both ways.
 * While it has something to scroll to it is a tab stop, so that the arrow keys
 * scroll it; give it a `role` and an
 * `aria-label`, or `tabIndex={-1}` when something inside moves the focus.
 */
export const HierarchyCanvas = forwardRef<HTMLDivElement, HierarchyCanvasProps>(
  function HierarchyCanvas(
    {
      items,
      orientation = 'vertical',
      scale = 1,
      geometry,
      renderItem,
      levelLabel = level,
      className = '',
      ...props
    },
    forwardedRef,
  ) {
    const viewport = useRef<HTMLDivElement | null>(null);
    const scrolls = useScrolls(viewport);
    const anchors = useRef(new Map<string, HTMLDivElement>());
    const layout = useMemo(
      () => hierarchyLayout(items, orientation, geometry),
      [items, orientation, geometry],
    );
    const rootId = items.find((item) => !item.parentId)?.id;
    const signature = JSON.stringify(items.map((item) => [item.id, item.parentId]));
    useEffect(() => {
      const panel = viewport.current;
      const anchor = rootId ? anchors.current.get(rootId) : undefined;
      if (!panel || !anchor) return;
      const active = document.activeElement;
      if (active instanceof HTMLElement && panel.contains(active)) {
        const card = active.closest('[data-hierarchy-node]');
        (card ?? active).scrollIntoView({ block: 'nearest', inline: 'nearest' });
        return;
      }
      const bounds = panel.getBoundingClientRect();
      const node = anchor.getBoundingClientRect();
      panel.scrollLeft =
        orientation === 'vertical'
          ? panel.scrollLeft + node.left + node.width / 2 - bounds.left - bounds.width / 2
          : 0;
      panel.scrollTop =
        orientation === 'horizontal'
          ? panel.scrollTop + node.top + node.height / 2 - bounds.top - bounds.height / 2
          : 0;
    }, [rootId, signature, orientation, scale, layout.width, layout.height]);
    if (!Number.isFinite(scale) || scale <= 0) throw new Error('Hierarchy scale must be positive');
    const { width, height } = layout.geometry;
    return (
      <div
        tabIndex={scrolls ? 0 : undefined}
        {...props}
        ref={(element) => {
          viewport.current = element;
          if (typeof forwardedRef === 'function') forwardedRef(element);
          else if (forwardedRef) forwardedRef.current = element;
        }}
        className={`${hierarchyCanvasClass} ${className}`.trimEnd()}
      >
        <div
          style={{
            position: 'relative',
            width: layout.width * scale,
            height: layout.height * scale,
            minWidth: '100%',
            minHeight: '100%',
          }}
        >
          <div
            className={hierarchyTreeClass}
            style={{
              width: layout.width,
              height: layout.height,
              insetInlineStart: `max(0px, calc((100% - ${layout.width * scale}px) / 2))`,
              top:
                orientation === 'horizontal'
                  ? `max(0px, calc((100% - ${layout.height * scale}px) / 2))`
                  : 0,
              transform: `scale(${scale})`,
            }}
          >
            <svg
              aria-hidden="true"
              width={layout.width}
              height={layout.height}
              className={hierarchyLinesClass}
            >
              {layout.edges.map((edge) => (
                <path key={edge.to} d={edge.path} className={hierarchyLineClass} />
              ))}
            </svg>
            {items.map(({ id }) => {
              const point = layout.positions.get(id);
              if (!point) return null;
              return (
                <div
                  key={id}
                  ref={(element) => {
                    if (element) anchors.current.set(id, element);
                    else anchors.current.delete(id);
                  }}
                  data-hierarchy-node={id}
                  style={{ position: 'absolute', insetInlineStart: point.x, top: point.y, width, height }}
                >
                  {renderItem(id)}
                  <span className="sr-only">{levelLabel(layout.levels.get(id) ?? 1)}</span>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    );
  },
);
