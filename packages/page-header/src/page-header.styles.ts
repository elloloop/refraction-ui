import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a page header reads. A brand sets any of them; each falls back to the theme's tokens. */
export const pageHeaderTokens: TokenContract = {
  name: 'page-header',
  tokens: {
    gap: { variable: '--rfr-page-header-gap', fallback: '1rem', description: 'Room between the text and the actions' },
    'text-gap': { variable: '--rfr-page-header-text-gap', fallback: '0.25rem', description: 'Room between kicker, title and description' },
    'actions-gap': { variable: '--rfr-page-header-actions-gap', fallback: '0.5rem', description: 'Room between the actions' },
    'kicker-fg': { variable: '--rfr-page-header-kicker-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Kicker' },
    'kicker-font-size': { variable: '--rfr-page-header-kicker-font-size', fallback: '0.6875rem', description: 'Text size of the kicker' },
    'kicker-font-weight': { variable: '--rfr-page-header-kicker-font-weight', fallback: '600', description: 'Weight of the kicker' },
    'kicker-letter-spacing': { variable: '--rfr-page-header-kicker-letter-spacing', fallback: 'var(--letter-spacing-wider,0.05em)', description: 'Letter spacing of the kicker' },
    'title-fg': { variable: '--rfr-page-header-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title' },
    'title-font-family': { variable: '--rfr-page-header-title-font-family', fallback: 'var(--font-heading,inherit)', description: 'Typeface of the title' },
    'title-font-size': { variable: '--rfr-page-header-title-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-page-header-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'title-letter-spacing': { variable: '--rfr-page-header-title-letter-spacing', fallback: 'var(--heading-letter-spacing,-0.02em)', description: 'Letter spacing of the title' },
    'description-fg': { variable: '--rfr-page-header-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description' },
    'description-font-size': { variable: '--rfr-page-header-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'description-width': { variable: '--rfr-page-header-description-width', fallback: '65ch', description: 'Widest that the description gets' },
  },
}

/**
 * Root: text cluster on the leading edge, actions on the trailing edge; wraps
 * on narrow screens. Carries no outer margin — the page layout spaces it.
 */
export const pageHeaderClass =
  'flex flex-wrap items-start justify-between gap-[var(--rfr-page-header-gap,1rem)]'

/**
 * Give text a preferred width so actions wrap before squeezing the heading. A
 * title alone stands level with the actions.
 *
 * On a phone the actions stand beside the title whenever the two fit on one
 * line, and below otherwise. So the cluster is as wide as its title there, not
 * as its description, which takes the width beside them, 12rem at the least.
 */
export const pageHeaderTextClass =
  'flex min-w-0 basis-64 grow flex-col max-sm:basis-auto max-sm:[&:has(>div)]:min-w-[min(100%,12rem)] [&:has(>:only-child)]:self-center gap-[var(--rfr-page-header-text-gap,0.25rem)]'

/** Small uppercase eyebrow above the title. */
export const pageHeaderKickerClass =
  'm-0 break-words text-[length:var(--rfr-page-header-kicker-font-size,0.6875rem)] uppercase leading-4 tracking-[var(--rfr-page-header-kicker-letter-spacing,var(--letter-spacing-wider,0.05em))] text-[color:var(--rfr-page-header-kicker-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-page-header-kicker-font-weight,600)]'

/** Title — app-sized, not a marketing display size. */
export const pageHeaderTitleClass =
  'm-0 text-balance break-words text-[length:var(--rfr-page-header-title-font-size,var(--font-size-xl,1.25rem))] leading-[var(--heading-line-height,1.2)] tracking-[var(--rfr-page-header-title-letter-spacing,var(--heading-letter-spacing,-0.02em))] text-[color:var(--rfr-page-header-title-fg,hsl(var(--foreground)))] [font-family:var(--rfr-page-header-title-font-family,var(--font-heading,inherit))] [font-weight:var(--rfr-page-header-title-font-weight,var(--heading-weight,600))]'

/** Supporting copy under the title, capped at a readable measure. */
export const pageHeaderDescriptionClass =
  'max-w-[var(--rfr-page-header-description-width,65ch)] break-words max-sm:[contain:inline-size] text-pretty text-[length:var(--rfr-page-header-description-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-page-header-description-fg,hsl(var(--muted-foreground)))]'

/** Trailing actions row. It never pushes the page wider: more actions than fit wrap. */
export const pageHeaderActionsClass =
  'flex max-w-full flex-none flex-wrap items-center gap-[var(--rfr-page-header-actions-gap,0.5rem)]'

/** Added to that row for `fullWidthActions`: on a phone it is a line of its own, which the actions fill. */
export const pageHeaderFullWidthActionsClass = 'max-sm:w-full max-sm:[&>*]:grow'
