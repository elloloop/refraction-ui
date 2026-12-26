import type * as React from 'react'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { Button } from '@refraction-ui/react-button'
import { StatusBadge } from '@refraction-ui/react-status-badge'
import { BulkActionBar, TaskGroup, TaskList, TaskRow } from '@refraction-ui/react-task-list'
import { TaskListExamples } from './examples'

const meta = { title: 'Data Display/TaskList' }
export default meta

export const Grouped = { render: () => <TaskListExamples section="grouped" /> }
export const Selection = {
  render: () => <TaskListExamples section="selection" />,
}
export const RowStates = {
  render: () => <TaskListExamples section="states" />,
}

const nothing = () => {}
const long = 'A title that somebody typed without a thought for the width of the column it would once be shown in'

const owner = (
  <Avatar size="sm" aria-label="Assigned to AB">
    <AvatarFallback>AB</AvatarFallback>
  </Avatar>
)

const rows = (prefix: string) => (
  <>
    <TaskRow taskId={`${prefix}-1`} title="Only a title" onCompletedChanged={nothing} onTap={nothing} />
    <TaskRow
      taskId={`${prefix}-2`}
      title="With all of it"
      dueLabel="in 4d"
      status={<StatusBadge label="In review" dotColor="pending" />}
      owner={owner}
      onCompletedChanged={nothing}
      onTap={nothing}
    />
    <TaskRow taskId={`${prefix}-3`} title="New to you" unseen dueLabel="Today" dueTone="soon" owner={owner} onCompletedChanged={nothing} />
    <TaskRow taskId={`${prefix}-4`} title="Late, and not yours to finish" readOnly dueLabel="3d overdue" dueTone="overdue" owner={owner} />
    <TaskRow taskId={`${prefix}-5`} title="Finished" completed dueLabel="Oct 12" owner={owner} onCompletedChanged={nothing} />
    <TaskRow taskId={`${prefix}-6`} title={long} dueLabel="Tomorrow" owner={owner} onCompletedChanged={nothing} />
  </>
)

/** Every row state, plain and in selection mode, with an open, a folded and an empty group. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-6 md:grid-cols-2">
      <TaskList semanticLabel="Tasks">
        <TaskGroup
          title="Overdue"
          bucket="overdue"
          counts={{ open: 5, overdue: 1, done: 1 }}
          trailing={
            <Button size="sm" variant="ghost">
              Add
            </Button>
          }
        >
          {rows('plain')}
        </TaskGroup>
        <TaskGroup title="Later this month" emptyLabel="Nothing scheduled." />
        <TaskGroup title="Done" bucket="done" count={3} />
      </TaskList>
      <div className="space-y-4">
        <TaskList
          semanticLabel="Tasks to sort"
          selectionMode
          defaultSelectedIds={['picked-1', 'picked-2', 'picked-4', 'picked-5']}
        >
          <TaskGroup title="Today" bucket="today" counts={{ open: 5, done: 1 }}>
            {rows('picked')}
          </TaskGroup>
        </TaskList>
        <BulkActionBar count={4} onClear={nothing}>
          <Button size="sm" variant="outline">
            Complete
          </Button>
          <Button size="sm" variant="destructive">
            Delete
          </Button>
        </BulkActionBar>
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-task-list-group-bg': 'hsl(var(--primary-soft))',
        '--rfr-task-list-group-border-width': '0px',
        '--rfr-task-list-group-radius': '1.5rem',
        '--rfr-task-list-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-task-list-summary-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-task-list-padding-x': '1.5rem',
        '--rfr-task-list-header-height': '3.5rem',
        '--rfr-task-list-title-font-size': '1.125rem',
        '--rfr-task-list-row-border': 'hsl(var(--background))',
        '--rfr-task-list-row-border-width': '3px',
        '--rfr-task-list-row-height': '3.25rem',
        '--rfr-task-list-check-radius': '0.375rem',
        '--rfr-task-list-due-bg': 'hsl(var(--background))',
        '--rfr-task-list-due-fg': 'hsl(var(--foreground))',
        '--rfr-task-list-due-radius': '0.25rem',
      } as React.CSSProperties}
    >
      <TaskList semanticLabel="This week">
        <TaskGroup title="This week" count={3}>
          <TaskRow taskId="b1" title="Review the new icons" dueLabel="Tue" onCompletedChanged={nothing} />
          <TaskRow taskId="b2" title="Write the release notes" dueLabel="Thu" onCompletedChanged={nothing} />
          <TaskRow taskId="b3" title="Plan the next month" dueLabel="Fri" unseen onCompletedChanged={nothing} />
        </TaskGroup>
      </TaskList>
    </div>
  ),
}
