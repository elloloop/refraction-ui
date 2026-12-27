import Link from 'next/link'
import { Icon } from './icons'

interface Page {
  name: string
  href: string
}

function Neighbour({ page, direction }: { page?: Page; direction: 'previous' | 'next' }) {
  if (!page) return <span />
  const next = direction === 'next'

  return (
    <Link
      href={page.href}
      prefetch={false}
      rel={next ? 'next' : 'prev'}
      className={`group flex flex-col gap-0.5 rounded-[var(--card-radius,var(--radius))] border border-border px-4 py-3.5 transition-colors hover:bg-muted/50 ${next ? 'items-end text-right' : ''}`}
    >
      <span className="flex items-center gap-1.5 text-xs text-muted-foreground">
        {!next && <Icon name="back" width={13} height={13} />}
        {next ? 'Next' : 'Previous'}
        {next && <Icon name="arrow" width={13} height={13} />}
      </span>
      <span className="font-medium text-foreground">{page.name}</span>
    </Link>
  )
}

/** The pages before and after this one, at its foot. */
export function BeforeAndAfter({ label, previous, next }: { label: string; previous?: Page; next?: Page }) {
  return (
    <nav aria-label={label} className="mt-20 grid grid-cols-2 gap-3 sm:gap-4">
      <Neighbour page={previous} direction="previous" />
      <Neighbour page={next} direction="next" />
    </nav>
  )
}
