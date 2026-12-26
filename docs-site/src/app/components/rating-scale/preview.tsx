import { RatingScale } from '@refraction-ui/react-rating-scale'

/** What the components page shows for Rating Scale. */
export default function Preview() {
  return (
    <div className="w-60 space-y-3">
      <p className="text-sm font-medium text-foreground">How sure are you of this?</p>
      <RatingScale aria-label="How sure are you of this?" defaultValue={4} />
      <div className="flex justify-between text-xs text-muted-foreground">
        <span>Not sure</span>
        <span>Certain</span>
      </div>
    </div>
  )
}
