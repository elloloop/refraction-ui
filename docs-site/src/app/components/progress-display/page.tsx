import { ProgressDisplayExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const statsGridProps = [
  { name: 'stats', type: 'StatsGridItem[]', description: 'The figures, each `{ label, value, color, icon }`. `value` is a number or the words it is written in, `color` is `default`, `primary`, `success`, `warning` or `destructive`, and `icon` is text or an element.' },
  { name: 'columns', type: '2 | 3 | 4', default: '3', description: 'The most that stand in a row. Fewer do where a card would get too narrow.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const progressBarProps = [
  { name: 'value', type: 'number', description: 'How far it has got.' },
  { name: 'max', type: 'number', default: '100', description: 'Where it ends.' },
  { name: 'label', type: 'ReactNode', description: 'What it is the progress of. It stands above a bar and below a circle, and a screen reader says it.' },
  { name: 'type', type: "'linear' | 'circular'", default: "'linear'", description: 'A bar or a circle.' },
  { name: 'size', type: "'sm' | 'md' | 'lg'", default: "'md'", description: 'Height of the bar, or width of the circle.' },
  { name: 'aria-label', type: 'string', description: 'What a screen reader calls it, where there is no `label` or it says too little.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const badgeDisplayProps = [
  { name: 'badges', type: 'BadgeDisplayItem[]', description: 'The badges, each `{ name, icon, isUnlocked, description }`. `icon` is text or an element, and a screen reader says the description after the name.' },
  { name: 'columns', type: '3 | 4 | 5', default: '4', description: 'The most that stand in a row. Fewer do where a badge would get too narrow.' },
  { name: 'lockedLabel', type: 'string', default: "'Locked'", description: 'The word under a badge still to be earned.' },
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
      <ProgressBar value={18} max={25} label="French for travellers" />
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
  <ProgressBar value={18} max={25} label="French for travellers" />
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
          Three heights, set with <code className="text-xs bg-muted px-1 rounded">size</code>. A{' '}
          <code className="text-xs bg-muted px-1 rounded">label</code> stands above the bar; where a figure belongs
          beside it, place both yourself.
        </p>
        <ProgressDisplayExamples section="bars" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Circles</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">type=&quot;circular&quot;</code> takes less width, with the
          label below.
        </p>
        <ProgressDisplayExamples section="circles" />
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
