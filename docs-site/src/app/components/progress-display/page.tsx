import { ProgressDisplayExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const statsGridProps = [
  { name: 'stats', type: 'StatCardData[]', description: 'The figures, each `{ label, value, color, icon }`. `value` is a number or the words it is written in, and `color` is `default`, `primary`, `success`, `warning` or `destructive`.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const progressBarProps = [
  { name: 'value', type: 'number', description: 'How far it has got.' },
  { name: 'max', type: 'number', default: '100', description: 'Where it ends.' },
  { name: 'size', type: "'sm' | 'md' | 'lg'", default: "'md'", description: 'Height of the bar.' },
  { name: 'aria-label', type: 'string', description: 'What it is the progress of, for a screen reader.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const badgeDisplayProps = [
  { name: 'badges', type: 'BadgeData[]', description: 'The badges, each `{ name, icon, isUnlocked, description }`. A screen reader says the description after the name.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { BadgeDisplay, ProgressBar, StatsGrid } from '@refraction-ui/react'

const stats = [
  { label: 'Lessons done', value: 18, color: 'primary' },
  { label: 'Days in a row', value: 7, color: 'success' },
  { label: 'Right answers', value: '94%' },
]

const badges = [
  { name: 'First week', description: 'Learned on seven days in a row', icon: '🔥', isUnlocked: true },
  { name: 'Course done', description: 'Finished every lesson', icon: '🏆', isUnlocked: false },
]

export function CourseProgress() {
  return (
    <div className="space-y-6">
      <StatsGrid stats={stats} />
      <ProgressBar value={18} max={25} aria-label="French for travellers" />
      <BadgeDisplay badges={badges} />
    </div>
  )
}`

const astroCode = `---
import { BadgeDisplay, ProgressBar, StatsGrid } from '@refraction-ui/astro'

const stats = [
  { label: 'Lessons done', value: 18, color: 'primary' },
  { label: 'Days in a row', value: 7, color: 'success' },
  { label: 'Right answers', value: '94%' },
]

const badges = [
  { name: 'First week', description: 'Learned on seven days in a row', icon: '🔥', isUnlocked: true },
  { name: 'Course done', description: 'Finished every lesson', icon: '🏆', isUnlocked: false },
]
---

<div class="space-y-6">
  <StatsGrid stats={stats} />
  <ProgressBar value={18} max={25} aria-label="French for travellers" />
  <BadgeDisplay badges={badges} />
</div>`

const brandCode = `/* On any of the three or on anything around them. */
.dashboard {
  --rfr-progress-display-bar-bg: hsl(262 60% 55%);
  --rfr-progress-display-bar-height: 0.375rem;
  --rfr-progress-display-stat-radius: 0px;
  --rfr-progress-display-stat-shadow: none;
  --rfr-progress-display-stat-font-weight: 300;
  --rfr-progress-display-badge-radius: 0px;
}`

export default function ProgressDisplayPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Progress Display</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Three pieces that show how far someone has got: figures in a row, a bar that fills up, and badges to earn.
          Use them together or each on its own.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">The figures, the bar and the badges of one learner.</p>
        <ProgressDisplayExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Figures</h2>
        <p className="text-sm text-muted-foreground">
          A figure takes a <code className="text-xs bg-muted px-1 rounded">color</code> when it means something good or
          bad, and an <code className="text-xs bg-muted px-1 rounded">icon</code> when that helps to find it. Three
          stand in a row, fewer where there is little room.
        </p>
        <ProgressDisplayExamples section="stats" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Bars</h2>
        <p className="text-sm text-muted-foreground">
          Three heights, set with <code className="text-xs bg-muted px-1 rounded">size</code>. The bar draws no text of
          its own, so its name and figure are yours to place.
        </p>
        <ProgressDisplayExamples section="bars" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Badges</h2>
        <p className="text-sm text-muted-foreground">
          A badge still to be earned is faded and says so in words.
        </p>
        <ProgressDisplayExamples section="badges" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on any of the three or on anything around them. What you leave out follows the
          theme; <code className="text-xs bg-muted px-1 rounded">progressDisplayTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">StatsGrid props</h2>
        <PropsTable props={statsGridProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ProgressBar props</h2>
        <PropsTable props={progressBarProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">BadgeDisplay props</h2>
        <PropsTable props={badgeDisplayProps} />
      </section>
    </div>
  )
}
