import { ShortcutBadge } from '@refraction-ui/react-keyboard-shortcut'

/** What the components page shows for KeyboardShortcut. */
export default function Preview() {
  return (
    <div className="w-full max-w-[14rem] space-y-3 text-sm">
      <div className="flex items-center justify-between"><span>Search</span><ShortcutBadge keys={['Ctrl', 'K']} platform={false} /></div>
      <div className="flex items-center justify-between"><span>Save</span><ShortcutBadge keys={['Ctrl', 'S']} platform={false} /></div>
      <div className="flex items-center justify-between"><span>Close</span><ShortcutBadge keys={['Escape']} platform={false} /></div>
    </div>
  )
}
