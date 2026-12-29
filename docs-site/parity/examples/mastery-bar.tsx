import * as React from 'react'
import { MasteryBar } from '@refraction-ui/react-mastery-bar'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  labelled: () => (
    <div className={column}>
      <MasteryBar value={72} leadingLabel="Fractions" label="72%" />
      <MasteryBar value={35} leadingLabel="Decimals" />
      <MasteryBar value={90} label="Nearly there" />
      <MasteryBar value={50} />
      <MasteryBar value={48} leadingLabel="Geometry" label="48%" muted />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <MasteryBar value={60} size="sm" leadingLabel="Small" label="60%" />
      <MasteryBar value={60} leadingLabel="Medium" label="60%" />
      <MasteryBar value={60} size="lg" leadingLabel="Large" label="60%" />
    </div>
  ),
  edges: () => (
    <div className={column}>
      <MasteryBar value={0} leadingLabel="Not begun" label="0%" />
      <MasteryBar value={1} leadingLabel="Just begun" label="1%" />
      <MasteryBar value={100} leadingLabel="Mastered" label="100%" />
      <MasteryBar value={150} leadingLabel="Past the end" />
      <MasteryBar value={-5} leadingLabel="Before the start" />
      <MasteryBar value={33.33} leadingLabel="A third" label="33%" />
    </div>
  ),
  long: () => (
    <div className={column}>
      <MasteryBar value={40} leadingLabel="Adding and subtracting fractions whose denominators are not the same" label="4 of 10" />
      <MasteryBar value={40} leadingLabel="Ratios" label="4 of 10 lessons, the next one on Tuesday morning" />
      <MasteryBar value={40} leadingLabel="Adding and subtracting fractions whose denominators are not the same" label="4 of 10 lessons, the next one on Tuesday morning" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <MasteryBar value={72} leadingLabel="Fractions" label="72%" />
      <MasteryBar value={25} label="Just begun" />
    </div>
  ),
}
export default examples
