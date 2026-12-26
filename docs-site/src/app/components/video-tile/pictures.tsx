/** The people in the drawn pictures: a room, and somebody in it who does not exist. */
const PEOPLE = {
  sand: { wall: ['#efe3d3', '#d9c3a5'], light: '#fffaf0', shirt: '#3f6b6a', skin: '#c98f6b', shade: '#b47b58', hair: '#3a2720' },
  sky: { wall: ['#dfeaf3', '#b4cbe0'], light: '#ffffff', shirt: '#d9735a', skin: '#f0c6a5', shade: '#dcae8b', hair: '#8a5a34' },
  leaf: { wall: ['#40564b', '#24352d'], light: '#7f9a86', shirt: '#e4d6b8', skin: '#8a5a3e', shade: '#744a32', hair: '#17110e' },
  night: { wall: ['#1d2436', '#0c101b'], light: '#e0a458', shirt: '#4b587c', skin: '#e3b08c', shade: '#c99672', hair: '#20242f' },
  clay: { wall: ['#8d5a4a', '#5b352c'], light: '#d99a78', shirt: '#f0e4d8', skin: '#a56f4d', shade: '#8f5d3f', hair: '#2a1a14' },
  dusk: { wall: ['#5b5478', '#322d4a'], light: '#b9a6dc', shirt: '#88b3b5', skin: '#f2d2b8', shade: '#dfb999', hair: '#c9824c' },
} as const

export type Person = keyof typeof PEOPLE

/**
 * What a camera would show, drawn: two of the rooms are light, two are dark. Its
 * colours are the picture's own, as a photo's would be.
 */
export function CameraPicture({ person = 'sand' }: { person?: Person }) {
  const { wall, light, shirt, skin, shade, hair } = PEOPLE[person]
  const long = person === 'sky' || person === 'clay' || person === 'dusk'
  return (
    <svg viewBox="0 0 320 180" preserveAspectRatio="xMidYMid slice" aria-hidden="true" data-brand-colour="">
      <defs>
        <linearGradient id={`room-${person}`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor={wall[0]} />
          <stop offset="1" stopColor={wall[1]} />
        </linearGradient>
      </defs>
      <rect width="320" height="180" fill={`url(#room-${person})`} />
      <rect x="30" y="18" width="54" height="74" rx="4" fill={light} opacity="0.55" />
      <rect x="244" y="96" width="60" height="84" rx="4" fill={wall[1]} opacity="0.7" />
      {long && <path d="M128 84c0-24 13-39 32-39s32 15 32 39c0 22 5 34 9 46h-82c4-12 9-24 9-46Z" fill={hair} />}
      <path d="M86 180c1-32 24-46 56-50h36c32 4 55 18 56 50Z" fill={shirt} />
      <path d="M147 108h26v22a13 13 0 0 1-26 0Z" fill={shade} />
      <ellipse cx="160" cy="84" rx="25" ry="31" fill={skin} />
      <path d="M134 84c-3-26 9-41 27-41 17 0 28 14 25 40-3-13-9-20-19-23-9 7-20 9-29 9-3 4-4 9-4 15Z" fill={hair} />
    </svg>
  )
}
