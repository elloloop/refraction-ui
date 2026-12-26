import { ShortcutBadge, ShortcutListener } from '@refraction-ui/react-keyboard-shortcut'

export const listener = <ShortcutListener keys={['Ctrl', 'K']} onTrigger={() => {}} />

export const badgeOfAMac = <ShortcutBadge keys={['Mod', 'K']} platform="apple" />

export const badgeThatSpeaks = <ShortcutBadge keys={['Mod', 'K']} semanticLabel="Control K" />
