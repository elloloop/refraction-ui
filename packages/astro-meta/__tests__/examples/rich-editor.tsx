import { astroOnly, type Pair } from '../to-astro'

const RichEditor = astroOnly('RichEditor')

/** React has no component for it. */
export default { react: null, astro: <RichEditor content="<p>Two loaves, <strong>sliced</strong>.</p>" showCount name="note" /> } satisfies Pair
export const readOnly: Pair = { react: null, astro: <RichEditor content="<p>Two loaves.</p>" readOnly /> }
