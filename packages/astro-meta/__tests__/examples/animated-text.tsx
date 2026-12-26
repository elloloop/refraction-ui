import { AnimatedText, TypewriterText } from '@refraction-ui/react-animated-text'

// It is compared as it stands before the first letter.
export const typewriter = <TypewriterText text="Ship it on Friday" speed={20} startDelay={3000} />

export const comesIn = <AnimatedText text="All done" type="slide-up" duration={100} />

export const fadesIn = <AnimatedText text="All done" />
