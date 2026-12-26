'use client'

import { OtpInput } from '@refraction-ui/react-otp-input'

/** What the components page shows for OtpInput: a code, half typed in. */
export default function Preview() {
  return (
    <div className="flex w-full max-w-[17rem] flex-col items-center gap-3 text-center">
      <div>
        <p className="text-sm font-medium text-foreground">Check your phone</p>
        <p className="mt-1 text-xs text-muted-foreground">Enter the code we sent you.</p>
      </div>
      <OtpInput value="604" />
    </div>
  )
}
