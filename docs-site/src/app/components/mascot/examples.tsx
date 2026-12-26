'use client'

import type { CSSProperties } from 'react'
import { Mascot } from '@refraction-ui/react-mascot'

interface MascotExamplesProps {
  section: 'moods' | 'animations' | 'sizes' | 'brand'
}

const moods = ['happy', 'think', 'wave'] as const
const animations = ['none', 'float', 'bounce'] as const
const sizes = ['sm', 'md', 'lg', 'xl'] as const

const caption = 'text-xs text-muted-foreground font-medium'
const frame = 'flex flex-wrap items-end gap-10 rounded-xl border border-border bg-card p-8 text-card-foreground'
const cell = 'flex flex-col items-center gap-2.5'

const brand = {
  '--rfr-mascot-shell-bg': 'hsl(var(--primary))',
  '--rfr-mascot-shell-rim-bg': 'color-mix(in srgb, hsl(var(--primary)), black 30%)',
  '--rfr-mascot-scute-bg': 'color-mix(in srgb, hsl(var(--primary)), white 45%)',
  '--rfr-mascot-scute-alt-bg': 'color-mix(in srgb, hsl(var(--primary)), white 25%)',
} as CSSProperties

export function MascotExamples({ section }: MascotExamplesProps) {
  if (section === 'moods') {
    return (
      <div className={frame}>
        {moods.map((mood) => (
          <div key={mood} className={cell}>
            <Mascot mood={mood} />
            <span className={caption}>{mood}</span>
          </div>
        ))}
      </div>
    )
  }

  if (section === 'animations') {
    return (
      <div className={frame}>
        {animations.map((animation) => (
          <div key={animation} className={cell}>
            <Mascot animation={animation} />
            <span className={caption}>{animation}</span>
          </div>
        ))}
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className={frame}>
        {sizes.map((size) => (
          <div key={size} className={cell}>
            <Mascot size={size} />
            <span className={caption}>{size}</span>
          </div>
        ))}
      </div>
    )
  }

  return (
    <div className={frame} style={brand}>
      {moods.map((mood) => (
        <Mascot key={mood} mood={mood} />
      ))}
    </div>
  )
}
