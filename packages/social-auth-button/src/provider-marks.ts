import type { SocialProvider } from './social-auth-button.js'

export interface ProviderMarkPath {
  d: string
  /** A colour of the brand's own, or `currentColor` for a mark of one colour. */
  fill: string
}

export interface ProviderMark {
  viewBox: string
  paths: readonly ProviderMarkPath[]
}

/**
 * The providers' marks as path data, which every framework draws. The colours
 * of Google and Microsoft are part of their marks and stay the same in every
 * theme, so no token sets them.
 */
export const PROVIDER_MARKS: Record<SocialProvider, ProviderMark> = {
  google: {
    // The G fills its 24 units; a unit of room on each side makes it as large
    // to the eye as the other three.
    viewBox: '-1 -1 26 26',
    paths: [
      // token-check: allow Google's own colour
      { fill: '#4285F4', d: 'M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z' },
      // token-check: allow Google's own colour
      { fill: '#34A853', d: 'M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z' },
      // token-check: allow Google's own colour
      { fill: '#FBBC05', d: 'M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z' },
      // token-check: allow Google's own colour
      { fill: '#EA4335', d: 'M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z' },
    ],
  },
  github: {
    viewBox: '0 0 24 24',
    paths: [
      { fill: 'currentColor', d: 'M12 2a10 10 0 0 0-3.16 19.49c.5.09.68-.22.68-.48l-.01-1.7c-2.78.6-3.37-1.34-3.37-1.34-.45-1.16-1.11-1.46-1.11-1.46-.91-.62.07-.61.07-.61 1 .07 1.53 1.03 1.53 1.03.9 1.53 2.36 1.09 2.94.83.09-.65.35-1.09.63-1.34-2.22-.25-4.55-1.11-4.55-4.94 0-1.09.39-1.98 1.03-2.68-.1-.25-.45-1.27.1-2.65 0 0 .84-.27 2.75 1.02a9.6 9.6 0 0 1 5 0c1.91-1.29 2.75-1.02 2.75-1.02.55 1.38.2 2.4.1 2.65.64.7 1.03 1.59 1.03 2.68 0 3.84-2.34 4.69-4.57 4.94.36.31.68.92.68 1.85l-.01 2.74c0 .27.18.58.69.48A10 10 0 0 0 12 2Z' },
    ],
  },
  microsoft: {
    viewBox: '0 0 24 24',
    paths: [
      // token-check: allow Microsoft's own colour
      { fill: '#F25022', d: 'M3 3h8.5v8.5H3z' },
      // token-check: allow Microsoft's own colour
      { fill: '#7FBA00', d: 'M12.5 3H21v8.5h-8.5z' },
      // token-check: allow Microsoft's own colour
      { fill: '#00A4EF', d: 'M3 12.5h8.5V21H3z' },
      // token-check: allow Microsoft's own colour
      { fill: '#FFB900', d: 'M12.5 12.5H21V21h-8.5z' },
    ],
  },
  apple: {
    viewBox: '0 0 24 24',
    paths: [
      { fill: 'currentColor', d: 'M16.37 12.78c-.03-2.62 2.14-3.88 2.24-3.94-1.22-1.79-3.12-2.03-3.79-2.06-1.61-.16-3.15.95-3.97.95-.82 0-2.08-.93-3.42-.9-1.76.03-3.39 1.02-4.29 2.6-1.83 3.18-.47 7.88 1.31 10.46.87 1.26 1.91 2.67 3.27 2.62 1.31-.05 1.81-.85 3.4-.85 1.58 0 2.03.85 3.42.82 1.41-.02 2.31-1.28 3.17-2.55.99-1.46 1.4-2.88 1.42-2.95-.03-.01-2.73-1.05-2.76-4.15M13.9 5.1c.72-.88 1.21-2.09 1.08-3.3-1.04.04-2.3.69-3.04 1.56-.66.77-1.24 2.01-1.09 3.19 1.16.09 2.34-.59 3.05-1.45' },
    ],
  },
}
