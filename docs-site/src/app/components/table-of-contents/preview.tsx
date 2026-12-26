import { tableOfContentsLinkVariants } from '@refraction-ui/react-table-of-contents'

const headings = [
  { text: 'Introduction', depth: '0' },
  { text: 'Getting started', depth: '0', active: true },
  { text: 'Installation', depth: '1' },
  { text: 'Themes', depth: '1' },
  { text: 'Reference', depth: '0' },
] as const

/**
 * What the components page shows for Table of contents: its entries in place.
 * The component itself marks the heading at the top of the window, and a tile has none.
 */
export default function Preview() {
  return (
    <div className="w-60 rounded-[var(--card-radius,var(--radius))] border border-border bg-card px-4 py-3.5 text-sm">
      <p className="mb-2 text-xs font-medium text-muted-foreground">On this page</p>
      <ul className="border-s border-border">
        {headings.map(({ text, depth, ...rest }) => (
          <li key={text}>
            <span className={tableOfContentsLinkVariants({ depth, active: 'active' in rest ? 'true' : 'false' })}>{text}</span>
          </li>
        ))}
      </ul>
    </div>
  )
}
