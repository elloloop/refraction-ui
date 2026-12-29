import { HierarchyCanvas } from '@refraction-ui/react-hierarchy-canvas'
import type { Examples } from '../main'

const people: Record<string, string> = {
  ada: 'Ada Lovelace',
  grace: 'Grace Hopper',
  alan: 'Alan Turing',
  katherine: 'Katherine Johnson',
  barbara: 'Barbara Liskov',
}
const team = [
  { id: 'ada' },
  { id: 'grace', parentId: 'ada' },
  { id: 'alan', parentId: 'ada' },
  { id: 'katherine', parentId: 'grace' },
  { id: 'barbara', parentId: 'grace' },
]
const small = { width: 140, height: 72, siblingGap: 16, levelGap: 40, padding: 16 }

const card = (id: string) => (
  <div style={{ height: '100%', border: '1px solid hsl(var(--border))', borderRadius: 8, padding: 12, fontSize: 14 }}>{people[id]}</div>
)

const examples: Examples = {
  default: () => <HierarchyCanvas items={team} renderItem={card} aria-label="Team" role="group" />,
  small: () => <HierarchyCanvas items={team} geometry={small} renderItem={card} aria-label="Team" role="group" />,
  horizontal: () => <HierarchyCanvas items={team} orientation="horizontal" geometry={small} renderItem={card} aria-label="Team" role="group" />,
  scaled: () => <HierarchyCanvas items={team} scale={0.6} geometry={small} renderItem={card} aria-label="Team" role="group" />,
  forest: () => <HierarchyCanvas items={[{ id: 'ada' }, { id: 'grace', parentId: 'ada' }, { id: 'alan' }]} geometry={small} renderItem={card} />,
  empty: () => <HierarchyCanvas items={[]} renderItem={card} />,
  rtl: () => (
    <div dir="rtl">
      <HierarchyCanvas items={team} orientation="horizontal" geometry={small} renderItem={card} aria-label="Team" role="group" />
    </div>
  ),
}

export default examples
