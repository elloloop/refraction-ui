import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from '@refraction-ui/react-accordion'

/** What the components page shows for Accordion: three questions, one answered. */
export default function Preview() {
  return (
    <Accordion type="single" collapsible defaultValue="cancel" className="max-w-60">
      <AccordionItem value="cancel">
        <AccordionTrigger className="py-3">Can I cancel?</AccordionTrigger>
        <AccordionContent>Yes, at any time. Nothing is charged after that.</AccordionContent>
      </AccordionItem>
      <AccordionItem value="team">
        <AccordionTrigger className="py-3">Can I add my team?</AccordionTrigger>
        <AccordionContent>Yes, from Settings.</AccordionContent>
      </AccordionItem>
    </Accordion>
  )
}
