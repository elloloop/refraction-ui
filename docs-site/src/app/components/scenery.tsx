import { useId } from 'react'

/** The colours of a scene, as numbers of the theme's categories. */
const scenes = {
  dawn: { sky: [4, 3], light: 3, ridges: [4, 8, 1], sun: [214, 74, 20] },
  sea: { sky: [5, 2], light: 3, ridges: [2, 5, 5], sun: [104, 58, 16] },
  forest: { sky: [2, 3], light: 3, ridges: [6, 2, 6], sun: [236, 62, 17] },
  night: { sky: [1, 8], light: 5, ridges: [8, 1, 5], sun: [92, 52, 13] },
  dunes: { sky: [3, 7], light: 3, ridges: [3, 7, 4], sun: [168, 66, 22] },
} as const

export type Scene = keyof typeof scenes

const ridges = [
  'M0 122 C40 96 70 92 104 108 S170 142 206 116 S282 78 320 104 V240 H0Z',
  'M0 150 C36 132 60 118 96 128 S160 166 214 146 S290 122 320 136 V240 H0Z',
  'M0 176 C50 152 92 158 136 170 S230 186 320 160 V240 H0Z',
]

const hue = (n: number) => `hsl(var(--category-${n}))`

interface SceneryProps {
  scene?: Scene
  /** For a frame much wider than it is high: the middle is then between the sun and the hills. */
  wide?: boolean
  className?: string
}

/** A landscape in the colours of the theme, for where a photo would be. */
export function Scenery({ scene = 'dawn', wide = false, className = 'size-full' }: SceneryProps) {
  const id = useId()
  const { sky, light, ridges: hues, sun } = scenes[scene]
  return (
    <svg
      viewBox={`0 ${wide ? sun[1] - 76 : 0} 320 200`}
      preserveAspectRatio="xMidYMid slice"
      aria-hidden="true"
      className={`block ${className}`}
    >
      <defs>
        <linearGradient id={id} x1="0" y1="0" x2="0.35" y2="1">
          <stop offset="0" stopColor={hue(sky[0])} />
          <stop offset="0.8" stopColor={hue(sky[1])} />
        </linearGradient>
      </defs>
      <rect y="-40" width="320" height="280" fill={`url(#${id})`} />
      <circle cx={sun[0]} cy={sun[1]} r={sun[2] * 2.1} fill="#fff" fillOpacity="0.18" />
      <circle cx={sun[0]} cy={sun[1]} r={sun[2]} fill={light === 3 ? '#fff4d6' : '#eef2ff'} />
      {ridges.map((d, i) => (
        <g key={d}>
          <path d={d} fill={hue(hues[i])} />
          {/* Each ridge is darker than the one behind it. */}
          <path d={d} fill="#0b0720" fillOpacity={0.12 + i * 0.2} />
        </g>
      ))}
    </svg>
  )
}
