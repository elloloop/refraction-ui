'use client'

import { Suspense, lazy, useEffect, useState, useSyncExternalStore, type FormEvent, type MouseEvent } from 'react'
import { useTheme } from '@refraction-ui/react-theme'
import type { ScreenState } from '@/app/layouts/guides'
import { screens } from '@/app/layouts/screens.generated'
import { CSS_STORAGE_KEY } from '@/lib/before-first-paint'
import { restoreSiteTheme } from '@/lib/site-theme'
import { messageFrom, say } from './messages'

const lazyScreens = Object.fromEntries(Object.entries(screens).map(([id, load]) => [id, lazy(load)]))

const never = () => () => {}

/** The state in the address. A page is written ahead of time, when there is no address yet, in its ready state. */
function useAskedState(states: ScreenState[]) {
  const asked = useSyncExternalStore(
    never,
    () => new URLSearchParams(window.location.search).get('state') as ScreenState,
    () => 'ready' as const,
  )
  return states.includes(asked) ? asked : 'ready'
}

/** The page around the frame changes its theme, and the screen in it follows. */
function useThemeOfTheSite() {
  const { setMode } = useTheme()

  useEffect(() => {
    // Told only to the other pages of the site that are open, which a frame is one of.
    const onStorage = ({ key, newValue }: StorageEvent) => {
      if (key === CSS_STORAGE_KEY) restoreSiteTheme()
      if (key === 'rfr-theme' && (newValue === 'light' || newValue === 'dark' || newValue === 'system')) setMode(newValue)
    }
    window.addEventListener('storage', onStorage)
    return () => window.removeEventListener('storage', onStorage)
  }, [setMode])
}

/** Comes after the screen, so that its effect runs once the screen is drawn. */
function Drawn({ state }: { state: ScreenState }) {
  useEffect(() => {
    document.documentElement.style.visibility = ''
    if (window.parent !== window) say(window.parent, { screen: 'drawn', state })
  }, [state])
  return null
}

/** A link of the sample to another page leads nowhere. One to a place on the screen works. */
function stayHere(event: MouseEvent) {
  const link = (event.target as Element).closest<HTMLAnchorElement>('a[href]')
  if (link && !link.getAttribute('href')!.startsWith('#') && /^https?:$/.test(link.protocol)) event.preventDefault()
}

const sendNothing = (event: FormEvent) => event.preventDefault()

function Shown({ id, states }: { id: string; states: ScreenState[] }) {
  const Screen = lazyScreens[id]
  const asked = useAskedState(states)
  const [told, setTold] = useState<ScreenState>()
  const state = told ?? asked
  useThemeOfTheSite()

  useEffect(() => {
    const onMessage = (event: MessageEvent) => {
      const message = messageFrom(event, window.parent)
      if (message?.screen === 'show' && states.includes(message.state)) setTold(message.state)
    }
    window.addEventListener('message', onMessage)
    return () => window.removeEventListener('message', onMessage)
  }, [states])

  return (
    <div className="contents" onClick={stayHere} onSubmit={sendNothing}>
      {/* A new one for each state, or it would keep what was typed and chosen in the last. */}
      <Screen key={state} state={state} />
      <Drawn state={state} />
    </div>
  )
}

/** A layout's screen alone, in the state that the address or the page around it asks for. */
export function ScreenView(props: { id: string; states: ScreenState[] }) {
  return (
    <Suspense fallback={null}>
      <Shown {...props} />
    </Suspense>
  )
}
