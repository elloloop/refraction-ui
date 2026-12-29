import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from '@refraction-ui/react-accordion'
import type { Examples } from '../main'

const questions = [
  ['cancel', 'Can I cancel at any time?', 'Yes. Nothing is charged after that.'],
  ['data', 'Where is my data kept?', 'In the region you choose for the workspace.'],
  ['refunds', 'Do you offer refunds?', 'Within thirty days of a payment.'],
] as const

const long = [
  [
    'export',
    'What happens to the letters, drawings and tables of a workspace when its last member leaves it?',
    'They are kept for ninety days. In that time anyone who was a member can ask for a copy of everything, and after it they are deleted for good.',
  ],
  ['short', 'Is there a free plan?', 'Yes.'],
] as const

const Items = ({ items, off }: { items: readonly (readonly [string, string, string])[]; off?: string }) =>
  items.map(([value, title, text]) => (
    <AccordionItem key={value} value={value}>
      <AccordionTrigger disabled={value === off}>{title}</AccordionTrigger>
      <AccordionContent>{text}</AccordionContent>
    </AccordionItem>
  ))

const examples: Examples = {
  basic: () => (
    <Accordion>
      <Items items={questions} />
    </Accordion>
  ),
  multiple: () => (
    <Accordion type="multiple" defaultValue={['cancel', 'data']}>
      <Items items={questions} />
    </Accordion>
  ),
  disabled: () => (
    <Accordion>
      <Items items={questions} off="data" />
    </Accordion>
  ),
  long: () => (
    <Accordion defaultValue="export">
      <Items items={long} />
    </Accordion>
  ),
  rtl: () => (
    <div dir="rtl">
      <Accordion defaultValue="cancel">
        <Items items={questions} />
      </Accordion>
    </div>
  ),
}
export default examples
