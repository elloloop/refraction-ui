'use client'
import { ContentProtection } from '@refraction-ui/react-content-protection'
interface ContentProtectionExamplesProps { section: 'basic' | 'watermark' }

const paper = 'rounded-lg border border-border bg-background p-6'

const figures = [
  { site: 'Harbour Street', visits: '18,240', sales: '€42,900' },
  { site: 'Station Square', visits: '11,075', sales: '€31,460' },
  { site: 'Old Mill', visits: '6,512', sales: '€20,180' },
]

export function ContentProtectionExamples({ section }: ContentProtectionExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-6">
        <ContentProtection watermarkText="Confidential" className={paper}>
          <h3 className="mb-2 text-base font-semibold text-foreground">Offer to the board</h3>
          <p className="max-w-prose text-sm text-muted-foreground">
            The price is firm until the end of March and includes delivery to both sites. We ask for an answer in
            writing. Until then, please keep the terms within this group.
          </p>
          <p className="mt-3 max-w-prose text-sm text-muted-foreground">
            Payment is due in two parts: half when the order is placed, half when the second site is running. Training
            for up to twenty people is part of the price.
          </p>
        </ContentProtection>
      </div>
    )
  }
  if (section === 'watermark') {
    return (
      <div className="rounded-xl border border-border bg-card p-6">
        <ContentProtection enabled={false} watermarkText="ada@example.com, 12 March 2026" className={paper}>
          <h3 className="mb-2 text-base font-semibold text-foreground">Shops in February</h3>
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-border text-muted-foreground">
                <th scope="col" className="py-2 text-start font-medium">Shop</th>
                <th scope="col" className="py-2 text-end font-medium">Visits</th>
                <th scope="col" className="py-2 text-end font-medium">Sales</th>
              </tr>
            </thead>
            <tbody>
              {figures.map(({ site, visits, sales }) => (
                <tr key={site} className="border-b border-border last:border-b-0">
                  <td className="py-2 text-foreground">{site}</td>
                  <td className="py-2 text-end tabular-nums text-foreground">{visits}</td>
                  <td className="py-2 text-end tabular-nums text-foreground">{sales}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </ContentProtection>
      </div>
    )
  }
  return null
}
