import * as React from 'react'
import { ListItem, ListItemAction, ListItemGroup } from '@refraction-ui/react-list-item'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const nothing = () => {}
const icon = 'flex size-5'

const Leading = () => (
  <span className={icon}>
    <Mail />
  </span>
)

const archive = (title: string) => (
  <ListItemAction aria-label={`Archive ${title}`} onClick={nothing}>
    <span className={icon}>
      <Plus />
    </span>
  </ListItemAction>
)

const Inbox = () => (
  <ListItemGroup aria-label="Inbox">
    <ListItem
      title="Design review"
      subtitle="Ada Lovelace shared the new drawings"
      meta="09:41"
      leading={<Leading />}
      action={archive('Design review')}
      selected
      onTap={nothing}
    />
    <ListItem
      title="Release notes"
      subtitle="Grace Hopper left two comments"
      meta="Mon"
      leading={<Leading />}
      action={archive('Release notes')}
      emphasized
      trailing={<span>3</span>}
      onTap={nothing}
    />
    <ListItem title="Weekly plan" subtitle="Nothing to do here" trailing={<span>12 files</span>} onTap={nothing} />
    <ListItem title="A row that only shows" meta="2 May" />
  </ListItemGroup>
)

const Choice = () => {
  const [chosen, setChosen] = React.useState('Ada Lovelace')
  return (
    <ListItemGroup kind="choice" aria-label="Reviewer">
      {['Ada Lovelace', 'Grace Hopper', 'Alan Turing'].map((name) => (
        <ListItem key={name} title={name} subtitle="Available" selected={chosen === name} onTap={() => setChosen(name)} />
      ))}
    </ListItemGroup>
  )
}

const examples: Examples = {
  inbox: () => <Inbox />,
  compact: () => (
    <ListItemGroup aria-label="Folders">
      <ListItem density="compact" title="All files" meta="128" leading={<Leading />} selected onTap={nothing} />
      <ListItem density="compact" title="Shared with me" meta="14" leading={<Leading />} onTap={nothing} />
      <ListItem density="compact" title="Archive" subtitle="Older than a year" leading={<Leading />} action={archive('Archive')} onTap={nothing} />
    </ListItemGroup>
  ),
  choice: () => <Choice />,
  long: () => (
    <ListItemGroup aria-label="Long">
      <ListItem
        title="A very long subject line that cannot possibly fit on one line of a phone screen"
        subtitle="And a preview of the message which is also much longer than the room that is left for it"
        meta="Yesterday"
        leading={<Leading />}
        trailing={<span>24 replies</span>}
        action={archive('long message')}
        onTap={nothing}
      />
    </ListItemGroup>
  ),
  rtl: () => (
    <div dir="rtl">
      <Inbox />
    </div>
  ),
}
export default examples
