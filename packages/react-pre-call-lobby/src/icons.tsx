import * as React from 'react'

/** Draws the lines of an icon on a 24-unit square; `className` gives its size. */
function icon(...paths: string[]) {
  return function Icon({ className, strokeWidth = 2 }: { className: string; strokeWidth?: number }) {
    return (
      <svg
        className={className}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={strokeWidth}
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        {paths.map((path) => (
          <path key={path} d={path} />
        ))}
      </svg>
    )
  }
}

export const CameraIcon = icon(
  'm16 13 5.22 3.48a.5.5 0 0 0 .78-.42V7.87a.5.5 0 0 0-.75-.43L16 10.5',
  'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2Z',
)

export const CameraOffIcon = icon(
  'M10.66 6H14a2 2 0 0 1 2 2v2.5l5.25-3.06a.5.5 0 0 1 .75.43v8.2',
  'M16 16a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h2',
  'm2 2 20 20',
)

export const MicIcon = icon(
  'M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z',
  'M19 10v2a7 7 0 0 1-14 0v-2',
  'M12 19v3',
)

export const MicOffIcon = icon(
  'm2 2 20 20',
  'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
  'M5 10v2a7 7 0 0 0 12 5',
  'M15 9.34V5a3 3 0 0 0-5.68-1.33',
  'M9 9v3a3 3 0 0 0 5.12 2.12',
  'M12 19v3',
)

export const ChevronDownIcon = icon('m6 9 6 6 6-6')
