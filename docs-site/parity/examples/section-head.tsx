import { SectionHead } from '@refraction-ui/react-section-head'
import type { Examples } from '../main'

const lede = 'Write a lesson, try it yourself and hand it to your class.'
const long = 'Everything that happened in your workspace since the beginning of the year, in one place'
const longLede =
  'Read what changed, who changed it and when, then decide what to do next. Older entries stay here for as long as the workspace does, and nothing is ever removed without a note.'

const examples: Examples = {
  centered: () => <SectionHead kicker="How it works" title="Three steps to your first lesson" lede={lede} />,
  start: () => <SectionHead align="left" kicker="How it works" title="Three steps to your first lesson" lede={lede} />,
  'title-only': () => <SectionHead title="Questions people ask" />,
  long: () => <SectionHead kicker="Everything that changed in your workspace" title={long} lede={longLede} />,
  'kicker-and-title': () => <SectionHead align="left" kicker="Pricing" title="One price for the whole school" />,
  stacked: () => (
    <div>
      <SectionHead align="left" title="First section" lede="The words below the first heading." />
      <SectionHead align="left" title="Second section" lede="The words below the second heading." />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <SectionHead align="left" kicker="How it works" title="Three steps to your first lesson" lede={lede} />
    </div>
  ),
}
export default examples
