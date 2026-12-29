import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { FeedbackDialog } from '@refraction-ui/react-feedback-dialog'
import type { Examples } from '../main'

type Props = Omit<React.ComponentProps<typeof FeedbackDialog>, 'children'>

const Example = (props: Props) => (
  <FeedbackDialog {...props}>
    <Button variant="outline">Give feedback</Button>
  </FeedbackDialog>
)

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <Example />
}

const examples: Examples = {
  default: () => <Example />,
  described: () => (
    <Example
      labels={{
        title: 'Tell us what went wrong while you were exporting your workspace',
        description: 'Ada Lovelace and her team read every message that is sent from this page.',
        commentPlaceholder: 'What did you expect to happen?',
        emailPlaceholder: 'Where can we reach you?',
        cancel: 'Not now',
        submit: 'Send feedback',
      }}
    />
  ),
  video: () => <Example type="video" />,
  failing: () => (
    <Example
      onSubmit={async () => {
        throw new Error('offline')
      }}
    />
  ),
  sending: () => <Example onSubmit={() => new Promise<void>(() => {})} />,
  rtl: () => <Rtl />,
}
export default examples
