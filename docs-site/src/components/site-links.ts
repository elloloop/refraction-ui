export interface SiteLink {
  name: string
  href: string
  /** Opens a site of its own, outside this one's routes. */
  external?: boolean
}

export const siteLinks: SiteLink[] = [
  { name: 'Components', href: '/components/' },
  { name: 'Layouts', href: '/layouts/' },
  { name: 'Examples', href: '/examples/' },
  { name: 'Theme', href: '/theme/' },
  { name: 'Analytics', href: '/analytics/' },
  { name: 'Flutter', href: '/refraction-ui/flutter/', external: true },
]

export const themeLinks: SiteLink[] = [
  { name: 'Playground', href: '/theme/' },
  { name: 'Config editor', href: '/theme/editor/' },
  { name: 'Generate a theme', href: '/theme/generate/' },
  { name: 'React API', href: '/theme/api/' },
]

export const withSlash = (pathname: string) => (pathname.endsWith('/') ? pathname : `${pathname}/`)

export const isWithin = (pathname: string, href: string) => withSlash(pathname).startsWith(href)

export const isIndex = (pathname: string) => withSlash(pathname) === '/components/'

/** The component a page is about, if it is about one. */
export const slugOf = (pathname: string) => /^\/components\/([\w-]+)\/?$/.exec(pathname)?.[1]

/** The layout or the rule a page is about, if it is about one. */
export const guideIdOf = (pathname: string) => /^\/layouts\/([\w-]+)\/?$/.exec(pathname)?.[1]

/** The screen of a layout alone. */
export const isScreenAlone = (pathname: string) => /^\/(layouts\/[\w-]+\/view|components\/question-flow\/full-screen)\/?$/.test(pathname)
