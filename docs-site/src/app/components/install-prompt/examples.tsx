'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { InstallPrompt, type InstallPromptProps } from '@refraction-ui/react-install-prompt'
import { Scenery } from '../scenery'

interface InstallPromptExamplesProps {
  section: 'basic'
}

/**
 * The banner, shown at once. Browsers offer to install only a site that can be
 * installed, so this makes the offer itself; the banner sits at the bottom of
 * the box around it instead of the window.
 */
export function ShownInstallPrompt(props: InstallPromptProps) {
  const id = React.useId()
  const storageKey = `docs-install-prompt-${id}`
  React.useEffect(() => {
    window.dispatchEvent(Object.assign(new Event('beforeinstallprompt', { cancelable: true }), { prompt() {} }))
    return () => {
      try {
        localStorage.removeItem(storageKey)
      } catch {
        // Nothing was kept.
      }
    }
  }, [storageKey])
  return <InstallPrompt delay={0} storageKey={storageKey} {...props} />
}

export function InstallPromptExamples({ section }: InstallPromptExamplesProps) {
  const [round, setRound] = React.useState(0)
  if (section !== 'basic') return null
  return (
    <div className="space-y-3">
      <div className="relative h-[26rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background [transform:translateZ(0)]">
        <div className="flex h-12 items-center gap-5 border-b border-border px-5 text-sm">
          <span className="font-semibold text-foreground">Northwind</span>
          <span className="text-foreground">Walks</span>
          <span className="text-muted-foreground">Maps</span>
          <span className="text-muted-foreground">Saved</span>
        </div>
        <Scenery wide scene="forest" className="h-40 w-full" />
        <div className="mx-auto max-w-prose space-y-2 p-5">
          <p className="text-xl font-semibold tracking-tight text-foreground">The lake path in autumn</p>
          <p className="text-sm leading-relaxed text-muted-foreground">
            Eleven kilometers through the old forest, level nearly all the way. Start early: by noon the light has left
            the water, and the last bus goes at five. There is no signal after the second bridge.
          </p>
        </div>
        <ShownInstallPrompt
          key={round}
          message="Install Northwind to read your walks and maps without a connection"
          dismissLabel="Not now"
        />
      </div>
      <Button variant="outline" size="sm" onClick={() => setRound((n) => n + 1)}>
        Show the banner again
      </Button>
    </div>
  )
}
