import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Snackbar } from '@refraction-ui/react-snackbar'
import type { Examples } from '../main'

const Example = ({ message, action }: { message: string; action?: string }) => {
  const [open, setOpen] = React.useState(false)
  const [result, setResult] = React.useState('')
  return (
    <>
      <Button variant="outline" onClick={() => setOpen(true)}>
        Show
      </Button>
      <p>{result}</p>
      <Snackbar
        open={open}
        message={message}
        actionLabel={action}
        onAction={action ? () => {} : undefined}
        onClose={(reason) => {
          setOpen(false)
          setResult(`Closed: ${reason}`)
        }}
      />
    </>
  )
}

const Replaced = () => {
  const [message, setMessage] = React.useState<string | null>(null)
  return (
    <>
      <div style={{ display: 'flex', gap: 8 }}>
        <Button variant="outline" onClick={() => setMessage('First message.')}>
          Show
        </Button>
        <Button variant="outline" onClick={() => setMessage('Second message.')}>
          Show another
        </Button>
      </div>
      <Snackbar open={message !== null} message={message} onClose={() => setMessage(null)} />
    </>
  )
}

const Rtl = () => {
  React.useEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <Example message="Message moved to the archive." action="Undo" />
}

const examples: Examples = {
  plain: () => <Example message="Draft saved." />,
  action: () => <Example message="Message moved to the archive." action="Undo" />,
  long: () => (
    <Example
      message="Ada Lovelace moved the quarterly planning documents and everything linked from them to another workspace."
      action="Undo the move"
    />
  ),
  replaced: () => <Replaced />,
  rtl: () => <Rtl />,
}
export default examples
