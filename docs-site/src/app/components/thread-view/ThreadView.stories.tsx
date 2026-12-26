import type * as React from 'react';
import type { Meta, StoryObj } from '@storybook/react';
import { ThreadView, type MessageData } from '@refraction-ui/react-thread-view';

const meta: Meta<typeof ThreadView> = {
  title: 'Chat & AI/ThreadView',
  component: ThreadView,
  parameters: {
    layout: 'centered',
  },
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof ThreadView>;

const at = (minutes: number) => new Date(2026, 0, 15, 12, minutes);
const ada = { id: 'u1', name: 'Ada Lovelace' };
const grace = { id: 'u2', name: 'Grace Hopper' };
const portrait =
  'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="teal"/><circle cx="20" cy="16" r="7" fill="white"/><circle cx="20" cy="38" r="13" fill="white"/></svg>';

const reply = (id: string): MessageData => ({ id, content: 'Looks good.', timestamp: at(9), author: ada });

export const Default: Story = {
  args: {
    messages: [
      {
        id: '1',
        content: 'Hello, this is a test message!',
        timestamp: at(2),
        author: ada,
      },
    ],
  },
};

export const Variants: Story = {
  args: {
    messages: [
      {
        id: '2',
        content: 'This message has reactions and replies',
        timestamp: at(4),
        author: grace,
        reactions: [{ emoji: '👍', count: 1, userReacted: false }],
        replies: [reply('2a')],
      },
    ],
  },
};

const everything: MessageData[] = [
  { id: 'e1', content: 'A short one.', timestamp: at(1), author: ada },
  {
    id: 'e2',
    content:
      'A message long enough to run over several lines, so the space between them shows, and with a word nobody can break: https://docs.example.dev/guides/threads/reactions/and/replies/in/one/very/long/address\n\nA second paragraph.',
    timestamp: at(3),
    author: { ...grace, avatarUrl: portrait },
    edited: true,
  },
  {
    id: 'e3',
    content: 'Reactions: some added by the reader, some not, and one with a large count.',
    timestamp: at(5),
    author: { id: 'u3', name: 'A display name that somebody never thought would have to fit beside the time of day' },
    reactions: [
      { emoji: '👍', count: 3, userReacted: true },
      { emoji: '🎉', count: 1, userReacted: false },
      { emoji: '👀', count: 1284, userReacted: false },
    ],
    replies: [reply('e3a')],
  },
  {
    id: 'e4',
    content: 'Two files and a picture.',
    timestamp: at(8),
    author: ada,
    replies: [reply('e4a'), reply('e4b'), reply('e4c')],
    attachments: [
      { id: 'a1', name: 'thread-view-spec.pdf', url: 'https://example.com/thread-view-spec.pdf', type: 'application/pdf' },
      {
        id: 'a2',
        name: 'a-file-name-that-is-much-longer-than-the-line-it-is-shown-on-and-so-ends-in-an-ellipsis-final-v2.key',
        url: '#',
        type: 'application/octet-stream',
        size: 2_516_582,
      },
      { id: 'a3', name: 'A view', url: '/assets/scenes/scene-cafe.jpg', type: 'image/jpg' },
    ],
  },
];

/** Every part of a message, short and long; the last thread shows the Reply buttons as on a touch screen. */
export const Everything: Story = {
  render: () => (
    <div className="flex w-[640px] flex-col gap-6">
      <ThreadView messages={everything} currentUserId="u1" onReact={() => {}} onReply={() => {}} />
      <div className="[&_.group>:last-child>:last-child]:opacity-100">
        <ThreadView messages={everything.slice(0, 1).concat(everything[2])} onReact={() => {}} onReply={() => {}} />
      </div>
      {/* Shown only: nobody listens. */}
      <ThreadView messages={[everything[2]]} />
    </div>
  ),
};

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="w-[640px] [&_.group>:last-child>:last-child]:opacity-100"
      style={
        {
          '--rfr-thread-view-gap': '0.75rem',
          '--rfr-thread-view-font-size': '1rem',
          '--rfr-thread-view-line-height': '1.5rem',
          '--rfr-thread-view-meta-font-size': '0.8125rem',
          '--rfr-thread-view-author-fg': 'hsl(var(--primary-text))',
          '--rfr-thread-view-author-font-weight': '700',
          '--rfr-thread-view-avatar-size': '2.75rem',
          '--rfr-avatar-radius': '0.875rem',
          '--rfr-avatar-bg': 'hsl(var(--primary))',
          '--rfr-avatar-fg': 'hsl(var(--primary-foreground))',
          '--rfr-thread-view-reaction-radius': '0.5rem',
          '--rfr-thread-view-reaction-height': '1.75rem',
          '--rfr-thread-view-reaction-bg-pressed': 'hsl(var(--primary))',
          '--rfr-thread-view-reaction-fg-pressed': 'hsl(var(--primary-foreground))',
          '--rfr-thread-view-attachment-bg': 'hsl(var(--accent))',
          '--rfr-thread-view-attachment-bg-hover': 'hsl(var(--accent)/0.7)',
          '--rfr-thread-view-attachment-fg': 'hsl(var(--accent-foreground))',
          '--rfr-thread-view-attachment-border': 'transparent',
          '--rfr-thread-view-action-radius': '999px',
          '--rfr-thread-view-action-bg': 'hsl(var(--primary))',
          '--rfr-thread-view-action-fg': 'hsl(var(--primary-foreground))',
          '--rfr-thread-view-action-border': 'transparent',
        } as React.CSSProperties
      }
    >
      <ThreadView messages={[everything[2], everything[3]]} onReact={() => {}} onReply={() => {}} />
    </div>
  ),
};
