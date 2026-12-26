import { NavItem } from '@refraction-ui/react-nav-item'
import { CallIcon, ChatIcon, TaskIcon } from './examples'

/** What the components page shows for Nav Item. */
export default function Preview() {
  return (
    <div className="flex w-56 flex-col gap-1">
      <NavItem label="Chats" count={2} selected icon={<ChatIcon />} activeIcon={<ChatIcon filled />} />
      <NavItem label="Tasks" count={14} icon={<TaskIcon />} />
      <NavItem label="Calls" icon={<CallIcon />} />
    </div>
  )
}
