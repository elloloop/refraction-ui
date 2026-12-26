import { ContentProtection } from '@refraction-ui/react-content-protection'

/** What the components page shows for ContentProtection. */
export default function Preview() {
  return (
    <ContentProtection
      watermarkText="Confidential"
      className="w-full max-w-72 rounded-lg border border-border bg-card p-4"
    >
      <p className="text-sm font-semibold text-foreground">Offer to the board</p>
      <p className="mt-1.5 text-xs leading-relaxed text-muted-foreground">
        The price is firm until the end of March and includes delivery to both sites. Please keep the terms within
        this group.
      </p>
    </ContentProtection>
  )
}
