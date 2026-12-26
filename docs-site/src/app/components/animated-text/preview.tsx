import { AnimatedText } from '@refraction-ui/react-animated-text'
import { accent } from './examples'

/** What the components page shows for AnimatedText. One word, so it stands still. */
export default function Preview() {
  return (
    <p className="text-center text-2xl font-semibold leading-snug tracking-tight" style={accent}>
      Interfaces that are
      <br />
      <AnimatedText words={['accessible.']} />
    </p>
  )
}
