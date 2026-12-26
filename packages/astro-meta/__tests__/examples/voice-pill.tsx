import { VoicePill } from '@refraction-ui/react-voice-pill'
import { astroOnly, type Pair } from '../to-astro'

const AstroVoicePill = astroOnly('VoicePill')

/** React shows the button when there is something to call, Astro when it is asked for. */
export default {
  react: <VoicePill label="Alex" sub="Listening…" muted position="inline" onToggleMute={() => {}} />,
  astro: <AstroVoicePill label="Alex" sub="Listening…" muted position="inline" showMuteButton />,
} satisfies Pair

export const speaker = <VoicePill speaker="user" label="You" position="inline" intensity={0.8} />
