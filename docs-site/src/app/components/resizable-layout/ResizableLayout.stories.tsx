import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/react-resizable-layout'
import { ResizableLayoutExamples } from './examples'

const meta: Meta<typeof ResizableLayout> = {
  title: 'Layout/ResizableLayout',
  component: ResizableLayout,
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof ResizableLayout>

export const Horizontal: Story = { render: () => <ResizableLayoutExamples section="horizontal" /> }
export const Vertical: Story = { render: () => <ResizableLayoutExamples section="vertical" /> }
/** Hide the list with the button, drag it closed, or press Enter on the divider. */
export const Collapsible: Story = { render: () => <ResizableLayoutExamples section="collapsible" /> }

const frame = 'h-48 overflow-hidden rounded-[var(--radius)] border border-border'

function Body({ children }: { children: React.ReactNode }) {
  return <div className="p-4 text-sm text-muted-foreground">{children}</div>
}

/** Two and three panes, both directions, one inside another, a wider divider, and a pane that scrolls. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-6 sm:grid-cols-2">
      <ResizableLayout defaultSizes={[35, 65]} className={frame}>
        <ResizablePane index={0} className="bg-muted">
          <Body>Files</Body>
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1}>
          <Body>Editor</Body>
        </ResizablePane>
      </ResizableLayout>

      <ResizableLayout orientation="vertical" defaultSizes={[60, 40]} className={frame}>
        <ResizablePane index={0}>
          <Body>Editor</Body>
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1} className="bg-muted">
          <Body>Terminal</Body>
        </ResizablePane>
      </ResizableLayout>

      <ResizableLayout defaultSizes={[30, 70]} className={`${frame} sm:col-span-2`}>
        <ResizablePane index={0} className="bg-muted">
          <Body>Files</Body>
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1}>
          <ResizableLayout orientation="vertical" defaultSizes={[55, 45]}>
            <ResizablePane index={0}>
              <Body>Editor</Body>
            </ResizablePane>
            <ResizableDivider index={0} />
            <ResizablePane index={1}>
              <Body>
                {['Built in 2.1 s', 'Ready on port 3000', 'Compiled / in 340 ms', 'Compiled /about in 120 ms', 'Compiled /blog in 98 ms'].map((text) => (
                  <p key={text} className="py-1 font-mono text-xs">
                    {text}
                  </p>
                ))}
              </Body>
            </ResizablePane>
          </ResizableLayout>
        </ResizablePane>
      </ResizableLayout>

      <ResizableLayout defaultSizes={[33, 34, 33]} className={`${frame} sm:col-span-2`}>
        <ResizablePane index={0}>
          <Body>One</Body>
        </ResizablePane>
        <ResizableDivider index={0} className="w-3 bg-muted" />
        <ResizablePane index={1}>
          <Body>Two</Body>
        </ResizablePane>
        <ResizableDivider index={1} className="w-3 bg-muted" />
        <ResizablePane index={2}>
          <Body>Three</Body>
        </ResizablePane>
      </ResizableLayout>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-resizable-divider-color': 'hsl(var(--primary))',
        '--rfr-resizable-divider-hover': 'hsl(var(--foreground))',
        '--rfr-resizable-divider-size': '3px',
        '--rfr-resizable-divider-size-hover': '7px',
        '--rfr-resizable-divider-extent': '16px',
      } as React.CSSProperties}
    >
      <ResizableLayout defaultSizes={[35, 65]} className={frame}>
        <ResizablePane index={0}>
          <Body>Files</Body>
        </ResizablePane>
        <ResizableDivider index={0} />
        <ResizablePane index={1}>
          <Body>Editor</Body>
        </ResizablePane>
      </ResizableLayout>
    </div>
  ),
}
