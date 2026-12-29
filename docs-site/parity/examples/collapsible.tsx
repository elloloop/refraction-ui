import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@refraction-ui/react-collapsible'
import type { Examples } from '../main'

const Section = ({ title, text, open, disabled }: { title: string; text: string; open?: boolean; disabled?: boolean }) => (
  <Collapsible defaultOpen={open} disabled={disabled}>
    <CollapsibleTrigger>{title}</CollapsibleTrigger>
    <CollapsibleContent>{text}</CollapsibleContent>
  </Collapsible>
)

const long =
  'Leave the parcel with a neighbour when nobody is in. The one at number twelve works from home, and the one across the landing is in after four.'

const examples: Examples = {
  closed: () => <Section title="Delivery instructions" text="Leave it with a neighbour." />,
  open: () => <Section title="Shipping address" text="221 Harbour Street, flat 4" open />,
  disabled: () => <Section title="Shipping address" text="221 Harbour Street, flat 4" open disabled />,
  long: () => <Section title="Delivery instructions for the driver who brings the larger parcels in winter" text={long} open />,
  rtl: () => (
    <div dir="rtl">
      <Section title="Shipping address" text="221 Harbour Street, flat 4" open />
    </div>
  ),
}
export default examples
