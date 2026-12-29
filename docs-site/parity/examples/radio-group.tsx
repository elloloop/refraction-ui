import { Field } from '@refraction-ui/react-field'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'
import type { Examples } from '../main'

const column = 'w-80 max-w-full'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <RadioGroup aria-label="Plan" defaultValue="monthly">
        <RadioItem value="monthly" description="Cancel at any time.">Monthly</RadioItem>
        <RadioItem value="yearly" description="Two months free.">Yearly</RadioItem>
        <RadioItem value="once">Once</RadioItem>
      </RadioGroup>
    </div>
  ),
  horizontal: () => (
    <div className={column}>
      <RadioGroup aria-label="Size" orientation="horizontal" defaultValue="Small">
        <RadioItem value="Small">Small</RadioItem>
        <RadioItem value="Medium">Medium</RadioItem>
        <RadioItem value="Large">Large</RadioItem>
        <RadioItem value="Extra large">Extra large</RadioItem>
        <RadioItem value="Huge">Huge</RadioItem>
      </RadioGroup>
    </div>
  ),
  disabled: () => (
    <div className={`${column} flex flex-col gap-8`}>
      <RadioGroup aria-label="Channel" defaultValue="Post" disabled>
        <RadioItem value="Email">Email</RadioItem>
        <RadioItem value="Post" description="Takes a week.">Post</RadioItem>
      </RadioGroup>
      <RadioGroup aria-label="Seat" defaultValue="Aisle">
        <RadioItem value="Aisle">Aisle</RadioItem>
        <RadioItem value="Window" disabled description="All taken.">Window</RadioItem>
      </RadioGroup>
    </div>
  ),
  invalid: () => (
    <div className={column}>
      <Field label="How shall we reach you?" error="Choose one.">
        <RadioGroup>
          <RadioItem value="Letter">Letter</RadioItem>
          <RadioItem value="Telephone">Telephone</RadioItem>
        </RadioGroup>
      </Field>
    </div>
  ),
  long: () => (
    <div className={column}>
      <RadioGroup aria-label="Long" defaultValue="a">
        <RadioItem value="a" description="And a description that also runs on over more than one line of this column.">
          A label that is much longer than the room there is for it in one line of this column
        </RadioItem>
        <RadioItem value="b">Short</RadioItem>
      </RadioGroup>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <RadioGroup aria-label="תוכנית" orientation="horizontal" defaultValue="חודשי">
        <RadioItem value="חודשי">חודשי</RadioItem>
        <RadioItem value="שנתי">שנתי</RadioItem>
        <RadioItem value="פעם אחת">פעם אחת</RadioItem>
      </RadioGroup>
    </div>
  ),
}
export default examples
