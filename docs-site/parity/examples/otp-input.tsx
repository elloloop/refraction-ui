import { OtpInput } from '@refraction-ui/react-otp-input'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <OtpInput />
      <OtpInput value="604" />
      <OtpInput value="604318" />
      <OtpInput value="111111" aria-invalid />
      <OtpInput value="604318" disabled />
      <OtpInput length={8} />
    </div>
  ),
  one: () => (
    <div className={column}>
      <OtpInput />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <OtpInput size="sm" value="12" />
      <OtpInput value="12" />
      <OtpInput size="lg" value="12" />
    </div>
  ),
  letters: () => (
    <div className={column}>
      <OtpInput type="text" length={4} />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <OtpInput value="604" />
    </div>
  ),
}
export default examples
