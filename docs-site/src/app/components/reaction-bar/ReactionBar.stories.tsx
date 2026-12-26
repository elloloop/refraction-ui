import type { Meta, StoryObj } from '@storybook/react'
import {
  ReactionBar,
  reactionTooltipContentStyles,
  type Reaction,
} from '@refraction-ui/react-reaction-bar'
import { ReactionBarExamples } from './examples'

const meta: Meta<typeof ReactionBar> = {
  title: 'Data Display/ReactionBar',
  component: ReactionBar,
}
export default meta
type Story = StoryObj<typeof ReactionBar>

export const Default: Story = {
  render: () => <ReactionBarExamples section="basic" />,
}

/**
 * Labels and who reacted (hover or Tab to a pill), a "+N" overflow past
 * three, and an add button that opens an EmojiPicker: the docs-site example.
 */
export const WorkChat: Story = {
  render: () => <ReactionBarExamples section="work-chat" />,
}

export const WithoutAddButton: Story = {
  render: () => (
    <ReactionBar
      showAddButton={false}
      onToggle={() => {}}
      reactions={[
        { emoji: '🚀', count: 12, userReacted: true },
        { emoji: '👀', count: 4, userReacted: false },
      ]}
    />
  ),
}

const reactions: Reaction[] = [
  { emoji: '👍', count: 5, userReacted: true },
  { emoji: '❤️', count: 3, userReacted: false },
  { emoji: '🎉', count: 1, userReacted: false },
  { emoji: '🚀', count: 128, userReacted: true },
  { emoji: '👀', count: 2, userReacted: false },
]

/** Every part and state side by side: yours and others', overflow, no counts, shown only, a narrow place, who reacted. */
export const Everything: Story = {
  render: () => (
    <div className="flex flex-col items-start gap-6">
      <ReactionBar reactions={reactions} onToggle={() => {}} onAddReaction={() => {}} />
      <ReactionBar reactions={reactions} maxVisible={3} onToggle={() => {}} onAddReaction={() => {}} />
      <ReactionBar reactions={[]} onAddReaction={() => {}} />
      <ReactionBar reactions={reactions} showCounts={false} onToggle={() => {}} />
      <ReactionBar reactions={reactions} />
      <div className="w-44">
        <ReactionBar reactions={reactions} onToggle={() => {}} onAddReaction={() => {}} />
      </div>
      <div className="rounded-lg bg-muted p-4">
        <ReactionBar reactions={reactions} maxVisible={2} onToggle={() => {}} onAddReaction={() => {}} />
      </div>
      <span className={`${reactionTooltipContentStyles} w-max`}>Ana, Dev and 3 others</span>
    </div>
  ),
}

/** Another product's look, made with custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div className="[--rfr-reaction-bar-bg-active-hover:hsl(var(--foreground))] [--rfr-reaction-bar-bg-active:hsl(var(--foreground))] [--rfr-reaction-bar-bg:hsl(var(--muted))] [--rfr-reaction-bar-border-active:transparent] [--rfr-reaction-bar-border:transparent] [--rfr-reaction-bar-emoji-size:1.125rem] [--rfr-reaction-bar-fg-active:hsl(var(--background))] [--rfr-reaction-bar-font-size:0.875rem] [--rfr-reaction-bar-font-weight:700] [--rfr-reaction-bar-gap:0.5rem] [--rfr-reaction-bar-height:2.25rem] [--rfr-reaction-bar-padding-x:0.75rem] [--rfr-reaction-bar-radius:0.75rem]">
      <ReactionBar reactions={reactions} maxVisible={3} onToggle={() => {}} onAddReaction={() => {}} />
    </div>
  ),
}
