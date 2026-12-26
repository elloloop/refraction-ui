import { StepCard } from '@refraction-ui/react-step-card'

/** What the components page shows for StepCard. */
export default function Preview() {
  return (
    <div className="w-full max-w-[17rem] space-y-2.5">
      <StepCard title="Microphone" reason="So people can hear you." status="granted" expanded={false} />
      <StepCard title="Screen" reason="So you can share it." status="needed" expanded={false} />
    </div>
  )
}
