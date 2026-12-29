import { StepCard } from '@refraction-ui/react-step-card'
import type { Examples } from '../main'
import { Mail } from '../icons'

const nothing = () => {}
const column = 'flex w-80 flex-col gap-3'

const needed = () => (
  <StepCard
    icon={<Mail />}
    title="Email access"
    reason="So that the app can send your notes."
    status="needed"
    instructionsTitle="To allow it"
    instructions={['Open **System Settings**.', 'Turn the app on under **Mail**.']}
    actionLabel="Open settings"
    onAction={nothing}
    troubleshooting={['Restart the app after you turn it on.', 'Ask your administrator if the switch is grey.']}
  />
)

const examples: Examples = {
  needed: () => <div className="w-80">{needed()}</div>,
  statuses: () => (
    <div className={column}>
      {(['notDetermined', 'needed', 'checking', 'granted', 'failed'] as const).map((status) => (
        <StepCard key={status} icon={<Mail />} title="Mail" status={status} expanded={false} />
      ))}
    </div>
  ),
  checking: () => (
    <div className={column}>
      <StepCard
        title="Microphone"
        reason="So that others can hear you."
        status="checking"
        liveHint="Waiting for the change in System Settings…"
        actionLabel="Open settings"
      />
      <StepCard title="Camera" status="failed" statusLabel="Refused" liveHint="Not shown." />
    </div>
  ),
  onetip: () => (
    <div className="w-80">
      <StepCard
        title="Screen recording"
        status="granted"
        troubleshooting={['Quit the app and open it **again**.']}
        troubleshootingTitle="Still stuck?"
      />
    </div>
  ),
  long: () => (
    <div className="w-72">
      <StepCard
        icon={<Mail />}
        title="Access to every mailbox of the analytical engine workshop"
        reason="Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons."
        statusLabel="Waiting for your administrator to say yes"
        instructions={['Open **System Settings**, then **Privacy and Security**, then scroll down until you see the list of apps.']}
        actionLabel="Open the privacy and security settings of this computer"
        onAction={nothing}
      />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="w-80">{needed()}</div>
  ),
}
export default examples
