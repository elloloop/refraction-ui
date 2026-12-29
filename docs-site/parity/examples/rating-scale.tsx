import { RatingScale } from '@refraction-ui/react-rating-scale'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'

const examples: Examples = {
  basic: () => (
    <div className={column}>
      <RatingScale aria-label="How hard" defaultValue={3} minLabel="Easy" maxLabel="Hard" />
    </div>
  ),
  none: () => (
    <div className={column}>
      <RatingScale aria-label="How hard" />
    </div>
  ),
  small: () => (
    <div className={column}>
      <RatingScale aria-label="How hard" size="sm" defaultValue={2} minLabel="Easy" maxLabel="Hard" />
    </div>
  ),
  words: () => (
    <div className={column}>
      <RatingScale
        aria-label="Opinion"
        defaultValue={2}
        points={[
          { value: 1, label: 'Disagree' },
          { value: 2, label: 'Neutral' },
          { value: 3, label: 'Agree' },
          { value: 4, label: 'Strongly agree' },
        ]}
      />
    </div>
  ),
  ten: () => (
    <div className={column}>
      <RatingScale aria-label="Score" count={10} defaultValue={8} minLabel="Not likely" maxLabel="Very likely" />
    </div>
  ),
  disabled: () => (
    <div className={column}>
      <RatingScale aria-label="How hard" disabled defaultValue={2} minLabel="Easy" maxLabel="Hard" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <RatingScale aria-label="קושי" defaultValue={2} minLabel="קל" maxLabel="קשה" />
    </div>
  ),
}

export default examples
