import { astroOnly, type Pair } from '../to-astro'

const TelemetryScript = astroOnly('TelemetryScript')

/** Draws nothing: React has a provider in its place. */
export default { react: null, astro: <TelemetryScript app="shop" env="production" /> } satisfies Pair
