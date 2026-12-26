import type * as React from 'react'
import { EditorStatusBar } from '@refraction-ui/react-editor-status-bar'
import { EditorPane, EditorStatusBarExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Editors & IDE/EditorStatusBar' }
export default meta

export const Live = {
  render: () => <EditorStatusBarExamples section="live" />,
}

export const OwnSegments = {
  render: () => <EditorStatusBarExamples section="segments" />,
}

function Bar({ width = 'w-full' }: { width?: string }) {
  return (
    <div className={width}>
      <EditorPane code={'print("hello")'}>
        <EditorStatusBar
          line={1}
          col={15}
          indentation="Spaces: 4"
          language="Python 3.11.4"
          encoding="UTF-8"
          eol="LF"
          status="Auto-saved"
        />
      </EditorPane>
    </div>
  )
}

/** Every tone on both sides; then the same bar in narrower places, where whole segments give way, the right ones first. */
export const Everything = {
  render: () => (
    <div className="grid gap-8">
      <EditorPane code={'print("hello")'}>
        <EditorStatusBar
          segments={(['left', 'right'] as const).flatMap((align) =>
            (['accent', 'default', 'muted'] as const).map((tone) => ({
              id: `${align}-${tone}`,
              label: `${tone[0].toUpperCase()}${tone.slice(1)}`,
              align,
              tone,
            })),
          )}
        />
      </EditorPane>
      <Bar />
      <Bar width="w-[28rem]" />
      <Bar width="w-80" />
      <Bar width="w-48" />
    </div>
  ),
}

/** Another look, from custom properties alone: a taller bar in the brand's color, and one without a fill. */
export const Branded = {
  render: () => (
    <div className="grid gap-8">
      <div
        style={
          {
            '--rfr-editor-status-bar-bg': 'hsl(var(--primary))',
            '--rfr-editor-status-bar-border': 'transparent',
            '--rfr-editor-status-bar-height': '2rem',
            '--rfr-editor-status-bar-segment-fg': 'hsl(var(--primary-foreground))',
            '--rfr-editor-status-bar-segment-muted-fg': 'hsl(var(--primary-foreground))',
            '--rfr-editor-status-bar-segment-accent-fg': 'hsl(var(--primary-foreground))',
          } as React.CSSProperties
        }
      >
        <Bar />
      </div>
      <div
        style={
          {
            '--rfr-editor-status-bar-bg': 'transparent',
            '--rfr-editor-status-bar-padding-x': '1rem',
            '--rfr-editor-status-bar-segment-gap': '1.5rem',
            '--rfr-editor-status-bar-segment-accent-fg': 'hsl(var(--success-text))',
          } as React.CSSProperties
        }
      >
        <Bar />
      </div>
    </div>
  ),
}
