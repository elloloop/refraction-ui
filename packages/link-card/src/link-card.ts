export interface LinkCardProps {
  href?: string
  /** The card leads nowhere for now: it is dimmed and cannot be reached. */
  disabled?: boolean
}

/** The links of a chain, before the address, on a 24 by 24 grid. */
export const LINK_CARD_URL_ICON_PATH =
  'M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71'

export function createLinkCard({ disabled = false }: LinkCardProps = {}) {
  return {
    // An anchor without an address is no link, so a disabled one says that it is.
    ariaProps: disabled ? ({ role: 'link', 'aria-disabled': true } as const) : undefined,
    dataAttributes: { 'data-slot': 'link-card' },
  }
}
