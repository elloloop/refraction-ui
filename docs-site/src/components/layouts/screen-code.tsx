'use client'

import { useState } from 'react'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { CodeBlock } from '../code-block'

const languages = {
  react: { name: 'React', language: 'tsx' },
  flutter: { name: 'Flutter', language: 'dart' },
}

type Platform = keyof typeof languages

/** The code of a screen, whole, for the platform that is chosen. */
export function ScreenCode({ sources }: { sources: Record<Platform, string> }) {
  const [platform, setPlatform] = useState<Platform>('react')

  return (
    <CodeBlock
      // Folded again for the other platform.
      key={platform}
      code={sources[platform]}
      language={languages[platform].language}
      fold={32}
      head={
        <SegmentedControl
          size="sm"
          aria-label="Platform"
          value={platform}
          onValueChange={(next) => setPlatform(next as Platform)}
        >
          {Object.entries(languages).map(([key, { name }]) => (
            <SegmentedControlItem key={key} value={key}>
              {name}
            </SegmentedControlItem>
          ))}
        </SegmentedControl>
      }
    />
  )
}
