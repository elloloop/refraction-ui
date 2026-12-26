import { describe, expect, it } from 'vitest';
import { hierarchyCanvasTokens } from './hierarchy-canvas.styles';
import { hierarchyLayout, HIERARCHY_GEOMETRY } from './hierarchy-layout';
const items = [
  { id: 'root' },
  { id: 'a', parentId: 'root' },
  { id: 'b', parentId: 'root' },
  { id: 'c', parentId: 'a' },
  { id: 'd', parentId: 'a' },
  { id: 'other' },
];
describe('hierarchy layout', () => {
  for (const orientation of ['vertical', 'horizontal'] as const) {
    it(`connects each reporting edge without overlapping cards in ${orientation}`, () => {
      const layout = hierarchyLayout(items, orientation);
      expect(layout.positions.size).toBe(items.length);
      expect(layout.edges.map((edge) => [edge.from, edge.to])).toEqual([
        ['root', 'a'],
        ['root', 'b'],
        ['a', 'c'],
        ['a', 'd'],
      ]);
      const positions = [...layout.positions.values()];
      const { width, height } = HIERARCHY_GEOMETRY;
      for (let a = 0; a < positions.length; a++)
        for (let b = a + 1; b < positions.length; b++) {
          expect(
            Math.abs(positions[a].x - positions[b].x) >= width ||
              Math.abs(positions[a].y - positions[b].y) >= height,
          ).toBe(true);
        }
      const root = layout.positions.get('root');
      const child = layout.positions.get('a');
      if (!root || !child) throw new Error('Missing hierarchy cards');
      expect(orientation === 'vertical' ? child.y > root.y : child.x > root.x).toBe(true);
    });
  }
  it('says how far down each card is', () => {
    const { levels } = hierarchyLayout(items, 'vertical');
    expect(items.map(({ id }) => levels.get(id))).toEqual([1, 2, 2, 3, 3, 1]);
  });
  it('rejects ambiguous IDs, missing parents and disconnected cycles', () => {
    expect(() => hierarchyLayout([{ id: 'a' }, { id: 'a' }], 'vertical')).toThrow('unique');
    expect(() => hierarchyLayout([{ id: 'a', parentId: 'missing' }], 'vertical')).toThrow(
      'missing',
    );
    expect(() =>
      hierarchyLayout(
        [
          { id: 'a', parentId: 'b' },
          { id: 'b', parentId: 'a' },
        ],
        'vertical',
      ),
    ).toThrow('cycle');
  });
  it('supports explicit card geometry and rejects invalid dimensions', () => {
    const geometry = { width: 180, height: 96, levelGap: 30, siblingGap: 10, padding: 12 };
    const layout = hierarchyLayout(
      [{ id: 'root' }, { id: 'child', parentId: 'root' }],
      'horizontal',
      geometry,
    );
    expect(layout.positions.get('child')?.x).toBe(222);
    expect(layout.width).toBe(414);
    expect(layout.height).toBe(120);
    for (const overrides of [{ width: 0 }, { height: -1 }, { padding: -1 }, { siblingGap: NaN }]) {
      expect(() => hierarchyLayout([], 'vertical', overrides)).toThrow('dimensions');
    }
    expect(hierarchyLayout([], 'vertical').positions.size).toBe(0);
  });
  it('rounds the corners of its lines, as far as there is room', () => {
    const edge = (cornerRadius?: number, count = 2) =>
      hierarchyLayout(
        [{ id: 'root' }, ...Array.from({ length: count }, (_, i) => ({ id: `${i}`, parentId: 'root' }))],
        'vertical',
        { width: 100, height: 50, siblingGap: 20, levelGap: 40, padding: 0, cornerRadius },
      ).edges[0].path;
    expect(edge(8)).toBe('M 110 50 L 110 62 Q 110 70 102 70 L 58 70 Q 50 70 50 78 L 50 90');
    expect(edge(500)).toBe('M 110 50 L 110 50 Q 110 70 90 70 L 70 70 Q 50 70 50 90 L 50 90');
    expect(edge(8, 1)).toBe('M 50 50 L 50 90');
    expect(() => edge(-1)).toThrow('dimensions');
  });
  it('names every property of the contract after the component', () => {
    for (const { variable } of Object.values(hierarchyCanvasTokens.tokens)) {
      expect(variable).toMatch(/^--rfr-hierarchy-canvas-/);
    }
  });
});
