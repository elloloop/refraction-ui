import { IconButton } from '@refraction-ui/react-icon-button'
import type { Examples } from '../main'

const icon = (path: string) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d={path} />
  </svg>
)
const search = icon('M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M20 20l-4-4')
const trash = icon('M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13')
const bold = icon('M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7a3.5 3.5 0 0 1 0 7H7z')

const nothing = () => {}
const row = 'flex flex-wrap items-center gap-3'

const looks = [
  ['primary', 'Publish'],
  ['secondary', 'Preview'],
  ['outline', 'Save'],
  ['soft', 'Invite'],
  ['tertiary', 'Explore'],
  ['ghost', 'Close'],
  ['destructive', 'Delete'],
  ['link', 'Open'],
] as const

const examples: Examples = {
  variants: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <IconButton key={variant} variant={variant} icon={search} label={label} onClick={nothing} />
      ))}
    </div>
  ),
  sizes: () => (
    <div className={row}>
      <IconButton variant="outline" size="xs" icon={trash} label="Extra small" onClick={nothing} />
      <IconButton variant="outline" size="sm" icon={trash} label="Small" onClick={nothing} />
      <IconButton variant="outline" icon={trash} label="Default" onClick={nothing} />
      <IconButton variant="outline" iconSize={24} icon={trash} label="Large icon" onClick={nothing} />
    </div>
  ),
  toggle: () => (
    <div className={row}>
      <IconButton icon={bold} label="Bold" pressed onClick={nothing} />
      <IconButton icon={bold} label="Italic" pressed={false} onClick={nothing} />
      <IconButton variant="outline" icon={bold} label="Underline" pressed onClick={nothing} />
    </div>
  ),
  disabled: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <IconButton key={variant} variant={variant} icon={search} label={label} disabled />
      ))}
      <IconButton icon={bold} label="Bold" pressed disabled />
    </div>
  ),
  tooltips: () => (
    <div className="flex items-center gap-3 px-24 pt-16">
      <IconButton variant="outline" icon={search} label="Search messages" shortcutHint="Ctrl+K" onClick={nothing} />
      <IconButton variant="outline" icon={trash} label="Delete this conversation and everything that was attached to it" onClick={nothing} />
    </div>
  ),
  top: () => (
    <div className={row}>
      <IconButton variant="outline" icon={search} label="Search every message" onClick={nothing} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="flex items-center gap-3 px-24 pt-16">
      <IconButton variant="outline" icon={search} label="Search messages" shortcutHint="Ctrl+K" onClick={nothing} />
      <IconButton variant="outline" icon={trash} label="Delete" onClick={nothing} />
    </div>
  ),
}
export default examples
