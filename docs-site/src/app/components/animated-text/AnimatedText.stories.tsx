import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { AnimatedText, TypewriterText } from '@refraction-ui/react-animated-text'

const meta: Meta<typeof AnimatedText> = {
  title: 'Utilities/AnimatedText',
  component: AnimatedText,
}
export default meta

export const Default: StoryObj<typeof AnimatedText> = {
  args: {
    words: ['innovative', 'beautiful', 'accessible', 'fast'],
    className: 'text-2xl font-bold',
  },
  render: (args) => <AnimatedText {...args} />
}

export const Typewriter: StoryObj<typeof TypewriterText> = {
  args: {
    text: 'Hello, welcome to Refraction UI!',
    className: 'text-lg',
  },
  render: (args) => <TypewriterText {...args} />
}

const words = ['calm.', 'beautiful.', 'accessible.', 'fast.']

/** In a heading and in running text, one word, no words, and text of more than one line. */
export const Everything = {
  render: () => (
    <div className="grid max-w-xl gap-6">
      <h2 className="text-3xl font-semibold tracking-tight">
        Interfaces that are <AnimatedText words={words} />
      </h2>
      <p>
        A sentence whose last word is one of <AnimatedText words={words} className="font-semibold" />
      </p>
      <p>
        One word stays: <AnimatedText words={['still.']} />
      </p>
      <p>
        No words leave nothing: <AnimatedText words={[]} />
      </p>
      <h2 className="text-3xl font-semibold tracking-tight">
        <TypewriterText text="Typed out, letter by letter." />
      </h2>
      <p className="w-60">
        <TypewriterText text="A longer text takes its room from the start, so no word jumps to the next line half typed." />
      </p>
      <p className="w-60">
        <AnimatedText text="A text that slides up from half of its own height, over as many lines as it needs." type="slide-up" />
      </p>
      <p>
        <AnimatedText text="And one that fades in, slowly." duration={2000} />
      </p>
      <p className="text-muted-foreground">
        <TypewriterText text="It has not begun yet, and its cursor blinks." startDelay={2 ** 31 - 1} />
      </p>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid gap-6 text-3xl font-semibold tracking-tight"
      style={{
        '--rfr-animated-text-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-animated-text-cursor-fg': 'hsl(var(--primary))',
        '--rfr-animated-text-cursor-width': '0.5em',
        '--rfr-animated-text-cursor-duration': '600ms',
        '--rfr-animated-text-slide-distance': '100%',
        '--rfr-animated-text-curve': 'cubic-bezier(0.3, 1.4, 0.6, 1)',
      } as React.CSSProperties}
    >
      <p>
        Interfaces that are <AnimatedText words={words} />
      </p>
      <TypewriterText text="A block for a cursor." />
      <AnimatedText text="A spring in its step." type="slide-up" duration={700} />
    </div>
  ),
}
