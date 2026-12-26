/**
 * A length of time as a player shows it: `m:ss`, or `h:mm:ss` from one hour.
 *
 * Part seconds are dropped, so the clock never shows one that has not passed.
 * Less than nothing, and a length nobody knows, read `0:00`.
 */
export function formatClockTime(seconds: number): string {
  const total = Number.isFinite(seconds) && seconds > 0 ? Math.floor(seconds) : 0
  const two = (part: number) => String(part).padStart(2, '0')
  const hours = Math.floor(total / 3600)
  const minutes = Math.floor(total / 60) % 60
  return hours > 0 ? `${hours}:${two(minutes)}:${two(total % 60)}` : `${minutes}:${two(total % 60)}`
}
