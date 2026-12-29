import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { SkipToContent } from '@refraction-ui/react-skip-to-content'
import type { Examples } from '../main'

const Page = ({ label }: { label?: string }) => (
  <div className="flex flex-col items-start gap-4">
    <SkipToContent>{label}</SkipToContent>
    <Button variant="outline">Menu</Button>
    <main id="main-content" tabIndex={-1} className="flex flex-col items-start gap-4">
      <p>Notes on the analytical engine</p>
      <Button variant="outline">Read on</Button>
    </main>
  </div>
)

const examples: Examples = {
  page: () => <Page />,
  'custom-label': () => <Page label="Skip to the notes" />,
  'long-label': () => <Page label="Skip past the whole of the site navigation and go straight to the notes on the analytical engine" />,
  rtl: () => (
    <div dir="rtl">
      <Page label="انتقل إلى المحتوى الرئيسي" />
    </div>
  ),
}

export default examples
