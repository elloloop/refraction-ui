import { SplitButton, SplitButtonAction, SplitButtonMenu, SplitButtonTrigger, type SplitButtonVariant } from '@refraction-ui/react-split-button'
import { DropdownMenuItem, DropdownMenuLabel, DropdownMenuSeparator } from '@refraction-ui/react-dropdown-menu'
import type { Examples } from '../main'

const nothing = () => {}
const row = 'flex flex-wrap items-center gap-3'

const Split = ({ label, menu, variant, size, disabled, loading, off }: { label: string; menu: string; variant?: SplitButtonVariant; size?: 'sm' | 'default' | 'lg'; disabled?: boolean; loading?: boolean; off?: 'action' | 'caret' }) => (
  <SplitButton variant={variant} size={size} disabled={disabled}>
    <SplitButtonAction loading={loading} disabled={off === 'action'} onClick={nothing}>{label}</SplitButtonAction>
    <SplitButtonTrigger label={menu} disabled={off === 'caret'} />
    <SplitButtonMenu>
      <DropdownMenuLabel>Other ways</DropdownMenuLabel>
      <DropdownMenuItem onSelect={nothing}>Save as draft</DropdownMenuItem>
      <DropdownMenuItem onSelect={nothing}>Save a copy</DropdownMenuItem>
      <DropdownMenuItem disabled onSelect={nothing}>Save as template</DropdownMenuItem>
      <DropdownMenuSeparator />
      <DropdownMenuItem variant="destructive" onSelect={nothing}>Discard</DropdownMenuItem>
    </SplitButtonMenu>
  </SplitButton>
)

const looks = [
  ['primary', 'Publish'],
  ['secondary', 'Preview'],
  ['outline', 'Save'],
  ['soft', 'Invite'],
  ['tertiary', 'Explore'],
  ['ghost', 'Share'],
  ['destructive', 'Delete'],
  ['link', 'Export'],
] as const

const examples: Examples = {
  variants: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <Split key={variant} variant={variant} label={label} menu={`${label} options`} />
      ))}
    </div>
  ),
  sizes: () => (
    <div className={row}>
      <Split size="sm" label="Small" menu="Small options" />
      <Split label="Default" menu="Default options" />
      <Split size="lg" label="Large" menu="Large options" />
    </div>
  ),
  disabled: () => (
    <div className={row}>
      <Split disabled label="All off" menu="All off options" />
      <Split disabled variant="outline" label="All off" menu="Outline off options" />
      <Split off="action" label="Action off" menu="Action off options" />
      <Split off="caret" label="Caret off" menu="Caret off options" />
    </div>
  ),
  loading: () => (
    <div className={row}>
      <Split loading label="Save changes" menu="Save options" />
      <Split loading variant="outline" label="Publish" menu="Publish options" />
    </div>
  ),
  long: () => (
    <div className="w-60">
      <Split label="Save and publish to every reader of the newsletter" menu="More" />
    </div>
  ),
  menu: () => (
    <div className="flex justify-center pt-4">
      <Split variant="outline" label="Save" menu="Save options" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="flex justify-center gap-3 pt-4">
      <Split variant="outline" label="Save" menu="Save options" />
      <Split label="Publish" menu="Publish options" />
    </div>
  ),
}
export default examples
