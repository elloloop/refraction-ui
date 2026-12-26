import type * as React from 'react'
import { NumberedSteps } from '@refraction-ui/react-numbered-steps'
import { NumberedStepsExamples } from './examples'

const meta = { title: 'Marketing/NumberedSteps' }
export default meta

export const FourSteps = {
  render: () => <NumberedStepsExamples section="four-steps" />,
}
export const ThreeSteps = {
  render: () => <NumberedStepsExamples section="three-steps" />,
}
export const CustomColumns = {
  render: () => <NumberedStepsExamples section="custom-columns" />,
}

const STEPS = [
  { title: 'Invite the team', body: 'Send a link, or add people by email.' },
  { title: 'Import your work', body: 'Bring boards, files and comments across.' },
  { title: 'Agree on a rhythm', body: 'Pick the day on which the week is planned.' },
  { title: 'Share the first plan', body: 'Everyone sees what comes next.' },
  { title: 'Look back', body: 'See what went well, and what to change.' },
  { title: 'Repeat', body: 'The next week starts from this one.' },
]

/** Every number of columns, one step, uneven and long text, and places too narrow for the columns asked for. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <NumberedSteps items={STEPS.slice(0, 5)} />
      <NumberedSteps items={STEPS.slice(0, 4)} />
      <NumberedSteps items={STEPS} columns={3} />
      <NumberedSteps items={STEPS.slice(0, 1)} />
      <div className="grid grid-cols-[29rem_18rem] gap-8">
        <NumberedSteps
          items={[
            { title: 'Choose who can see the calendar, and who can change what is in it', body: 'You can give one person the right to answer for you while you are away, and take it back on the day you return.' },
            { title: 'Rindfleischetikettierungsüberwachungsaufgabenübertragung', body: 'A single long word breaks.' },
            { title: 'Done', body: '' },
          ]}
        />
        <NumberedSteps items={STEPS.slice(0, 3)} />
      </div>
    </div>
  ),
}

/** A brand's own steps, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-numbered-steps-bg': 'transparent',
        '--rfr-numbered-steps-border': 'transparent',
        '--rfr-numbered-steps-padding': '0px',
        '--rfr-numbered-steps-gap': '2.5rem',
        '--rfr-numbered-steps-ordinal-font-family': 'Georgia, serif',
        '--rfr-numbered-steps-ordinal-font-size': '2rem',
        '--rfr-numbered-steps-ordinal-font-weight': '400',
        '--rfr-numbered-steps-ordinal-fg': 'hsl(var(--muted-foreground))',
        '--rfr-numbered-steps-title-font-size': '1.125rem',
        '--rfr-numbered-steps-title-font-weight': '500',
      } as React.CSSProperties}
    >
      <NumberedSteps items={STEPS.slice(0, 3)} />
    </div>
  ),
}
