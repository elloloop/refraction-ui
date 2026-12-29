import { Button } from '@refraction-ui/react-button'
import { ConfirmationCard, EmptyState } from '@refraction-ui/react-empty-state'
import type { Examples } from '../main'

const nothing = () => {}

const Inbox = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M3 13h5l2 3h4l2-3h5M3 13l3-8h12l3 8v6H3z" />
  </svg>
)

const column = 'flex flex-col gap-4'

const examples: Examples = {
  filled: () => (
    <EmptyState
      icon={<Inbox />}
      title="No projects yet"
      description="Projects hold your notes and drafts. Create one to get started."
      actions={
        <>
          <Button onClick={nothing}>Create a project</Button>
          <Button variant="outline" onClick={nothing}>Import</Button>
        </>
      }
    />
  ),
  tones: () => (
    <div>
      <EmptyState tone="success" icon={<Inbox />} title="All caught up" />
      <EmptyState tone="warning" icon={<Inbox />} title="Storage almost full" />
      <EmptyState tone="danger" icon={<Inbox />} title="Could not load" />
    </div>
  ),
  bordered: () => (
    <div className={column}>
      <EmptyState bordered title="Nothing here" description="Saved items will appear in this list." />
      <ConfirmationCard
        tone="success"
        icon={<Inbox />}
        title="Check your inbox"
        description="We sent a link to ada@example.com."
        actions={<Button onClick={nothing}>Done</Button>}
      />
    </div>
  ),
  long: () => (
    <EmptyState
      bordered
      title="There are no results that match every one of the filters you have chosen"
      description="Try removing a filter, searching for a shorter word, or choosing a wider range of dates. Anything saved by Ada Lovelace or Grace Hopper before this week is in the archive."
      actions={
        <>
          <Button variant="outline" onClick={nothing}>Clear all filters</Button>
          <Button variant="outline" onClick={nothing}>Search the archive instead</Button>
          <Button variant="ghost" onClick={nothing}>Read the guide</Button>
        </>
      }
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <EmptyState
        bordered
        icon={<Inbox />}
        title="No messages"
        description="New messages will appear here."
        actions={
          <>
            <Button onClick={nothing}>Write one</Button>
            <Button variant="outline" onClick={nothing}>Refresh</Button>
          </>
        }
      />
    </div>
  ),
}
export default examples
