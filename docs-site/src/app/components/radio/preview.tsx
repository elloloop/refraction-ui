import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'

/** What the components page shows for Radio. */
export default function Preview() {
  return (
    <RadioGroup defaultValue="express" name="radio-preview" className="w-60">
      <RadioItem value="standard">Standard, 5–7 days</RadioItem>
      <RadioItem value="express">Express, 2–3 days</RadioItem>
      <RadioItem value="overnight">Overnight</RadioItem>
    </RadioGroup>
  )
}
