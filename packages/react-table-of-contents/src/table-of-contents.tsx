import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import {
  parseHeadings,
  observeHeadings,
  getTableOfContentsDepth,
  tableOfContentsStyles,
  tableOfContentsListStyles,
  tableOfContentsLinkVariants,
  type TocItem,
} from '@refraction-ui/table-of-contents'

export interface TableOfContentsProps extends React.HTMLAttributes<HTMLDivElement> {
  containerRef?: React.RefObject<HTMLElement | null>
  selectors?: string
  onActiveIdChange?: (id: string) => void
}

export const TableOfContents = React.forwardRef<HTMLDivElement, TableOfContentsProps>(
  function TableOfContents({ className, containerRef, selectors = 'h2, h3, h4', onActiveIdChange, ...props }, ref) {
    const [headings, setHeadings] = React.useState<TocItem[]>([])
    const [activeId, setActiveId] = React.useState<string>('')

    React.useEffect(() => {
      const container = containerRef?.current || document.body
      if (!container) return

      const parsedHeadings = parseHeadings(container, selectors)
      setHeadings(parsedHeadings)

      if (parsedHeadings.length === 0) return

      const disconnect = observeHeadings(parsedHeadings.map(h => h.id), (id) => {
        setActiveId(id)
        onActiveIdChange?.(id)
      })

      return () => disconnect()
    }, [containerRef, selectors, onActiveIdChange])

    if (headings.length === 0) {
      return null
    }

    return (
      <nav ref={ref} aria-label="Table of contents" className={cn(tableOfContentsStyles, className)} {...props}>
        <ul className={tableOfContentsListStyles}>
          {headings.map((heading) => {
            const active = activeId === heading.id
            return (
              <li key={heading.id}>
                <a
                  href={`#${heading.id}`}
                  aria-current={active ? 'location' : undefined}
                  className={tableOfContentsLinkVariants({
                    active: active ? 'true' : 'false',
                    depth: getTableOfContentsDepth(heading.level),
                  })}
                >
                  {heading.text}
                </a>
              </li>
            )
          })}
        </ul>
      </nav>
    )
  }
)
