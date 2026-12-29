import { ActionList, ActionListItem } from '@refraction-ui/react-action-list'
import type { Examples } from '../main'

const nothing = () => {}

const Files = () => (
  <ActionList aria-label="Files">
    <ActionListItem
      title="Quarterly report"
      description="Numbers for the first three months"
      meta="Edited by Ada Lovelace"
      trailing={
        <>
          <span>12 pages</span>
          <span>2 May</span>
        </>
      }
      onClick={nothing}
    />
    <ActionListItem title="Meeting notes" description="Decisions and owners" trailing="Today" onClick={nothing} />
    <ActionListItem title="Locked draft" description="Only its owner can open it" trailing="Locked" disabled />
    <ActionListItem title="Shared folder" onClick={nothing} />
  </ActionList>
)

const examples: Examples = {
  files: () => <Files />,
  compact: () => (
    <ActionList aria-label="Settings">
      <ActionListItem density="compact" title="Profile" onClick={nothing} />
      <ActionListItem density="compact" title="Notifications" description="Email and phone" trailing="On" onClick={nothing} />
      <ActionListItem density="compact" title="Billing" href="#billing" />
    </ActionList>
  ),
  card: () => (
    <div className="overflow-hidden rounded-lg border border-border bg-card">
      <ActionList aria-label="Account">
        <ActionListItem title="Profile" description="Your name and picture" onClick={nothing} />
        <ActionListItem title="Security" description="Password and sessions" href="#security" />
      </ActionList>
    </div>
  ),
  long: () => (
    <ActionList aria-label="Long">
      <ActionListItem
        title="A very long title of a document that certainly does not fit on a single line of a phone"
        description="Its description is long as well, and runs on over several lines so that the trailing words stand beside all of it."
        meta="Last edited by Grace Hopper on a Tuesday afternoon"
        trailing="128 pages"
        onClick={nothing}
      />
      <ActionListItem title="Averyveryveryveryveryveryveryveryveryveryveryveryverylongsinglewordthatmustbreak" onClick={nothing} />
    </ActionList>
  ),
  rtl: () => (
    <div dir="rtl">
      <Files />
    </div>
  ),
}
export default examples
