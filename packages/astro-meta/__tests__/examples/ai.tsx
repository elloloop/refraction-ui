import { astroOnly, type Pair } from '../to-astro'

const AIScript = astroOnly('AIScript')
const TTSScript = astroOnly('TTSScript')

/** Neither draws anything: React has providers in their place. */
export const text: Pair = { react: null, astro: <AIScript default="local" fallback={['remote']} /> }
export const speech: Pair = { react: null, astro: <TTSScript default="local" /> }
