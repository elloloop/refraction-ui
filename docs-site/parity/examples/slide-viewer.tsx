import { SlideViewer, type SlideData } from '@refraction-ui/react-slide-viewer'
import type { Examples } from '../main'

const deck: SlideData[] = [
  { id: 'intro', type: 'intro', content: 'How a leaf turns light, water and air into sugar. Five slides, about four minutes.' },
  { id: 'light', type: 'lesson', content: 'The first step catches light and splits water. The second builds sugar.' },
  { id: 'quiz', type: 'quiz', content: 'Which gas does the leaf give off?' },
  { id: 'exercise', type: 'exercise', content: 'Put one leaf under water in the sun and one in the shade. Count the bubbles.' },
  { id: 'summary', type: 'summary', content: 'Light and water go in first, carbon dioxide after.' },
]

const long: SlideData[] = [
  { id: 'long', type: 'lesson', content: 'A leaf turns light into sugar, one step after another. '.repeat(24).trim() },
]

const examples: Examples = {
  deck: () => (
    <div className="h-80">
      <SlideViewer slides={deck} />
    </div>
  ),
  last: () => (
    <div className="h-64">
      <SlideViewer slides={deck} initialSlide={4} />
    </div>
  ),
  long: () => (
    <div className="h-64">
      <SlideViewer slides={long} />
    </div>
  ),
  empty: () => (
    <div className="h-64">
      <SlideViewer slides={[]} />
    </div>
  ),
  compact: () => (
    <div className="h-64">
      <SlideViewer slides={deck} initialSlide={2} size="compact" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="h-64">
      <SlideViewer slides={deck} initialSlide={1} />
    </div>
  ),
}
export default examples
