import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { CommandInput } from '@refraction-ui/react-command-input'
import { OpenMention, SuggestingInput } from './examples'

const meta: Meta<typeof CommandInput> = {
  title: 'Inputs/CommandInput',
  component: CommandInput,
  argTypes: {},
}

export default meta

type Story = StoryObj<typeof CommandInput>

export const Mentions: Story = {
  render: (args) => (
    <div className="max-w-md">
      <SuggestingInput aria-label="Comment" placeholder="Write a comment…" triggers={[{ char: '@' }]} {...args} />
    </div>
  ),
}

export const Commands: Story = {
  render: (args) => (
    <div className="max-w-md">
      <SuggestingInput aria-label="Task" placeholder="Add a task…" triggers={[{ char: '/' }, { char: '#' }]} {...args} />
    </div>
  ),
}

/** Empty, one line, many lines, a word too long for it, invalid, disabled, and with what it lists open. */
export const Everything: Story = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-6 sm:grid-cols-2">
      <CommandInput aria-label="Empty" placeholder="Write a comment…" />
      <CommandInput aria-label="One line" value="Thanks, that works for me." />
      <CommandInput
        aria-label="Many lines"
        value={'The plan is ready for review. Please read the second part first, it changed the most.\n\nWe can talk about the rest tomorrow.'}
      />
      <CommandInput aria-label="A long word" value="https://example.com/workspaces/quarterly-planning-documents-and-everything-linked-from-them" />
      <div className="space-y-1.5">
        <CommandInput aria-label="Invalid" aria-invalid="true" aria-describedby="command-input-invalid" value="Assign to @nobody" />
        <p id="command-input-invalid" className="text-xs text-[hsl(var(--destructive-text,var(--destructive)))]">Nobody by that name is in this project.</p>
      </div>
      <CommandInput aria-label="Disabled" disabled value="Comments are closed." />
      <OpenMention />
    </div>
  ),
}

/** A brand's own field, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-sm"
      style={{
        '--rfr-command-input-bg': 'hsl(var(--foreground))',
        '--rfr-command-input-fg': 'hsl(var(--background))',
        '--rfr-command-input-border': 'hsl(var(--foreground))',
        '--rfr-command-input-border-width': '2px',
        '--rfr-command-input-radius': '0px',
        '--rfr-command-input-shadow': 'none',
        '--rfr-command-input-height': '3.5rem',
        '--rfr-command-input-padding-x': '1.25rem',
        '--rfr-command-input-font-size': '1rem',
      } as React.CSSProperties}
    >
      <CommandInput aria-label="Message" value="Ship it with @grace" />
    </div>
  ),
}
