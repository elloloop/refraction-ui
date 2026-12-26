import { Terminal } from '@refraction-ui/react-terminal'

/** What the components page shows for Logger. */
export default function Preview() {
  return (
    <div className="w-full max-w-72">
      <Terminal
        maxHeight="none"
        tabIndex={-1}
        aria-label="Example log"
        lines={[
          { kind: 'info', text: 'info  app started' },
          { kind: 'stdout', text: 'debug 214 stations' },
          { kind: 'stderr', text: 'error upload failed' },
          { kind: 'success', text: 'span  load 312 ms ok' },
        ]}
      />
    </div>
  )
}
