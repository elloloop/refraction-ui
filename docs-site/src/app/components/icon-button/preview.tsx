import { IconButton } from '@refraction-ui/react-icon-button'
import { AttachIcon, BoldIcon, ItalicIcon, LinkIcon, SendIcon } from './icons'

/** What the components page shows for Icon Button: a message field's toolbar. */
export default function Preview() {
  return (
    <div className="flex items-center gap-1 rounded-xl border border-border bg-card p-1.5">
      <IconButton size="sm" icon={<BoldIcon />} label="Bold" pressed />
      <IconButton size="sm" icon={<ItalicIcon />} label="Italic" pressed={false} />
      <IconButton size="sm" icon={<LinkIcon />} label="Add link" />
      <IconButton size="sm" icon={<AttachIcon />} label="Attach file" />
      <IconButton size="sm" icon={<SendIcon />} label="Send" variant="default" className="ml-2" />
    </div>
  )
}
