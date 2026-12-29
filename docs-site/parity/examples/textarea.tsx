import { Textarea } from '@refraction-ui/react-textarea'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'
const long =
  'A note that is much longer than one line of this field, so that it wraps onto the lines below, and then goes on for a while longer so that the field has to grow with it.'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Textarea aria-label="Empty" placeholder="Write your message" />
      <Textarea aria-label="Filled" defaultValue={'Dear Grace,\nThe notes are ready.'} />
      <Textarea aria-label="Long" defaultValue={long} />
      <Textarea aria-label="Invalid" aria-invalid defaultValue="Too short" />
      <Textarea aria-label="Read-only" readOnly defaultValue="Read-only value" />
      <Textarea aria-label="Disabled" disabled defaultValue="Disabled value" />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Textarea size="sm" aria-label="Small" defaultValue="Small" />
      <Textarea aria-label="Default" defaultValue="Default" />
      <Textarea size="lg" aria-label="Large" defaultValue="Large" />
    </div>
  ),
  rows: () => (
    <div className={column}>
      <Textarea aria-label="Four rows" rows={4} placeholder="Four rows at least" />
      <Textarea aria-label="Grows" maxRows={4} placeholder="Grows to four rows" />
      <Textarea aria-label="Capped" maxRows={3} defaultValue={'one\ntwo\nthree\nfour\nfive'} />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Textarea aria-label="Empty" placeholder="Write your message" />
      <Textarea aria-label="Long" defaultValue={long} />
    </div>
  ),
}
export default examples
