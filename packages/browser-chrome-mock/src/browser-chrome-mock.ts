/** Recording or live stream status for the browser chrome mock. */
export type BrowserChromeStatus = 'live' | 'rec'

export interface BrowserChromeMockProps {
  /** URL to display in the address bar. */
  url: string
  /** Optional status badge shown in the chrome bar. */
  status?: BrowserChromeStatus
}

export interface BrowserChromeMockAPI {
  /** ARIA attributes to spread on the group element. */
  ariaProps: { role: 'group'; 'aria-label': string }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/** What comes before the path, the query or the fragment, with its scheme if it has one. */
const ORIGIN = /^(?:[a-z][a-z\d+.-]*:\/\/)?[^/?#]*/i

/** Split a URL into bold domain and normal path segments. */
export function splitUrl(url: string): { domain: string; path: string } {
  const domain = ORIGIN.exec(url)?.[0] ?? ''
  return { domain, path: url.slice(domain.length) }
}

/**
 * Build the framework-agnostic props for a BrowserChromeMock.
 *
 * Returns a `role="group"` aria label plus optional `data-status` so adapters
 * can hook CSS without duplicating logic.
 */
export function createBrowserChromeMock(
  props: Pick<BrowserChromeMockProps, 'status'> = {},
): BrowserChromeMockAPI {
  const { status } = props

  const ariaProps = {
    role: 'group' as const,
    'aria-label': 'Browser preview',
  }

  const dataAttributes: Record<string, string> = {}
  if (status !== undefined) {
    dataAttributes['data-status'] = status
  }

  return { ariaProps, dataAttributes }
}
