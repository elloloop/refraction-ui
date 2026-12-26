'use client'

import { useState } from 'react'
import { Pagination } from '@refraction-ui/react-pagination'

interface PaginationExamplesProps {
  section: 'basic' | 'range' | 'controls' | 'disabled'
}

export function PaginationExamples({ section }: PaginationExamplesProps) {
  if (section === 'basic') {
    return <Pages total={5} start={1} />
  }

  if (section === 'range') {
    return <Pages total={24} start={12} />
  }

  if (section === 'controls') {
    return (
      <div className="flex flex-col items-center gap-4 rounded-xl border border-border bg-card p-8">
        <Pagination defaultPage={2} totalPages={5} previousLabel="Newer" nextLabel="Older" className="justify-center" />
        <Pagination defaultPage={2} totalPages={5} previousLabel={null} nextLabel={null} className="justify-center" />
        <Pagination defaultPage={2} totalPages={5} showControls={false} className="justify-center" />
      </div>
    )
  }

  if (section === 'disabled') {
    return (
      <div className="flex justify-center rounded-xl border border-border bg-card p-8">
        <Pagination defaultPage={3} totalPages={5} disabled className="justify-center" />
      </div>
    )
  }

  return null
}

function Pages({ total, start }: { total: number; start: number }) {
  const [page, setPage] = useState(start)

  return (
    <div className="flex flex-col items-center gap-4 rounded-xl border border-border bg-card p-8">
      <Pagination page={page} totalPages={total} onPageChange={setPage} className="justify-center" />
      <p className="text-sm tabular-nums text-muted-foreground" aria-live="polite">
        Page {page} of {total}
      </p>
    </div>
  )
}
