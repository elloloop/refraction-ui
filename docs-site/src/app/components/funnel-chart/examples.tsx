'use client'

import { FunnelChart } from '@refraction-ui/react-funnel-chart'

interface FunnelChartExamplesProps {
  section: 'basic' | 'copy'
}

const steps = [
  { id: 'visit', label: 'Visitors', description: 'Landed on the site', value: 12400 },
  { id: 'signup', label: 'Sign-ups', description: 'Created an account', value: 3100 },
  { id: 'trial', label: 'Trials', description: 'Started a free trial', value: 1180 },
  { id: 'buy', label: 'Purchases', description: 'Paid for a plan', value: 420 },
]

const germanSteps = [
  { id: 'cart', label: 'Warenkorb', description: 'Etwas in den Warenkorb gelegt', value: 8640 },
  { id: 'address', label: 'Adresse', description: 'Lieferadresse eingegeben', value: 6220 },
  { id: 'payment', label: 'Zahlung', description: 'Zahlungsart gewählt', value: 5130 },
  { id: 'order', label: 'Bestellung', description: 'Kostenpflichtig bestellt', value: 4790 },
]

const german = new Intl.NumberFormat('de-DE')

export function FunnelChartExamples({ section }: FunnelChartExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-6">
        <FunnelChart aria-label="From visit to purchase" steps={steps} />
      </div>
    )
  }

  if (section === 'copy') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-6">
        <FunnelChart
          lang="de"
          aria-label="Vom Warenkorb zur Bestellung"
          steps={germanSteps}
          formatValue={(value) => german.format(value)}
          formatPercent={(percent) => `${german.format(Math.round(percent))}\u00a0%`}
          shareLabel={(share) => `${share} vom Start`}
          conversionLabel={(percent) => `${percent} gehen weiter`}
          droppedLabel={(count) => `${count} brechen ab`}
        />
      </div>
    )
  }

  return null
}
