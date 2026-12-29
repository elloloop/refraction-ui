import { CardGrid } from '@refraction-ui/react-card-grid'
import { Card, CardDescription, CardTitle } from '@refraction-ui/react-card'
import type { Examples } from '../main'

const people = ['Ada Lovelace', 'Grace Hopper', 'Alan Turing', 'Katherine Johnson', 'Edsger Dijkstra']

const cards = (count: number, long = -1) =>
  people.slice(0, count).map((name, index) => (
    <Card key={name} padding="compact">
      <CardTitle size="sm">{name}</CardTitle>
      <CardDescription>
        {index === long ? 'Wrote the first notes on the engine, at length, with a table of every step it would take.' : 'Writes notes.'}
      </CardDescription>
    </Card>
  ))

const examples: Examples = {
  three: () => <CardGrid>{cards(3)}</CardGrid>,
  two: () => <CardGrid columns={2}>{cards(4)}</CardGrid>,
  uneven: () => <CardGrid>{cards(5, 1)}</CardGrid>,
  four: () => <CardGrid columns={4}>{cards(5)}</CardGrid>,
  one: () => <CardGrid>{cards(1)}</CardGrid>,
  rtl: () => (
    <div dir="rtl">
      <CardGrid>{cards(4, 0)}</CardGrid>
    </div>
  ),
}
export default examples
