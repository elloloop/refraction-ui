'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { LinkPreview, type LinkPreviewImage } from '@refraction-ui/react-link-preview'
import { cast, Face } from '../cast'

interface LinkPreviewExamplesProps {
  section: 'full' | 'compact' | 'dismissible' | 'fallbacks' | 'message'
}

const OG_WIDTH = 1200
const OG_HEIGHT = 630

/** A small landscape, so that the examples need no picture from the network. Its colors are those of a photo, not of the theme. */
function picture(sky: [string, string], sun: string, hills: [string, string, string]): LinkPreviewImage {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${OG_WIDTH} ${OG_HEIGHT}" preserveAspectRatio="xMidYMid slice"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${sky[0]}"/><stop offset="1" stop-color="${sky[1]}"/></linearGradient></defs><rect width="1200" height="630" fill="url(#g)"/><circle cx="700" cy="230" r="70" fill="${sun}"/><path d="M0 400C160 300 300 300 440 380S760 470 900 350 1120 280 1200 330V630H0Z" fill="${hills[0]}"/><path d="M0 480C180 410 320 440 480 500S800 560 960 470 1140 410 1200 430V630H0Z" fill="${hills[1]}"/><path d="M0 560C240 500 420 520 640 570S1000 600 1200 530V630H0Z" fill="${hills[2]}"/></svg>`
  return {
    src: `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`,
    width: OG_WIDTH,
    height: OG_HEIGHT,
  }
}

function demoIcon(letter: string, color: string): string {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="8" fill="${color}"/><text x="16" y="22" text-anchor="middle" font-family="system-ui, sans-serif" font-size="18" font-weight="700" fill="white">${letter}</text></svg>`
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`
}

export const release = {
  url: 'https://walks.example.com/lake-path',
  siteName: 'Example Walks',
  siteIcon: demoIcon('W', '#0f766e'),
  title: 'The lake path in autumn',
  description:
    'Eleven kilometers through the old forest, level nearly all the way. Start early: by noon the light has left the water.',
  image: picture(['#fcd9a8', '#fdf1dc'], '#fb923c', ['#5eaaa0', '#2f7f78', '#134e4a']),
}

export const article = {
  url: 'https://news.example.org/2026/10/night-trains',
  siteName: 'Example News',
  siteIcon: demoIcon('N', '#b91c1c'),
  title: 'Night trains are back, and full',
  description: 'Four new lines open this winter.',
  image: picture(['#1e1b4b', '#6d5bb0'], '#fef3c7', ['#4c3f91', '#312a6b', '#1b1740']),
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-6 sm:p-8'

export function LinkPreviewExamples({ section }: LinkPreviewExamplesProps) {
  if (section === 'full') {
    return (
      <div className={frame}>
        <LinkPreview {...release} />
      </div>
    )
  }

  if (section === 'compact') {
    return (
      <div className={`${frame} space-y-3`}>
        <LinkPreview {...release} variant="compact" />
        <LinkPreview {...article} variant="compact" />
      </div>
    )
  }

  if (section === 'dismissible') return <DismissibleExample />

  if (section === 'fallbacks') {
    return (
      <div className={`${frame} space-y-3`}>
        <LinkPreview
          url="https://help.example.com/tickets"
          siteName="Example Help"
          title="Change or return a ticket"
          description="Until one hour before the train leaves."
        />
        <LinkPreview url="https://example.com/timetable" variant="compact" />
      </div>
    )
  }

  if (section === 'message') return <MessageExample />

  return null
}

function DismissibleExample() {
  const [shown, setShown] = React.useState(true)
  return (
    <div className={`${frame} flex min-h-[9.625rem] items-center`}>
      {shown ? (
        <LinkPreview {...article} variant="compact" className="flex-1" onDismiss={() => setShown(false)} />
      ) : (
        <Button variant="outline" size="sm" onClick={() => setShown(true)}>
          Show it again
        </Button>
      )}
    </div>
  )
}

function MessageExample() {
  const [shown, setShown] = React.useState(true)
  const linkRef = React.useRef<HTMLAnchorElement>(null)
  // The button leaves with the preview, so the focus goes to the link in the message.
  const remove = () => {
    setShown(false)
    linkRef.current?.focus()
  }
  return (
    <div className={`${frame} space-y-6`}>
      <div className="flex max-w-lg gap-3">
        <Face who="ada" size="sm" />
        <div className="min-w-0 flex-1 space-y-2">
          <p className="text-sm text-foreground">
            <span className="font-semibold">{cast.ada}</span>{' '}
            <span className="text-xs text-muted-foreground">10:42</span>
          </p>
          <p className="text-sm text-foreground">
            Shall we do this one on Saturday?{' '}
            <a
              ref={linkRef}
              href={release.url}
              target="_blank"
              rel="noopener noreferrer nofollow"
              className="break-words text-primary-text underline underline-offset-2"
            >
              walks.example.com/lake-path
            </a>
          </p>
          {shown ? <LinkPreview {...release} onDismiss={remove} /> : null}
        </div>
      </div>
      <div className="flex max-w-lg gap-3">
        <Face who="alan" size="sm" />
        <div className="min-w-0 flex-1 space-y-2">
          <p className="text-sm text-foreground">
            <span className="font-semibold">{cast.alan}</span>{' '}
            <span className="text-xs text-muted-foreground">10:45</span>
          </p>
          <p className="text-sm text-foreground">Yes! There is a train at 8:10.</p>
        </div>
      </div>
    </div>
  )
}
