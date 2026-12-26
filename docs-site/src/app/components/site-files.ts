/** Where a folder of `public` is on this site, which is published under a path of its own. */
export const siteFolder = (name: 'emoji' | 'emoji-animated') =>
  `${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/${name}`

/** Where a file of `public` is on this site. */
export const siteFile = (path: string) => `${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}/${path}`
