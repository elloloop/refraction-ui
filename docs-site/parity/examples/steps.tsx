import * as React from 'react'
import { Step, StepContent, StepDescription, StepIndicator, Steps, StepTitle, StepTrigger } from '@refraction-ui/react-steps'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

type Row = readonly [title: string, description?: string]

const three: Row[] = [
  ['Account', 'Sign in or create an account.'],
  ['Shipping', 'Where the order goes.'],
  ['Payment', 'Look it over and pay.'],
]

const four: Row[] = [['Account'], ['Shipping'], ['Payment'], ['Review']]

const long: Row[] = [
  [
    'Tell us who is going to receive the parcel and where it should be taken',
    'A name, a street, a town and the number to ring when nobody answers the door. All of it can be changed until the parcel leaves.',
  ],
  ['Pay', 'By card.'],
]

const statusAt = (index: number, current: number) =>
  index < current ? 'completed' : index === current ? 'active' : 'upcoming'

function Flow({ rows, start = 1, orientation, press, icons }: {
  rows: Row[]
  start?: number
  orientation?: 'horizontal'
  press?: boolean
  icons?: React.ReactNode[]
}) {
  const [current, setCurrent] = React.useState(start)
  return (
    <Steps orientation={orientation}>
      {rows.map(([title, description], index) => {
        const status = statusAt(index, current)
        return (
          <Step key={title} status={status}>
            <StepIndicator status={status}>{icons ? <span className="size-4">{icons[index]}</span> : index + 1}</StepIndicator>
            <StepContent>
              <StepTitle>{press ? <StepTrigger onClick={() => setCurrent(index)}>{title}</StepTrigger> : title}</StepTitle>
              {description && <StepDescription>{description}</StepDescription>}
            </StepContent>
          </Step>
        )
      })}
    </Steps>
  )
}

const examples: Examples = {
  vertical: () => <Flow rows={three} />,
  horizontal: () => <Flow rows={four} orientation="horizontal" />,
  pressable: () => <Flow rows={three} start={2} orientation="horizontal" press />,
  'pressable-vertical': () => <Flow rows={three} press />,
  icons: () => <Flow rows={three} icons={[<Mail />, <Plus />, <Mail />]} />,
  long: () => <Flow rows={long} start={0} />,
  rtl: () => (
    <div dir="rtl">
      <Flow rows={three} />
    </div>
  ),
}
export default examples
