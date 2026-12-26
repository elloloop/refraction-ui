import type { CSSProperties } from 'react'
import { Mascot } from '@refraction-ui/react-mascot'

export default { title: 'Components/Mascot', component: Mascot }

const moods = ['happy', 'think', 'wave'] as const
const sizes = ['sm', 'md', 'lg', 'xl'] as const

export const Everything = {
  render: () => (
    <div className="flex flex-col gap-8">
      <div className="flex flex-wrap items-end gap-8">
        {moods.map((mood) => (
          <Mascot key={mood} mood={mood} size="lg" />
        ))}
      </div>
      <div className="flex flex-wrap items-end gap-8">
        {sizes.map((size) => (
          <Mascot key={size} size={size} animation="float" />
        ))}
      </div>
      <div className="flex flex-wrap items-end gap-8">
        <Mascot mood="wave" animation="bounce" />
        <Mascot mood="think" animate={false} />
        <div className="flex w-20 rounded-[var(--card-radius)] bg-muted p-2">
          <Mascot size="xl" aria-label="A mascot in a narrow box" />
        </div>
      </div>
    </div>
  ),
}

/** One brand in every mood, from custom properties around the mascots. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-end gap-8"
      style={
        {
          '--rfr-mascot-shell-bg': 'hsl(var(--primary))',
          '--rfr-mascot-shell-rim-bg': 'color-mix(in srgb, hsl(var(--primary)), black 30%)',
          '--rfr-mascot-scute-bg': 'color-mix(in srgb, hsl(var(--primary)), white 45%)',
          '--rfr-mascot-scute-alt-bg': 'color-mix(in srgb, hsl(var(--primary)), white 25%)',
          '--rfr-mascot-skin-bg': '#f6d9b8',
          '--rfr-mascot-back-leg-bg': '#dcb68c',
          '--rfr-mascot-belly-bg': '#fff4e4',
          '--rfr-mascot-leaf-bg': '#ff9f6b',
          '--rfr-mascot-cheek-bg': '#f08a7a',
          '--rfr-mascot-border': '#3a2a20',
          '--rfr-mascot-pupil-bg': '#3a2a20',
          '--rfr-mascot-border-width': '4px',
          '--rfr-mascot-width': '11rem',
        } as CSSProperties
      }
    >
      {moods.map((mood) => (
        <Mascot key={mood} mood={mood} />
      ))}
    </div>
  ),
}
