import { CookieConsent, useCookieConsent } from '@refraction-ui/react-cookie-consent'
import { astroOnly, type Pair } from '../to-astro'

const AstroCookieConsent = astroOnly('CookieConsent')

function Banner(props: { policyUrl?: string }) {
  return <CookieConsent {...props} consent={useCookieConsent({ storage: undefined })} />
}

/** Astro keeps the banner hidden until its script has looked for an earlier choice. */
export default { react: <Banner />, astro: <AstroCookieConsent hidden={false} /> } satisfies Pair

export const withPolicy: Pair = {
  react: <Banner policyUrl="/cookies" />,
  astro: <AstroCookieConsent hidden={false} policyUrl="/cookies" />,
}
