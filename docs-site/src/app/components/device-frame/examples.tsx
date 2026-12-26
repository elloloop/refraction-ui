'use client'

import type * as React from 'react'
import { DeviceFrame } from '@refraction-ui/react-device-frame'
import { Face, Glyph, type GlyphName } from '../cast'
import { Scenery } from '../scenery'

interface DeviceFrameExamplesProps {
  section: 'basic' | 'landscape'
}

const PLANS = [
  { name: 'Water the plants', when: 'Before work', done: true },
  { name: 'Lunch with Sam', when: '12:30' },
  { name: 'Return the library books', when: 'By six' },
  { name: 'Pick up the bread', when: 'On the way home' },
  { name: 'Call the dentist', when: 'Any time' },
  { name: 'Pack for the weekend', when: 'After dinner' },
  { name: 'Write to the neighbors', when: 'Before ten' },
  { name: 'Read two chapters', when: 'In bed' },
]

const LATER = [
  { name: 'Train to the coast', when: 'Friday, 17:20' },
  { name: 'Walk along the bay', when: 'Saturday' },
  { name: 'Dinner at the harbor', when: 'Saturday, 19:00' },
  { name: 'Train home', when: 'Sunday, 16:05' },
]

const TABS: { name: string; glyph: GlyphName }[] = [
  { name: 'Today', glyph: 'check' },
  { name: 'Calendar', glyph: 'calendar' },
  { name: 'Lists', glyph: 'folder' },
  { name: 'People', glyph: 'people' },
]

/** Half its size, or any other part of it. */
export function scaled(scale: number) {
  return { '--rfr-device-frame-scale': scale } as React.CSSProperties
}

function StatusBar() {
  return (
    <div className="flex h-12 shrink-0 items-center justify-between px-8 text-base font-semibold">
      <span>9:41</span>
      <span className="h-3.5 w-7 rounded-sm border-2 border-current p-0.5">
        <span className="block h-full w-3/4 bg-current" />
      </span>
    </div>
  )
}

function Plans({ plans }: { plans: { name: string; when: string; done?: boolean }[] }) {
  return (
    <ul className="divide-y divide-border">
      {plans.map((plan) => (
        <li key={plan.name} className="flex items-center gap-4 py-3.5">
          <span
            className={`grid size-6 shrink-0 place-items-center rounded-full border-2 ${
              plan.done ? 'border-primary bg-primary text-primary-foreground' : 'border-muted-foreground/50'
            }`}
          >
            {plan.done && <Glyph name="check" className="size-4" />}
          </span>
          <span className="min-w-0">
            <span className={`block truncate text-lg font-medium ${plan.done ? 'text-muted-foreground line-through' : ''}`}>
              {plan.name}
            </span>
            <span className="block truncate text-base text-muted-foreground">{plan.when}</span>
          </span>
        </li>
      ))}
    </ul>
  )
}

function Heading() {
  return (
    <div className="flex items-center justify-between">
      <div>
        <p className="text-base text-muted-foreground">Thursday</p>
        <p className="text-3xl font-semibold tracking-tight">Today</p>
      </div>
      <Face who="ada" size="lg" />
    </div>
  )
}

function Next() {
  return (
    <div className="rounded-lg bg-primary p-5 text-primary-foreground">
      <p className="text-base">Next</p>
      <p className="text-xl font-semibold">Swimming at ten</p>
      <p className="mt-1 text-base">Harbor pool, 45 minutes</p>
    </div>
  )
}

interface TodayScreenProps {
  /** On its side: a phone keeps clear of the notch, a tablet has less height. */
  turned?: boolean
  /** Two columns, for a screen with the room. */
  tablet?: boolean
}

/** A small app, drawn in the colors of the theme. */
export function TodayScreen({ turned = false, tablet = false }: TodayScreenProps) {
  if (turned && !tablet) {
    return (
      <div className="grid h-full grid-cols-2 gap-10 pb-8 pl-14 pr-10 pt-8">
        <div className="space-y-6">
          <Heading />
          <Next />
        </div>
        <Plans plans={PLANS.slice(0, 4)} />
      </div>
    )
  }

  return (
    <div className="flex h-full flex-col">
      <StatusBar />
      <div className={`min-h-0 flex-1 overflow-hidden pt-4 ${tablet ? 'px-10' : 'px-6'}`}>
        <Heading />
        <div className={tablet ? 'mt-8 grid grid-cols-2 gap-10' : 'mt-6'}>
          <div className="space-y-4">
            <Next />
            <Plans plans={tablet && !turned ? PLANS : PLANS.slice(0, 5)} />
          </div>
          {tablet && (
            <div className="space-y-4">
              <Scenery scene="sea" className={`w-full rounded-lg ${turned ? 'h-48' : 'h-96'}`} />
              <p className="pt-2 text-xl font-semibold">Later this week</p>
              <Plans plans={turned ? LATER.slice(0, 3) : LATER} />
            </div>
          )}
        </div>
      </div>
      <div className="grid shrink-0 grid-cols-4 border-t border-border px-4 pb-7 pt-3">
        {TABS.map((tab, at) => (
          <span
            key={tab.name}
            className={`flex flex-col items-center gap-1 text-sm font-medium ${at === 0 ? 'text-primary' : 'text-muted-foreground'}`}
          >
            <Glyph name={tab.glyph} className="size-6" />
            {tab.name}
          </span>
        ))}
      </div>
    </div>
  )
}

/** A photo over the whole screen, which a phone on its side is good for. */
function PhotoScreen() {
  return (
    <div className="relative h-full text-background dark:text-foreground">
      <Scenery scene="dunes" wide className="absolute inset-0 size-full" />
      <div className="absolute inset-x-0 bottom-0 bg-gradient-to-t from-foreground/70 to-transparent pb-8 pl-14 pr-10 pt-16 dark:from-background/70">
        <p className="text-3xl font-semibold tracking-tight">Red dunes at dusk</p>
        <p className="mt-1 text-lg">12 of 48, taken on Saturday</p>
      </div>
    </div>
  )
}

function Labelled({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <figure className="space-y-3">
      {children}
      <figcaption className="text-xs text-muted-foreground">{label}</figcaption>
    </figure>
  )
}

export function DeviceFrameExamples({ section }: DeviceFrameExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="overflow-x-auto rounded-lg border border-border bg-card p-8">
        <div className="mx-auto flex w-max items-end gap-8">
          <Labelled label="iPhone">
            <DeviceFrame device="iphone" aria-label="A list of plans for today on an iPhone" style={scaled(0.5)}>
              <TodayScreen />
            </DeviceFrame>
          </Labelled>
          <Labelled label="Android phone">
            <DeviceFrame
              device="android-phone"
              aria-label="The same list on an Android phone"
              style={scaled(0.5)}
            >
              <TodayScreen />
            </DeviceFrame>
          </Labelled>
          <Labelled label="iPad">
            <DeviceFrame device="ipad" aria-label="The same app in two columns on an iPad" style={scaled(0.4)}>
              <TodayScreen tablet />
            </DeviceFrame>
          </Labelled>
        </div>
      </div>
    )
  }

  if (section === 'landscape') {
    return (
      <div className="overflow-x-auto rounded-lg border border-border bg-card p-8">
        <div className="mx-auto flex w-max items-end gap-8">
          <Labelled label="iPhone">
            <DeviceFrame
              device="iphone"
              orientation="landscape"
              aria-label="A photo of dunes over the whole screen of an iPhone on its side"
              style={scaled(0.45)}
            >
              <PhotoScreen />
            </DeviceFrame>
          </Labelled>
          <Labelled label="Android tablet">
            <DeviceFrame
              device="android-tablet"
              orientation="landscape"
              aria-label="Plans for today and later this week on an Android tablet on its side"
              style={scaled(0.275)}
            >
              <TodayScreen tablet turned />
            </DeviceFrame>
          </Labelled>
        </div>
      </div>
    )
  }

  return null
}
