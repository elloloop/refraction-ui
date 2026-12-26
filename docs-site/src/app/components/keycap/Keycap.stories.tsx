import type * as React from 'react'
import { Keycap, KeyLegend } from '@refraction-ui/react-keycap'
import { KeycapExamples } from './examples'

const meta = { title: 'Data Display/Keycap' }
export default meta

export const Basic = { render: () => <KeycapExamples section="basic" /> }
export const Sizes = { render: () => <KeycapExamples section="sizes" /> }
export const States = { render: () => <KeycapExamples section="states" /> }
export const Legends = { render: () => <KeycapExamples section="legends" /> }
export const Platforms = { render: () => <KeycapExamples section="platforms" /> }
export const InlineInASentence = { render: () => <KeycapExamples section="inline" /> }
export const HoldToTalk = { render: () => <KeycapExamples section="hold" /> }

const SIZES = ['sm', 'md', 'lg'] as const
const KEYS = ['Mod', 'Alt', 'Ctrl', 'Shift', 'Enter', 'Escape', 'Backspace', 'Tab', 'ArrowUp', 'K', '1', '?']

function Keys() {
  return (
    <>
      {SIZES.map((size) => (
        <div key={size} className="flex flex-wrap items-center gap-2">
          <Keycap size={size} legend="K" />
          <Keycap size={size} legend="Mod" platform="mac" />
          <Keycap size={size} legend={<KeyLegend word="Option" side="right" platform="mac" />} />
          <Keycap size={size} legend={<KeyLegend word="Shift" show="both" platform="mac" />} />
          <Keycap size={size} legend="K" pressed />
          <Keycap size={size} legend="K" highlighted />
          <Keycap size={size} legend="K" pressed highlighted />
        </div>
      ))}
    </>
  )
}

/** Every size in every state, the glyphs and words of both platforms, a wide key, artwork, and keys in a line of text. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <div className="space-y-4"><Keys /></div>
      <div className="space-y-3">
        <div className="flex flex-wrap items-center gap-2">
          {KEYS.map((key) => <Keycap key={key} legend={key} platform="mac" />)}
          <Keycap legend="Space" minWidth="6rem" platform="mac" />
        </div>
        <div className="flex flex-wrap items-center gap-2">
          {KEYS.map((key) => <Keycap key={key} legend={key} platform="windows" />)}
          <Keycap legend="Space" minWidth="6rem" platform="windows" />
        </div>
      </div>
      <div className="flex flex-wrap items-center gap-2">
        <Keycap legend={<KeyLegend word="Option" show="word" platform="mac" />} />
        <Keycap legend={<KeyLegend word="Option" show="both" side="left" platform="mac" />} />
        <Keycap
          legend={
            <KeyLegend
              word="Fn"
              icon={
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} aria-hidden="true">
                  <circle cx="12" cy="12" r="10" />
                  <path d="M2 12h20M12 2a15 15 0 0 1 0 20M12 2a15 15 0 0 0 0 20" />
                </svg>
              }
            />
          }
        />
        <Keycap legend="Fn" semanticLabel="Function key" />
      </div>
      <p className="max-w-md text-base leading-relaxed">
        Hold <Keycap size="sm" legend={<KeyLegend word="Option" side="right" platform="mac" />} /> to dictate, or press{' '}
        <Keycap size="sm" legend="Mod" platform="windows" /> <Keycap size="sm" legend="K" /> to open the command menu.
      </p>
      <div className="flex flex-wrap items-center gap-2 rounded-lg bg-muted p-4">
        <Keycap legend="Mod" platform="mac" />
        <Keycap legend="K" pressed />
        <Keycap legend="K" highlighted />
      </div>
    </div>
  ),
}

/** A brand's own keys, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="space-y-4"
      style={
        {
          '--rfr-keycap-radius': '0.5rem',
          '--rfr-keycap-lip-width': '3px',
          '--rfr-keycap-bg': 'hsl(var(--foreground))',
          '--rfr-keycap-bg-pressed': 'hsl(var(--foreground) / 0.85)',
          '--rfr-keycap-fg': 'hsl(var(--background))',
          '--rfr-keycap-border': 'hsl(var(--muted-foreground))',
          '--rfr-keycap-side-fg': 'hsl(var(--background))',
          '--rfr-keycap-font-family': 'var(--font-mono)',
        } as React.CSSProperties
      }
    >
      <Keys />
    </div>
  ),
}
