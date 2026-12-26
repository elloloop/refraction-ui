import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import {
  parseHeadings,
  observeHeadings,
  getTableOfContentsDepth,
  tableOfContentsStyles,
  tableOfContentsListStyles,
  tableOfContentsLinkVariants,
  type TocEntry,
} from '@refraction-ui/table-of-contents'

export interface TableOfContentsProps extends React.HTMLAttributes<HTMLDivElement> {
  /** The entries, for headings the page does not hold yet. Default: the headings of the container. */
  items?: readonly TocEntry[]
  /** The element whose headings are listed. Default: the whole page. */
  containerRef?: React.RefObject<HTMLElement | null>
  /** Which headings are listed. */
  selectors?: string
  /** The id of the entry to mark. Default: the section being read. */
  activeId?: string
  /** Called with the id of the section being read, each time it changes. */
  onActiveIdChange?: (id: string) => void
}

export const TableOfContents = React.forwardRef<HTMLDivElement, TableOfContentsProps>(
  function TableOfContents({ className, items, containerRef, selectors = 'h2, h3, h4', activeId, onActiveIdChange, ...props }, ref) {
    const [found, setFound] = React.useState<readonly TocEntry[]>([])
    const [readId, setReadId] = React.useState('')
    const headings = items ?? found
    const currentId = activeId ?? readId
    // An id holds no space, so this names the list whichever array holds it.
    const ids = headings.map(({ id }) => id).join(' ')
    const given = items !== undefined

    React.useEffect(() => {
      if (given) return
      setFound(parseHeadings(containerRef?.current || document.body, selectors))
    }, [given, containerRef, selectors])

    React.useEffect(() => {
      if (!ids) return
      return observeHeadings(ids.split(' '), (id) => {
        setReadId(id)
        onActiveIdChange?.(id)
      })
    }, [ids, onActiveIdChange])

    if (headings.length === 0) {
      return null
    }

    return (
      <nav ref={ref} aria-label="Table of contents" className={cn(tableOfContentsStyles, className)} {...props}>
        <ul className={tableOfContentsListStyles}>
          {headings.map((heading) => {
            const active = currentId === heading.id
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
