'use client'

import { useState } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Skeleton, SkeletonText } from '@refraction-ui/react-skeleton'
import { cast, Face } from '../cast'
import { Scenery } from '../scenery'

interface SkeletonExamplesProps {
  section: 'basic' | 'shapes' | 'compositions'
}

const caption = 'text-xs text-muted-foreground font-medium'

const card = 'w-full max-w-xs space-y-4 rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-4'

/** The same card before and after its content is there. */
function Post() {
  const [here, setHere] = useState(false)
  return (
    <div className="flex flex-col items-center gap-5">
      <div className={card} aria-busy={!here}>
        <div className="flex items-center gap-3">
          {here ? (
            <Face who="grace" size="md" />
          ) : (
            <Skeleton shape="circular" width={40} height={40} className="shrink-0" />
          )}
          <div className="flex h-10 min-w-0 flex-1 flex-col justify-center gap-2">
            {here ? (
              <p className="truncate text-sm leading-tight text-foreground">
                <span className="block font-medium">{cast.grace}</span>
                <span className="text-muted-foreground">Twenty minutes ago</span>
              </p>
            ) : (
              <>
                <Skeleton shape="text" width="55%" height={12} />
                <Skeleton shape="text" width="40%" height={12} />
              </>
            )}
          </div>
        </div>
        {here ? (
          <Scenery scene="sea" wide className="h-32 w-full rounded-md" />
        ) : (
          <Skeleton shape="rounded" height={128} />
        )}
        <div className="h-10">
          {here ? (
            <p className="text-sm leading-5 text-foreground">
              The first boat out this morning. Not a cloud, and no wind to speak of.
            </p>
          ) : (
            <SkeletonText lines={2} />
          )}
        </div>
      </div>
      <Button variant="outline" onClick={() => setHere(!here)}>
        {here ? 'Load it again' : 'Let it arrive'}
      </Button>
    </div>
  )
}

export function SkeletonExamples({ section }: SkeletonExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <Post />
      </div>
    )
  }

  if (section === 'shapes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-end gap-8">
          <div className="flex flex-col items-center gap-2.5">
            <Skeleton shape="text" width={144} />
            <span className={caption}>text</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Skeleton shape="circular" width={48} height={48} />
            <span className={caption}>circular</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Skeleton shape="rounded" width={112} height={64} />
            <span className={caption}>rounded</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Skeleton shape="rectangular" width={112} height={64} />
            <span className={caption}>rectangular</span>
          </div>
        </div>
      </div>
    )
  }

  if (section === 'compositions') {
    return (
      <div className="grid gap-6 sm:grid-cols-2">
        <div className="space-y-4 rounded-xl border border-border bg-card p-6">
          <p className={caption}>A person</p>
          <div className="flex items-center gap-4">
            <Skeleton shape="circular" width={48} height={48} className="shrink-0" />
            <div className="flex-1 space-y-2">
              <Skeleton shape="text" width="60%" />
              <Skeleton shape="text" width="40%" />
            </div>
          </div>
        </div>
        <div className="space-y-4 rounded-xl border border-border bg-card p-6">
          <p className={caption}>A paragraph</p>
          <SkeletonText lines={3} />
        </div>
      </div>
    )
  }

  return null
}
