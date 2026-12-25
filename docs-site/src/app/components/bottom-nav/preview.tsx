import { BottomNav } from '@refraction-ui/react-bottom-nav'
import { Scenery } from '../scenery'
import { inFrame, tabs } from './examples'

/** What the components page shows for Bottom Nav: the foot of a phone. */
export default function Preview() {
  return (
    <div className="w-full max-w-72 overflow-hidden rounded-b-[1.75rem] rounded-t-[var(--radius)] border border-border bg-background">
      <Scenery wide scene="sea" className="h-20 w-full" />
      <div className="px-4 pb-3 pt-2.5">
        <p className="text-sm font-semibold leading-5 text-foreground">Three days by the water</p>
        <p className="text-xs text-muted-foreground">Written by Noor, 4 minutes</p>
      </div>
      <BottomNav tabs={tabs} currentPath="/" style={inFrame} />
    </div>
  )
}
