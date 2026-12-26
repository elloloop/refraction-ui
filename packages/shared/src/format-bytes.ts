const UNITS = ['B', 'KB', 'MB', 'GB', 'TB', 'PB']

/**
 * How large a file is, for a person: `512 B`, `1.5 KB`, `2 MB`. Empty where the
 * size is not known.
 */
export function formatBytes(bytes: number | undefined): string {
  if (bytes === undefined || !Number.isFinite(bytes) || bytes < 0) return ''
  let value = bytes
  let unit = 0
  // Compared as shown, so that 1023.96 KB reads 1 MB.
  while (unit < UNITS.length - 1 && Math.round(value * 10) / 10 >= 1024) {
    value /= 1024
    unit += 1
  }
  return `${unit === 0 ? Math.round(value) : Math.round(value * 10) / 10} ${UNITS[unit]}`
}
