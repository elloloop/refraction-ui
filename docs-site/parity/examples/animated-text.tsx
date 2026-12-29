import { AnimatedText, TypewriterText } from '@refraction-ui/react-animated-text'
import type { Examples } from '../main'

const column = 'flex flex-col items-start gap-4'

const examples: Examples = {
  entering: () => (
    <div className={column}>
      <AnimatedText text="This text fades in once" />
      <AnimatedText text="This text slides up once" type="slide-up" />
    </div>
  ),
  words: () => (
    <p>
      Interfaces that are <AnimatedText words={['calm.', 'accessible.', 'fast.']} interval={2000} transitionDuration={200} />
    </p>
  ),
  typewriter: () => (
    <p className="w-72">
      <TypewriterText text="Good morning. Three people replied overnight, and one of them has a question." speed={10} />
    </p>
  ),
  waiting: () => (
    <p>
      <TypewriterText text="Not typed yet" startDelay={60000} />
    </p>
  ),
  sizes: () => (
    <div className={column}>
      {['text-xs', 'text-sm', 'text-2xl'].map((size) => (
        <p key={size} className={size}>
          <AnimatedText text="Ada Lovelace wrote the first program" />
        </p>
      ))}
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <AnimatedText text="This text fades in once" />
      <TypewriterText text="This one is typed." speed={10} />
    </div>
  ),
}
export default examples
