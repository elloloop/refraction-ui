import * as React from 'react'
import { InstallPrompt } from '@refraction-ui/react-install-prompt'
import type { Examples } from '../main'

type Props = React.ComponentProps<typeof InstallPrompt>

// A browser offers to install only a real app, so the offer is made here.
const Example = (props: Props) => {
  React.useState(() => localStorage.removeItem(props.storageKey ?? 'rfr-install-dismissed'))
  React.useEffect(() => {
    window.dispatchEvent(Object.assign(new Event('beforeinstallprompt'), { prompt() {} }))
  }, [])
  return <InstallPrompt delay={0} {...props} />
}

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <Example />
}

const examples: Examples = {
  default: () => <Example />,
  long: () => (
    <Example message="Install Ada Lovelace's notebook to keep reading your notes and drafts while you are away from any network." />
  ),
  words: () => <Example message="Add it to your home screen." installLabel="Add to home screen" dismissLabel="Not now" />,
  rtl: () => <Rtl />,
}
export default examples
