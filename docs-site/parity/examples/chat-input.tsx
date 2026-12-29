import * as React from 'react'
import { RefractionComposer } from '@refraction-ui/react-composer'
import type { Examples } from '../main'

function Column({ children }: { children: React.ReactNode }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div>
}

const examples: Examples = {
  states: () => (
    <Column>
      <RefractionComposer placeholder="Message..." maxLines={5} />
      <RefractionComposer defaultValue="The draft is ready." maxLines={5} />
      <RefractionComposer disabled placeholder="Message..." maxLines={5} />
    </Column>
  ),
  long: () => (
    <RefractionComposer defaultValue={'One\nTwo\nThree\nFour\nFive\nSix\nSeven'} maxLines={5} />
  ),
  rtl: () => (
    <div dir="rtl">
      <RefractionComposer dir="rtl" placeholder="اكتب رسالة" maxLines={5} />
    </div>
  ),
}

export default examples
