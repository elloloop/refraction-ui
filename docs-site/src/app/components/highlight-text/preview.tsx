import { HighlightText } from '@refraction-ui/react-highlight-text'

const results = [
  { title: 'Crème brûlée', note: 'Dessert, 45 minutes' },
  { title: 'Ice cream sandwich', note: 'Dessert, 10 minutes' },
  { title: 'Creamed spinach', note: 'Side, 20 minutes' },
]

/** What the components page shows for HighlightText. */
export default function Preview() {
  return (
    <ul className="w-full max-w-72 divide-y divide-border text-sm">
      {results.map(({ title, note }) => (
        <li key={title} className="flex items-baseline justify-between gap-4 py-2.5">
          <HighlightText text={title} query={['crea', 'crème']} className="text-foreground" />
          <span className="shrink-0 text-xs text-muted-foreground">{note}</span>
        </li>
      ))}
    </ul>
  )
}
