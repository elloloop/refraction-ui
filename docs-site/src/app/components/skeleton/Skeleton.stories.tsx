import type * as React from 'react'
import { Skeleton, SkeletonText } from '@refraction-ui/react-skeleton'
import { SkeletonExamples } from './examples'

const meta = { title: 'Feedback/Skeleton' }
export default meta

export const Basic = { render: () => <SkeletonExamples section="basic" /> }
export const Shapes = { render: () => <SkeletonExamples section="shapes" /> }
export const Compositions = {
  render: () => <SkeletonExamples section="compositions" />,
}

/** Every shape on the page, on a card and on a muted surface, still and pulsing. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      {['bg-background', 'bg-card', 'bg-muted'].map((surface) => (
        <div key={surface} className={`flex flex-wrap items-center gap-6 border border-border p-5 ${surface}`}>
          <Skeleton shape="circular" width={40} height={40} />
          <Skeleton shape="text" width={120} />
          <Skeleton shape="rounded" width={96} height={40} />
          <Skeleton shape="rectangular" width={96} height={40} />
          <Skeleton shape="rounded" width={96} height={40} animate={false} />
          <Skeleton className="h-10 w-10 rounded-full" />
        </div>
      ))}
      <SkeletonText lines={5} className="max-w-sm" />
    </div>
  ),
}

/** A brand's own placeholder, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex max-w-sm items-center gap-4"
      style={{
        '--rfr-skeleton-bg': 'hsl(var(--primary) / 0.2)',
        '--rfr-skeleton-radius': '0px',
        '--rfr-skeleton-text-radius': '9999px',
        '--rfr-skeleton-text-height': '0.625rem',
        '--rfr-skeleton-text-gap': '0.75rem',
        '--rfr-skeleton-duration': '1.2s',
      } as React.CSSProperties}
    >
      <Skeleton shape="rounded" width={72} height={72} className="shrink-0" />
      <SkeletonText lines={3} className="flex-1" />
    </div>
  ),
}
