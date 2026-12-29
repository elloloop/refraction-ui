import { PaneHeader } from '@refraction-ui/react-pane-header'
import { IconButton } from '@refraction-ui/react-icon-button'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const nothing = () => {}
const back = (
  <IconButton
    label="Back"
    onClick={nothing}
    icon={
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        <path d="M19 12H5M11 6l-6 6l6 6" />
      </svg>
    }
  />
)
const actions = (
  <>
    <IconButton label="Call" onClick={nothing} icon={<Mail />} />
    <IconButton label="Add" onClick={nothing} icon={<Plus />} />
  </>
)
const avatar = (
  <Avatar size="sm">
    <AvatarFallback>AL</AvatarFallback>
  </Avatar>
)

const Full = () => (
  <PaneHeader
    leading={back}
    avatar={avatar}
    title="Ada Lovelace"
    subtitle="Online"
    onTitleClick={nothing}
    titleHint="Show contact details"
    actions={actions}
  />
)

const examples: Examples = {
  full: () => <Full />,
  'title-only': () => <PaneHeader title="Messages" />,
  'with-subtitle': () => <PaneHeader title="Design review" subtitle="12 members" actions={actions} />,
  long: () => (
    <PaneHeader
      leading={back}
      avatar={avatar}
      title="Ada Lovelace, Grace Hopper, Alan Turing and everyone else in the group"
      subtitle="Ada is writing a very long answer about the analytical engine and its many uses"
      actions={actions}
    />
  ),
  tall: () => <PaneHeader title="Ada Lovelace" subtitle="Online" height={80} avatar={avatar} />,
  'button-without-leading': () => <PaneHeader title="Design review" subtitle="12 members" onTitleClick={nothing} />,
  rtl: () => (
    <div dir="rtl">
      <Full />
    </div>
  ),
}
export default examples
