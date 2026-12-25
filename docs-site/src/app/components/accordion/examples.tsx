'use client'

import { Accordion, AccordionItem, AccordionTrigger, AccordionContent } from '@refraction-ui/react-accordion'

interface AccordionExamplesProps {
  section: 'single' | 'multiple'
}

const card =
  'flex justify-center rounded-[var(--card-radius,var(--radius))] border border-border bg-card px-6 py-4 text-card-foreground'

export function AccordionExamples({ section }: AccordionExamplesProps) {
  if (section === 'multiple') {
    return (
      <div className={card}>
        <Accordion type="multiple" defaultValue={['email', 'phone']} className="max-w-lg">
          <AccordionItem value="email">
            <AccordionTrigger>Email</AccordionTrigger>
            <AccordionContent>A summary every Monday, and nothing in between.</AccordionContent>
          </AccordionItem>
          <AccordionItem value="phone">
            <AccordionTrigger>Phone</AccordionTrigger>
            <AccordionContent>Mentions and direct messages, from 9 am to 6 pm.</AccordionContent>
          </AccordionItem>
          <AccordionItem value="sms">
            <AccordionTrigger disabled>Text messages</AccordionTrigger>
            <AccordionContent>Part of the Team plan.</AccordionContent>
          </AccordionItem>
        </Accordion>
      </div>
    )
  }

  return (
    <div className={card}>
      <Accordion type="single" collapsible defaultValue="cancel" className="max-w-lg">
        <AccordionItem value="cancel">
          <AccordionTrigger>Can I cancel at any time?</AccordionTrigger>
          <AccordionContent>
            Yes. Your plan stays active until the end of the month you have paid for, and nothing is charged after that.
          </AccordionContent>
        </AccordionItem>
        <AccordionItem value="team">
          <AccordionTrigger>How do I add people to my team?</AccordionTrigger>
          <AccordionContent>
            Open Settings, choose Members and send an invitation. Each person joins with their own account.
          </AccordionContent>
        </AccordionItem>
        <AccordionItem value="data">
          <AccordionTrigger>Where is my data kept?</AccordionTrigger>
          <AccordionContent>
            In the region you choose when you create the workspace. You can export all of it whenever you like.
          </AccordionContent>
        </AccordionItem>
      </Accordion>
    </div>
  )
}
