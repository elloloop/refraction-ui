import * as React from 'react'
import { CookieConsent, useCookieConsent } from '@refraction-ui/react-cookie-consent'
import type { Examples } from '../main'

// Nothing is remembered, so every run starts unanswered.
const storage = { get: () => null, set: () => {}, remove: () => {} }

type Props = Omit<React.ComponentProps<typeof CookieConsent>, 'consent'>

const Example = (props: Props) => {
  const consent = useCookieConsent({ storage })
  return <CookieConsent consent={consent} {...props} />
}

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <Example />
}

const examples: Examples = {
  bottom: () => <Example />,
  top: () => <Example position="top" />,
  policy: () => <Example policyUrl="#policy" />,
  words: () => (
    <Example
      title="Before you carry on reading, a word about what we keep on this device"
      description="Ada Lovelace's notebook keeps a few small files in your browser so that you stay signed in, your drafts survive a reload and we can tell which pages are slow. You decide which of them we may use, and you can change your mind later."
      labels={{ customize: 'Choose', rejectAll: 'Only what is needed', acceptAll: 'Accept everything' }}
    />
  ),
  rtl: () => <Rtl />,
}
export default examples
