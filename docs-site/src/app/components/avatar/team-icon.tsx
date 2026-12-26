/** Two people. It has no width, so an avatar makes it half as large as itself. */
export function TeamIcon() {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <circle cx="9" cy="8" r="4" />
      <path d="M2 21v-2a4 4 0 0 1 4-4h6a4 4 0 0 1 4 4v2" />
      <path d="M16 4.2a4 4 0 0 1 0 7.6M22 21v-2a4 4 0 0 0-3-3.9" />
    </svg>
  )
}
