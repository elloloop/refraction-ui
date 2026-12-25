import { ShownInstallPrompt } from '../../../../docs-site/src/app/components/install-prompt/examples'
import { astroOnly, type Pair } from '../to-astro'

const AstroInstallPrompt = astroOnly('InstallPrompt')

/**
 * Both wait for the browser to offer to install. Until then React draws nothing, and Astro
 * keeps the banner hidden for its script to show. No browser is here, so the example makes
 * the offer for React and takes `hidden` away for Astro.
 */
export default {
  react: <ShownInstallPrompt message="Read offline" dismissLabel="Later" />,
  astro: <AstroInstallPrompt message="Read offline" dismissLabel="Later" hidden={false} />,
} satisfies Pair
