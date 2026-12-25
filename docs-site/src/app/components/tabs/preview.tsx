import { Tabs, TabsContent, TabsList, TabsTrigger } from '@refraction-ui/react-tabs'
import { Face, type CastMember } from '../cast'

const figures = [
  { name: 'Visits', value: '1,204', change: '+12%', colour: 'text-category-1-foreground bg-category-1-wash' },
  { name: 'Orders', value: '86', change: '+4%', colour: 'text-category-2-foreground bg-category-2-wash' },
  { name: 'Returns', value: '3', change: '−2', colour: 'text-category-4-foreground bg-category-4-wash' },
]

const people: CastMember[] = ['grace', 'alan', 'katherine']

const panel = 'mt-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 stage-lift'

/** What the components page shows for Tabs: a list of tabs with the panel of the chosen one. */
export default function Preview() {
  return (
    <Tabs defaultValue="overview" className="w-full">
      <TabsList className="w-full">
        <TabsTrigger value="overview" className="flex-1">
          Overview
        </TabsTrigger>
        <TabsTrigger value="activity" className="flex-1">
          Activity
        </TabsTrigger>
        <TabsTrigger value="team" className="flex-1">
          Team
        </TabsTrigger>
      </TabsList>
      <TabsContent value="overview" className={panel}>
        <div className="grid grid-cols-3 gap-3 @md:gap-4">
          {figures.map(({ name, value, change, colour }) => (
            <div key={name} className="min-w-0">
              <p className="text-xs text-muted-foreground">{name}</p>
              <p className="mt-0.5 text-xl font-semibold tabular-nums text-foreground @md:text-2xl">{value}</p>
              <p className={`mt-1.5 w-fit rounded-full px-2 py-0.5 text-xs font-medium tabular-nums ${colour}`}>{change}</p>
            </div>
          ))}
        </div>
      </TabsContent>
      <TabsContent value="activity" className={panel}>
        <p className="text-sm font-medium text-foreground">3 new comments</p>
        <p className="text-sm text-muted-foreground">The last one 5 minutes ago</p>
      </TabsContent>
      <TabsContent value="team" className={panel}>
        <div className="flex gap-2">
          {people.map((who) => (
            <Face key={who} who={who} size="md" />
          ))}
        </div>
      </TabsContent>
    </Tabs>
  )
}
