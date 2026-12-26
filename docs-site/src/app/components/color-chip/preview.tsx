import { ColorChip, type ColorChipCategory } from '@refraction-ui/react-color-chip'

const LINES: [speaker: string, color: ColorChipCategory, text: string][] = [
  ['Ada', 1, 'Shall we start with the agenda?'],
  ['Grace', 4, 'Yes, the compiler review first.'],
  ['Alan', 6, 'Then the release plan.'],
]

/** What the components page shows for Color Chip. */
export default function Preview() {
  return (
    <ol className="w-full max-w-[17.5rem] space-y-3.5 text-sm">
      {LINES.map(([speaker, color, text]) => (
        <li key={speaker} className="space-y-1">
          <ColorChip label={speaker} dot={color} />
          <p className="ps-0.5 text-foreground">{text}</p>
        </li>
      ))}
    </ol>
  )
}
