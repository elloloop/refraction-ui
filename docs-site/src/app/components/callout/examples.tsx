'use client'

import { Button } from '@refraction-ui/react-button'
import {
  Callout,
  CalloutIcon,
  CalloutContent,
  CalloutTitle,
  CalloutDescription,
  CalloutAction,
} from '@refraction-ui/react-callout'

interface CalloutExamplesProps {
  section: 'variants' | 'composition' | 'action'
}

function CalendarIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="3" y="5" width="18" height="16" rx="2" />
      <path d="M3 10h18M8 3v4M16 3v4" />
    </svg>
  )
}

export function CalloutExamples({ section }: CalloutExamplesProps) {
  if (section === 'variants') {
    return (
      <div className="rounded-lg border border-border bg-card p-6 sm:p-8">
        <div className="flex flex-col gap-3">
          <Callout variant="default">A neutral note to draw attention to supporting information.</Callout>
          <Callout variant="info">Heads up — this feature is in beta and behavior may change.</Callout>
          <Callout variant="success">Your changes were saved successfully.</Callout>
          <Callout variant="warning">This action will overwrite your existing configuration.</Callout>
          <Callout variant="destructive">Deleting this project is permanent and cannot be undone.</Callout>
        </div>
      </div>
    )
  }

  if (section === 'action') {
    return (
      <div className="rounded-lg border border-border bg-card p-6 sm:p-8">
        <div className="flex flex-col gap-3">
          <Callout variant="warning">
            <CalloutContent>
              <CalloutTitle>Your trial ends in 3 days</CalloutTitle>
              <CalloutDescription>Choose a plan to keep your projects.</CalloutDescription>
            </CalloutContent>
            <CalloutAction>
              <Button size="sm">Choose a plan</Button>
            </CalloutAction>
          </Callout>
          <Callout variant="success">
            <CalloutContent>The project was archived.</CalloutContent>
            <CalloutAction>
              <Button size="sm" variant="outline">Undo</Button>
            </CalloutAction>
          </Callout>
        </div>
      </div>
    )
  }

  // composition — an icon of its own, a title and a description
  return (
    <div className="rounded-lg border border-border bg-card p-6 sm:p-8">
      <Callout variant="info">
        <CalloutIcon>
          <CalendarIcon />
        </CalloutIcon>
        <CalloutContent>
          <CalloutTitle>Scheduled maintenance</CalloutTitle>
          <CalloutDescription>
            The dashboard will be unavailable on Sunday from 02:00 to 04:00 UTC while we
            upgrade our infrastructure.
          </CalloutDescription>
        </CalloutContent>
      </Callout>
    </div>
  )
}
