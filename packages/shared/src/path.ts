/**
 * Whether `path` is the page a link points to or one below it, so that the
 * link can be marked as the current one. It compares whole parts of the path:
 * `/doc` does not hold `/documents`. A trailing slash, a query and a fragment
 * make no difference, and `/` holds only itself.
 */
export function isWithinPath(path: string, href: string): boolean {
  if (!href) return false
  const base = href.replace(/\/+$/, '')
  const rest = path.startsWith(base) ? path.slice(base.length) : undefined
  if (rest === undefined) return false
  if (base === '') return /^\/?(?:[?#]|$)/.test(rest)
  return rest === '' || /^[/?#]/.test(rest)
}
