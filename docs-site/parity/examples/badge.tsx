import { Badge } from '@refraction-ui/react-badge'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-center gap-3'

const looks = [
  ['primary', 'New'],
  ['secondary', 'Draft'],
  ['destructive', 'Failed'],
  ['outline', 'Version 2'],
  ['success', 'Passed'],
  ['warning', 'Expiring'],
  ['tertiary', 'Beta'],
  ['positive', 'Up 12%'],
  ['caution', 'Slowing'],
  ['done', 'Done'],
] as const

const star = (
  <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M5 12h14M12 5v14" />
  </svg>
)

const examples: Examples = {
  variants: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <Badge key={variant} variant={variant}>{label}</Badge>
      ))}
    </div>
  ),
  small: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <Badge key={variant} size="sm" variant={variant}>{label}</Badge>
      ))}
    </div>
  ),
  content: () => (
    <div className={row}>
      <Badge>{star}Added</Badge>
      <Badge size="sm" variant="outline">{star}Added</Badge>
      <Badge variant="secondary">7</Badge>
      <Badge variant="secondary">A label that is long enough to need more than one line on a narrow phone screen</Badge>
    </div>
  ),
  links: () => (
    <div className={row}>
      {(['primary', 'secondary', 'outline', 'destructive'] as const).map((variant) => (
        <Badge key={variant} asChild variant={variant}>
          <a href="#notes">{`${variant} notes`}</a>
        </Badge>
      ))}
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={row}>
      <Badge>{star}Added</Badge>
      <Badge variant="outline">Version 2</Badge>
    </div>
  ),
}
export default examples
