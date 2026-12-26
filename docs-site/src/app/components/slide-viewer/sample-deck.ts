import type { SlideData } from '@refraction-ui/react-slide-viewer'

/** A short lesson that has a slide of every type. */
export const deck: SlideData[] = [
  {
    id: 'intro',
    type: 'intro',
    content:
      '<h2>Photosynthesis</h2><p>How a leaf turns light, water and air into sugar. Five slides, about four minutes.</p>',
  },
  {
    id: 'light',
    type: 'lesson',
    content:
      '<h2>Two steps, one leaf</h2><p>The first step catches light and splits water. The second builds sugar out of carbon dioxide.</p><ul><li>Light reactions happen in the thylakoids.</li><li>The Calvin cycle happens around them, in the stroma.</li></ul>',
  },
  {
    id: 'quiz',
    type: 'quiz',
    content:
      '<h2>Which gas does the leaf give off?</h2><ol><li>Carbon dioxide</li><li>Oxygen</li><li>Nitrogen</li></ol>',
  },
  {
    id: 'exercise',
    type: 'exercise',
    content:
      '<h2>Try it at home</h2><p>Put one leaf under water in the sun and one in the shade. Count the bubbles after ten minutes.</p>',
  },
  {
    id: 'summary',
    type: 'summary',
    content:
      '<h2>What to remember</h2><p>Light and water go in first, carbon dioxide after. Sugar stays, oxygen leaves.</p>',
  },
]
