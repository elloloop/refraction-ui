import { AudienceFeatureCard } from '@refraction-ui/react-audience-feature-card'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const nothing = () => {}

const full = () => (
  <AudienceFeatureCard
    kicker="For teams"
    title="Ship together"
    body="Reviews, comments and history in one place, for everyone on the team."
    footer="Free for up to 5 people"
  />
)

const examples: Examples = {
  full: () => <div className="w-80">{full()}</div>,
  bare: () => (
    <div className="w-80">
      <AudienceFeatureCard title="Just a title" body="And a body." />
    </div>
  ),
  row: () => (
    <CardGrid>
      <AudienceFeatureCard kicker="For students" title="Learn" body="Short lessons." footer="Free" />
      <AudienceFeatureCard
        kicker="For teachers"
        title="Teach"
        body="Build a course from your own notes, set work, and see where each student got stuck."
        footer="From $9 a month"
      />
      <AudienceFeatureCard
        title="Run a school"
        body="Seats and reports."
        footer={<Button variant="outline" size="sm" onClick={nothing}>Read more</Button>}
      />
    </CardGrid>
  ),
  long: () => (
    <div className="w-72">
      <AudienceFeatureCard
        kicker="For organisations with many teams in many places"
        title="Everything the analytical engine workshop needs to work as one"
        body="Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons."
        footer="Prices depend on the number of people, the number of places and how long you sign for."
      />
    </div>
  ),
  natural: () => <AudienceFeatureCard title="No width" body="A card as it comes." />,
  rtl: () => (
    <div dir="rtl" className="w-80">{full()}</div>
  ),
}
export default examples
