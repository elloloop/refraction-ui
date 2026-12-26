'use client'

import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { useFramework, type Framework } from './framework-context'

export const frameworkNames: Record<Framework, string> = { react: 'React', astro: 'Astro' }

/** Chooses the framework of every example on the site. */
export function FrameworkTabs({
  value,
  options = ['react', 'astro'],
}: {
  value?: Framework
  options?: Framework[]
}) {
  const { framework, setFramework } = useFramework()

  return (
    <SegmentedControl
      size="sm"
      aria-label="Framework"
      value={value ?? framework}
      onValueChange={(next) => setFramework(next as Framework)}
    >
      {options.map((option) => (
        <SegmentedControlItem key={option} value={option}>
          {frameworkNames[option]}
        </SegmentedControlItem>
      ))}
    </SegmentedControl>
  )
}
