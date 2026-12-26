import { astroOnly, type Pair } from '../to-astro'

const AnalyticsScript = astroOnly('AnalyticsScript')

/** Draws nothing: React has a provider in its place. */
export default { react: null, astro: <AnalyticsScript app="shop" env="production" endpoint="/relay" /> } satisfies Pair
