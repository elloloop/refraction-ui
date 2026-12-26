import { MarkupText } from '@refraction-ui/react-markup-text'

const text = '@Noor Haddad the **tide table** is fixed. See `tides.ts` and https://example.com/tides'

/** What the components page shows for MarkupText. */
export default function Preview() {
  return (
    <div className="w-full max-w-72 rounded-lg border border-border bg-card p-4 text-sm leading-relaxed text-card-foreground">
      <MarkupText
        as="p"
        mode="message"
        text={text}
        mentions={[{ id: 'noor', start: 0, end: '@Noor Haddad'.length }]}
      />
    </div>
  )
}
