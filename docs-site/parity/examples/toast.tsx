import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Toaster, useToast, type ToastOptions } from '@refraction-ui/react-toast'
import type { Examples } from '../main'

type Shown = [string, ToastOptions]

const Example = ({ toasts }: { toasts: Shown[] }) => {
  const { toast } = useToast()
  return (
    <>
      <Button variant="outline" onClick={() => toasts.forEach(([message, options]) => toast(message, options))}>
        Show
      </Button>
      <Toaster />
    </>
  )
}

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return (
    <Example toasts={[['Your changes are on every device.', { variant: 'success', title: 'Saved', action: { label: 'View', onClick: () => {} } }]]} />
  )
}

const examples: Examples = {
  plain: () => <Example toasts={[['Link copied to the clipboard.', {}]]} />,
  success: () => <Example toasts={[['Your changes are on every device.', { variant: 'success', title: 'Saved' }]]} />,
  warning: () => <Example toasts={[['You have 200 MB of storage left.', { variant: 'warning', title: 'Almost full' }]]} />,
  error: () => (
    <Example toasts={[['The file could not be uploaded.', { variant: 'error', title: 'Upload failed', action: { label: 'Try again', onClick: () => {} } }]]} />
  ),
  long: () => (
    <Example
      toasts={[
        [
          'Ada Lovelace moved the quarterly planning documents and everything linked from them to another workspace. People who could open them keep their access.',
          { duration: 0, action: { label: 'Undo the whole move', onClick: () => {} } },
        ],
      ]}
    />
  ),
  stack: () => (
    <Example
      toasts={[
        ['First file uploaded.', { variant: 'success' }],
        ['Second file is large.', { variant: 'warning' }],
        ['Third file was refused.', { variant: 'error' }],
      ]}
    />
  ),
  rtl: () => <Rtl />,
}
export default examples
