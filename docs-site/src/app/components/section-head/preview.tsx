import type { CSSProperties } from 'react'
import { SectionHead } from '@refraction-ui/react-section-head'

/** What the components page shows for Section head. */
export default function Preview() {
  return (
    <SectionHead
      headingLevel={3}
      className="w-72"
      style={
        {
          '--rfr-section-head-title-font-size': '1.625rem',
          '--rfr-section-head-lede-font-size': 'var(--font-size-sm,0.875rem)',
        } as CSSProperties
      }
      kicker="Why teams stay"
      title="One home for all your work"
      lede="Plans, files and people, side by side."
    />
  )
}
