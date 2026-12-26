'use client'

import { TaskGroup, TaskList, TaskRow } from '@refraction-ui/react-task-list'

const nothing = () => {}

/** What the components page shows for Task List. */
export default function Preview() {
  return (
    <div className="w-full max-w-xs">
      <TaskList semanticLabel="Tasks">
        <TaskGroup title="Today" bucket="today" counts={{ open: 2, done: 1 }}>
          <TaskRow taskId="p1" title="Write the release notes" completed onCompletedChanged={nothing} />
          <TaskRow taskId="p2" title="Review the icons" dueLabel="Today" dueTone="soon" onCompletedChanged={nothing} />
          <TaskRow taskId="p3" title="Plan next month" unseen dueLabel="Fri" onCompletedChanged={nothing} />
        </TaskGroup>
      </TaskList>
    </div>
  )
}
