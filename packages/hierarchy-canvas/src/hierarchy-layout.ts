export type HierarchyOrientation = 'vertical' | 'horizontal';
export interface HierarchyItem {
  id: string;
  parentId?: string;
}
export interface HierarchyPosition {
  id: string;
  x: number;
  y: number;
}
export interface HierarchyEdge {
  from: string;
  to: string;
  path: string;
}
export interface HierarchyGeometry {
  width: number;
  height: number;
  siblingGap: number;
  levelGap: number;
  padding: number;
  /** How round the corners of the lines are; 0 makes them sharp. */
  cornerRadius?: number;
}
export const HIERARCHY_GEOMETRY: HierarchyGeometry = {
  width: 248,
  height: 164,
  siblingGap: 24,
  levelGap: 64,
  padding: 24,
  cornerRadius: 8,
};

function indexHierarchy(items: HierarchyItem[]) {
  const byId = new Map(items.map((item) => [item.id, item]));
  if (items.some((item) => !item.id)) throw new Error('Hierarchy IDs must not be empty');
  if (byId.size !== items.length) throw new Error('Hierarchy IDs must be unique');
  const children = new Map<string, HierarchyItem[]>();
  for (const item of items) {
    if (item.parentId && !byId.has(item.parentId)) throw new Error('Hierarchy parent is missing');
    const list = children.get(item.parentId ?? '') ?? [];
    list.push(item);
    children.set(item.parentId ?? '', list);
  }
  return children;
}

/** A forest of stable IDs; invalid parent references and cycles are rejected. */
export function hierarchyLayout(
  items: HierarchyItem[],
  orientation: HierarchyOrientation,
  overrides?: Partial<HierarchyGeometry>,
) {
  const geometry = { ...HIERARCHY_GEOMETRY, ...overrides };
  validateGeometry(geometry);
  const { width, height, siblingGap, levelGap, padding } = geometry;
  const children = indexHierarchy(items);
  const positions: HierarchyPosition[] = [];
  const levels = new Map<string, number>();
  let leaf = 0;
  const crossStep = (orientation === 'vertical' ? width : height) + siblingGap;
  const levelStep = (orientation === 'vertical' ? height : width) + levelGap;
  const place = (item: HierarchyItem, depth: number): number => {
    if (levels.has(item.id)) throw new Error('Hierarchy contains a cycle');
    levels.set(item.id, depth + 1);
    const reports = children.get(item.id) ?? [];
    const centers = reports.map((child) => place(child, depth + 1));
    const cross = centers.length
      ? (centers[0] + centers[centers.length - 1]) / 2
      : leaf++ * crossStep;
    positions.push({
      id: item.id,
      x: padding + (orientation === 'vertical' ? cross : depth * levelStep),
      y: padding + (orientation === 'vertical' ? depth * levelStep : cross),
    });
    return cross;
  };
  for (const root of children.get('') ?? []) place(root, 0);
  if (levels.size !== items.length) throw new Error('Hierarchy contains a cycle');
  const coordinates = new Map(positions.map((position) => [position.id, position]));
  const edges = hierarchyEdges(items, coordinates, orientation, geometry);
  return {
    geometry,
    positions: coordinates,
    /** How far down each card is, 1 at the top. */
    levels,
    edges,
    width: Math.max(0, ...positions.map((position) => position.x + width)) + padding,
    height: Math.max(0, ...positions.map((position) => position.y + height)) + padding,
  };
}

function hierarchyEdges(
  items: HierarchyItem[],
  coordinates: Map<string, HierarchyPosition>,
  orientation: HierarchyOrientation,
  geometry: HierarchyGeometry,
) {
  const { width, height, levelGap, cornerRadius = 0 } = geometry;
  const edges: HierarchyEdge[] = [];
  for (const item of items) {
    const parent = coordinates.get(item.parentId ?? '');
    const child = coordinates.get(item.id);
    if (!parent || !child) continue;
    const path =
      orientation === 'vertical'
        ? elbow(
            parent.y + height,
            parent.x + width / 2,
            child.y,
            child.x + width / 2,
            levelGap / 2,
            cornerRadius,
            (along, across) => `${across} ${along}`,
          )
        : elbow(
            parent.x + width,
            parent.y + height / 2,
            child.x,
            child.y + height / 2,
            levelGap / 2,
            cornerRadius,
            (along, across) => `${along} ${across}`,
          );
    edges.push({ from: parent.id, to: child.id, path });
  }
  return edges;
}

/**
 * A line that leaves a card, turns `turn` px further on, and turns back towards
 * the next card. `along` is the way the levels follow each other.
 */
function elbow(
  fromAlong: number,
  fromAcross: number,
  toAlong: number,
  toAcross: number,
  turn: number,
  cornerRadius: number,
  at: (along: number, across: number) => string,
) {
  const start = `M ${at(fromAlong, fromAcross)}`;
  const end = `L ${at(toAlong, toAcross)}`;
  const shift = toAcross - fromAcross;
  if (shift === 0) return `${start} ${end}`;
  const middle = fromAlong + turn;
  const radius = Math.min(cornerRadius, turn, Math.abs(shift) / 2);
  const side = Math.sign(shift) * radius;
  return [
    start,
    `L ${at(middle - radius, fromAcross)}`,
    `Q ${at(middle, fromAcross)} ${at(middle, fromAcross + side)}`,
    `L ${at(middle, toAcross - side)}`,
    `Q ${at(middle, toAcross)} ${at(middle + radius, toAcross)}`,
    end,
  ].join(' ');
}

function validateGeometry(geometry: HierarchyGeometry) {
  if (
    Object.values(geometry).some((value) => !Number.isFinite(value) || value < 0) ||
    !geometry.width ||
    !geometry.height
  ) {
    throw new Error('Hierarchy dimensions must be positive and gaps nonnegative');
  }
}
