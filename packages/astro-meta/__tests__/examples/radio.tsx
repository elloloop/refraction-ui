import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'

/** A question nobody has answered yet, with its error. */
export default (
  <div>
    <p id="radio-delivery">Delivery</p>
    <RadioGroup aria-labelledby="radio-delivery" aria-describedby="radio-delivery-error" aria-invalid="true" name="delivery">
      <RadioItem value="standard">Standard</RadioItem>
      <RadioItem value="express">Express</RadioItem>
    </RadioGroup>
    <p id="radio-delivery-error">Choose how it should reach you.</p>
  </div>
)
