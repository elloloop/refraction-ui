import { AudienceFeatureCard } from '@refraction-ui/react-audience-feature-card'
import { Badge } from '@refraction-ui/react-badge'

/** What the components page shows for AudienceFeatureCard. */
export default function Preview() {
  return (
    <div className="w-full max-w-[17.5rem]">
      <AudienceFeatureCard
        kicker="For teams"
        title="Plan together"
        body="One board for everybody, from the first idea to the last check."
        footer={<Badge variant="secondary">Free during beta</Badge>}
      />
    </div>
  )
}
