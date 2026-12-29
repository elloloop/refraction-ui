import { NumberedSteps } from '@refraction-ui/react-numbered-steps'
import type { Examples } from '../main'

const steps = [
  { title: 'Create a project', body: 'Give it a name and choose who may see it.' },
  { title: 'Invite the team', body: 'Send a link to the people you work with.' },
  { title: 'Ship it', body: 'Publish when the checks have passed.' },
]

const examples: Examples = {
  three: () => <NumberedSteps items={steps} />,
  two: () => <NumberedSteps items={steps.slice(0, 2)} />,
  five: () => (
    <NumberedSteps
      items={[
        ...steps,
        { title: 'Watch', body: 'Read the reports.' },
        { title: 'Improve', body: 'Change what did not work and begin again.' },
      ]}
    />
  ),
  long: () => (
    <NumberedSteps
      items={[
        {
          title: 'A very long title of a step that has to wrap over more than one line of its card',
          body: 'A long description that goes on and on, so that the card grows tall and its neighbours have to decide how tall they are going to be beside it.',
        },
        { title: 'Short', body: 'One line.' },
        { title: 'Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious', body: 'A word without a break.' },
      ]}
    />
  ),
  columns: () => <NumberedSteps columns={2} items={[...steps, { title: 'Watch', body: 'Read the reports.' }]} />,
  empty: () => <NumberedSteps items={[]} />,
  rtl: () => (
    <div dir="rtl">
      <NumberedSteps items={steps} />
    </div>
  ),
}
export default examples
