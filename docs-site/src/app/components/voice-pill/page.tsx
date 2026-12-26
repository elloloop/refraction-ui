import { VoicePillExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const voicePillProps = [
  {
    name: 'label',
    type: 'string',
    description: 'The name on the pill. Required.',
  },
  {
    name: 'sub',
    type: 'string',
    description: 'A second line, such as what the speaker is doing. In Astro `subtitle` works too.',
  },
  {
    name: 'speaker',
    type: "'ai' | 'user' | string",
    default: "'ai'",
    description:
      "Who the pill stands for. It picks the initials and is read out before the name; `'user'` has a colour of its own. Any other text works too: `'guest host'` gives GH.",
  },
  {
    name: 'intensity',
    type: 'number',
    default: '0',
    description: 'How loud the voice is, from 0 to 1. The rings around the avatar grow with it; at 0 there are none.',
  },
  {
    name: 'muted',
    type: 'boolean',
    default: 'false',
    description: 'Greys the avatar, stops the rings and turns the mute button on.',
  },
  {
    name: 'onToggleMute',
    type: '() => void',
    description:
      'React only. Shows the mute button and is called when it is pressed; you change `muted`. In Astro, set `showMuteButton` and listen for the click.',
  },
  {
    name: 'position',
    type: "'bottom-center' | 'bottom-start' | 'bottom-end' | 'top-start' | 'top-center' | 'top-end' | 'left-start' | 'left-center' | 'left-end' | 'right-start' | 'right-center' | 'right-end' | 'inline'",
    default: "'bottom-center'",
    description: "Where in the window the pill floats, clear of a phone's notch and home bar. The start and the end of the top and the bottom follow the reading direction. `'inline'` leaves it in the page.",
  },
  {
    name: 'avatar',
    type: 'ReactNode',
    description: 'A picture or an icon in place of the initials. In Astro it is the slot `avatar`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the pill. In Astro it is `class`.',
  },
]

const frameworkPackages = {
  react: '@refraction-ui/react',
  astro: '@refraction-ui/astro',
}

const reactUsageCode = `import { useState } from 'react'
import { VoicePill } from '@refraction-ui/react'

export function TutorVoice({ level }: { level: number }) {
  const [muted, setMuted] = useState(false)

  return (
    <VoicePill
      label="Alex"
      sub={muted ? 'Muted' : 'Speaking'}
      intensity={level}
      muted={muted}
      onToggleMute={() => setMuted(!muted)}
    />
  )
}`

const astroUsageCode = `---
import { VoicePill } from '@refraction-ui/astro'
---

<VoicePill id="tutor" label="Alex" sub="Speaking" intensity={0.6} showMuteButton />

<script>
  // The page answers the button: mute your audio here too.
  const button = document.querySelector('#tutor button')
  button?.addEventListener('click', () => {
    const muted = button.getAttribute('aria-pressed') !== 'true'
    button.setAttribute('aria-pressed', String(muted))
  })
</script>`

const statesCode = `<VoicePill speaker="user" label="You" sub="Speaking" intensity={0.7} />

<VoicePill
  speaker="user"
  label="Ada Lovelace"
  sub="Speaking"
  intensity={0.7}
  avatar={<img src="/ada.jpg" alt="" className="size-full object-cover" />}
/>`

const brandCode = `/* Once for the whole app, or on any element around some pills. */
:root {
  --rfr-voice-pill-bg: hsl(var(--foreground));
  --rfr-voice-pill-fg: hsl(var(--background));
  --rfr-voice-pill-sub-fg: hsl(var(--background));
  --rfr-voice-pill-button-fg: hsl(var(--background));
  --rfr-voice-pill-accent: hsl(var(--category-2-wash));
  --rfr-voice-pill-accent-foreground: hsl(var(--category-2-foreground));
  --rfr-voice-pill-border-width: 0px;
  --rfr-voice-pill-radius: 0.75rem;
  --rfr-avatar-radius: 0.5rem; /* The avatar shares this one with Avatar. */
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function VoicePillPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Voice Pill</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          Shows who is speaking while people talk with a voice assistant or with each other. It floats over the page,
          its rings follow the voice, and it can carry a mute button.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Change who speaks, and mute Alex with the button on the pill. Here the pill floats in a small screen of its
          own; in an app it floats in the window.
        </p>
        <VoicePillExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={frameworkPackages} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Pass the loudness your audio meter measures as <code className={code}>intensity</code>, from 0 to 1, as often
          as it changes. The pill plays and records nothing itself.
        </p>
        <CodeBlock frameworks={{ react: reactUsageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Speakers and states</h2>
        <p className="text-sm text-muted-foreground">
          The assistant and the user have a colour each. Without a voice there are no rings, and a muted pill is grey.
          Give a picture or an icon as <code className={code}>avatar</code> to replace the initials.
        </p>
        <VoicePillExamples section="states" />
        <CodeBlock code={statesCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Position</h2>
        <p className="text-sm text-muted-foreground">
          The pill sits at the bottom centre unless you say otherwise. Use <code className={code}>inline</code> to put
          it in the page, as in the examples above.
        </p>
        <VoicePillExamples section="position" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          The pill is a status: a screen reader says who speaks, the second line and whether they are muted when one of
          them changes. The loudness is never read out. The mute button is a toggle that keeps its name, “Mute voice”. For people who asked for less motion the rings stand still.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, corners, spacing and text are custom properties. What you leave out follows the theme;{' '}
          <code className={code}>voicePillTokens</code> lists them all.
        </p>
        <VoicePillExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={voicePillProps} />
      </section>
    </div>
  )
}
