import { useEffect, useRef } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  EMOJI_DATA,
  EmojiPicker,
  EmojiText,
  nativeEmojiRenderer,
  type EmojiPickerProps,
} from '@refraction-ui/react-emoji-picker'

const meta: Meta<typeof EmojiPicker> = {
  title: 'Utilities/EmojiPicker',
  component: EmojiPicker,
  parameters: {
    layout: 'centered',
  },
  args: {
  },
  argTypes: {
    onSelect: { action: 'selected' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  args: {},
}

export const KeyboardUnicode: Story = {
  render: () => <EmojiText text="Keyboard 🔥 ❤️‍🔥 👨‍👩‍👧‍👦 🇬🇧 1️⃣ · fallback 👍🏽 ✈︎" />,
}

/** A picker as somebody leaves it after pressing a tab or typing in the field. */
function Used({ press, search, ...props }: EmojiPickerProps & { press?: string; search?: string }) {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (press) ref.current?.querySelector<HTMLElement>(`[aria-label="${press}"]`)?.click()
    const field = ref.current?.querySelector('input')
    if (!search || !field) return
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')?.set?.call(field, search)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  }, [press, search])
  return <EmojiPicker ref={ref} {...props} />
}

export const Everything: Story = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <EmojiPicker recentEmojis={EMOJI_DATA.people.slice(0, 10)} />
      <Used press="Food & Drink" emojiRenderer={nativeEmojiRenderer} />
      <Used press="Stickers" />
      <Used search="heart" />
      <Used search="no such emoji" />
      <Used press="Stickers" stickerSets={[{ id: 'none', label: 'A set nobody has drawn a sticker for so far', stickers: [] }]} />
      <EmojiPicker className="h-64 w-56" stickerSets={[]} emojiRenderer={nativeEmojiRenderer} />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <EmojiPicker
      className="[--rfr-emoji-picker-cell-size:3rem] [--rfr-emoji-picker-emoji-size:2rem] [--rfr-emoji-picker-field-bg:hsl(var(--muted))] [--rfr-emoji-picker-field-border:transparent] [--rfr-emoji-picker-field-height:3rem] [--rfr-emoji-picker-field-padding-x:1rem] [--rfr-emoji-picker-field-placeholder:hsl(var(--foreground)/0.7)] [--rfr-emoji-picker-field-radius:var(--radius-pill,999px)] [--rfr-emoji-picker-field-shadow:none] [--rfr-emoji-picker-height:26rem] [--rfr-emoji-picker-tab-filter:none] [--rfr-emoji-picker-tab-height:2.5rem] [--rfr-emoji-picker-width:24rem] [--rfr-menu-border:hsl(var(--foreground))] [--rfr-menu-border-width:2px] [--rfr-menu-item-bg-active:hsl(var(--muted))] [--rfr-menu-label-fg:hsl(var(--foreground))] [--rfr-menu-label-font-weight:700] [--rfr-menu-padding-x:0.5rem] [--rfr-menu-padding-y:0.5rem] [--rfr-menu-radius:1.5rem] [--rfr-menu-separator-bg:hsl(var(--foreground))] [--rfr-menu-shadow:0.375rem_0.375rem_0_hsl(var(--foreground))]"
    />
  ),
}
