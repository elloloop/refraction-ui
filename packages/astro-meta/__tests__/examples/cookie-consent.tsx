import { CookieConsent, useCookieConsent, type CookieConsentProps } from '@refraction-ui/react-cookie-consent'
import { astroOnly, type Pair } from '../to-astro'

const AstroCookieConsent = astroOnly('CookieConsent')

function Banner(props: Omit<CookieConsentProps, 'consent'>) {
  return <CookieConsent {...props} consent={useCookieConsent({ storage: undefined })} />
}

/** Astro keeps the banner hidden until its script has looked for an earlier choice. */
export default { react: <Banner />, astro: <AstroCookieConsent hidden={false} /> } satisfies Pair

export const withPolicy: Pair = {
  react: <Banner policyUrl="/cookies" />,
  astro: <AstroCookieConsent hidden={false} policyUrl="/cookies" />,
}

const labels = { banner: 'Cookies', customize: 'Choose', acceptAll: 'Allow all' }

export const withOwnWords: Pair = {
  react: <Banner labels={labels} />,
  astro: <AstroCookieConsent hidden={false} labels={labels} />,
}
