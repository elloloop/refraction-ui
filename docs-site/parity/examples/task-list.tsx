import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { Badge } from '@refraction-ui/react-badge'
import { Button } from '@refraction-ui/react-button'
import { BulkActionBar, TaskGroup, TaskList, TaskRow } from '@refraction-ui/react-task-list'
import type { Examples } from '../main'

const owner = (letters: string) => (
  <Avatar size="xs">
    <AvatarFallback>{letters}</AvatarFallback>
  </Avatar>
)
const tick = () => {}

const groups = (
  <>
    <TaskGroup title="Overdue" bucket="overdue" counts={{ open: 1, overdue: 1, done: 0 }}>
      <TaskRow taskId="1" title="Send the report" completed={false} onCompletedChanged={tick} onTap={tick} dueLabel="3 days ago" dueTone="overdue" owner={owner('AL')} unseen />
    </TaskGroup>
    <TaskGroup title="Today" bucket="today" count={2}>
      <TaskRow taskId="2" title="Review the design" completed={false} onCompletedChanged={tick} onTap={tick} dueLabel="Today" dueTone="soon" status={<Badge variant="secondary">In review</Badge>} owner={owner('GH')} />
      <TaskRow taskId="3" title="Order the badges" completed={false} readOnly readOnlyReason="Only the owner can change this" />
    </TaskGroup>
    <TaskGroup title="Done" bucket="done" count={1}>
      <TaskRow taskId="4" title="Book the room" completed onCompletedChanged={tick} onTap={tick} />
    </TaskGroup>
  </>
)

const examples: Examples = {
  basic: () => <TaskList semanticLabel="Tasks">{groups}</TaskList>,
  selection: () => (
    <div>
      <TaskList semanticLabel="Tasks" selectionMode defaultSelectedIds={['1']}>
        {groups}
      </TaskList>
      <BulkActionBar count={1} onClear={tick}>
        <Button variant="outline" size="sm">Complete</Button>
        <Button variant="outline" size="sm">Move</Button>
      </BulkActionBar>
    </div>
  ),
  empty: () => (
    <TaskList semanticLabel="Tasks">
      <TaskGroup title="Today" bucket="today" count={0} emptyLabel="Nothing is due today" />
      <TaskGroup title="Later" bucket="upcoming" count={0} />
    </TaskList>
  ),
  long: () => (
    <TaskList semanticLabel="Tasks">
      <TaskGroup title="Everything that was promised to the people who came to the first meeting" bucket="upcoming" count={1}>
        <TaskRow taskId="1" title="Write down every step of the launch so that anyone on the team can follow it without asking anybody" completed={false} onCompletedChanged={tick} dueLabel="Thursday 15 January" status={<Badge variant="secondary">Waiting for others</Badge>} owner={owner('KJ')} />
      </TaskGroup>
    </TaskList>
  ),
  rtl: () => (
    <div dir="rtl">
      <TaskList semanticLabel="Tasks">{groups}</TaskList>
    </div>
  ),
}

export default examples
