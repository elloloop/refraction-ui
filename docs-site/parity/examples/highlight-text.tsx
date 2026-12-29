import { HighlightText } from '@refraction-ui/react-highlight-text'
import type { Examples } from '../main'

const column = 'flex flex-col items-start gap-4'

const examples: Examples = {
  queries: () => (
    <div className={column}>
      <HighlightText text="The new release notes are ready" query="release" />
      <HighlightText text="The new release notes are ready" query="new " />
      <HighlightText text="The new release notes are ready" query={['new', 'ready']} />
      <HighlightText text="Nothing here matches" query="zebra" />
      <HighlightText text="Banana bandana" query="ana" />
      <HighlightText text="Release notes" query={['Rel', 'ease']} />
    </div>
  ),
  options: () => (
    <div className={column}>
      <HighlightText text="Café or cafe, CAFE" query="cafe" />
      <HighlightText text="Café or cafe, CAFE" query="cafe" caseSensitive />
      <HighlightText text="Café or cafe, CAFE" query="cafe" diacriticSensitive />
      <HighlightText text="The cat will concatenate" query="cat" wholeWord />
      <HighlightText text="Straße, Ångström and naïve ŁÓDŹ" query={['angstrom', 'naive', 'lodz']} />
    </div>
  ),
  ranges: () => (
    <div className={column}>
      <HighlightText text="Grace Hopper" ranges={[{ start: 0, end: 1 }, { start: 6, end: 7 }]} />
      <HighlightText text="Grace Hopper" ranges={[{ start: -1, end: 3 }, { start: 9, end: 99 }]} />
    </div>
  ),
  wrapping: () => (
    <p className="w-56">
      <HighlightText
        text="A match that is long enough to wrap onto the next line keeps its fill on both lines."
        query="long enough to wrap onto the next line"
      />
    </p>
  ),
  sizes: () => (
    <div className={column}>
      {['text-xs', 'text-sm', 'text-2xl'].map((size) => (
        <p key={size} className={size}>
          <HighlightText text="Search the release notes" query="release" />
        </p>
      ))}
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <HighlightText text="The new release notes are ready" query="release" />
    </div>
  ),
}
export default examples
