import * as React from 'react'
import { Skeleton, SkeletonText } from '@refraction-ui/react-skeleton'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-3'

function Card({ animate }: { animate?: boolean }) {
  return (
    <>
      <div className="flex w-full items-center gap-3">
        <Skeleton shape="circular" width={40} animate={animate} />
        <div className="flex flex-col gap-2">
          <Skeleton shape="text" width={120} animate={animate} />
          <Skeleton shape="text" width={200} animate={animate} />
        </div>
      </div>
      <Skeleton shape="rounded" height={120} className="w-full" animate={animate} />
    </>
  )
}

const examples: Examples = {
  shapes: () => (
    <div className={column}>
      <Skeleton shape="text" />
      <Skeleton shape="text" width={200} />
      <Skeleton shape="circular" width={48} />
      <Skeleton shape="circular" height={32} />
      <Skeleton shape="rectangular" width={320} height={96} />
      <Skeleton shape="rounded" width={320} height={80} />
      <Skeleton shape="rounded" width={120} height={36} />
    </div>
  ),
  paragraphs: () => (
    <div className="flex w-80 max-w-full flex-col gap-6">
      <SkeletonText />
      <SkeletonText lines={1} />
      <SkeletonText lines={9} />
    </div>
  ),
  card: () => (
    <div className={column}>
      <Card />
    </div>
  ),
  still: () => (
    <div className={column}>
      <Card animate={false} />
      <div className="w-full">
        <SkeletonText lines={2} animate={false} />
      </div>
    </div>
  ),
  bare: () => (
    <div className={column}>
      <Skeleton width={200} height={48} />
      <Skeleton />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Card />
      <div className="w-full">
        <SkeletonText />
      </div>
    </div>
  ),
}
export default examples
