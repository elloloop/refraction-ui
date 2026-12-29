import { Separator } from '@refraction-ui/react-separator'
import type { Examples } from '../main'

const column = 'flex w-80 flex-col gap-4'
const row = 'flex items-center gap-3'

const examples: Examples = {
  plain: () => (
    <div className={column}>
      <div>Account settings</div>
      <Separator />
      <div>Notification settings</div>
      <Separator tone="subtle" />
      <div>Privacy settings</div>
    </div>
  ),
  labeled: () => (
    <div className={column}>
      <Separator label="or" />
      <Separator label="Today" tone="subtle" />
      <Separator label="Continue with your work email address" />
      <Separator label="A very long label that does not fit on a single line of the column and so wraps" />
    </div>
  ),
  vertical: () => (
    <div className={column}>
      <div className={`${row} h-10`}>
        <span>Home</span>
        <Separator orientation="vertical" />
        <span>Library</span>
        <Separator orientation="vertical" tone="subtle" />
        <span>Profile</span>
      </div>
      <div className={row}>
        <span>Draft</span>
        <Separator orientation="vertical" />
        <span>Saved today</span>
      </div>
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Separator label="or" />
      <div className={`${row} h-6`}>
        <span>First</span>
        <Separator orientation="vertical" />
        <span>Second</span>
      </div>
      <Separator />
    </div>
  ),
}
export default examples
