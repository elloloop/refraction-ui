import { Terminal } from '@refraction-ui/react-terminal'

const lines = Array.from({ length: 30 }, (_, index) => ({ kind: 'stdout' as const, text: `Built table ${index + 1}` }))

export const scrolls = <Terminal aria-label="Long run" maxHeight="sm" lines={lines} />

export const fits = <Terminal aria-label="Short run" maxHeight="sm" lines={lines.slice(0, 1)} />
