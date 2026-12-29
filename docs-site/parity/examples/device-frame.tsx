import * as React from 'react'
import { DeviceFrame, type DeviceFrameProps } from '@refraction-ui/react-device-frame'
import type { Examples } from '../main'

const Frame = ({ scale, ...props }: DeviceFrameProps & { scale?: number }) => (
  <DeviceFrame {...props} style={{ '--rfr-device-frame-scale': scale } as React.CSSProperties}>
    <div className="px-6 pt-12">Good morning, Ada</div>
  </DeviceFrame>
)
const row = 'flex flex-wrap items-start gap-4'

const examples: Examples = {
  phones: () => (
    <div className={row}>
      <Frame scale={0.4} />
      <Frame scale={0.4} device="android-phone" />
    </div>
  ),
  tablets: () => (
    <div className={row}>
      <Frame scale={0.3} device="ipad" />
      <Frame scale={0.25} device="android-tablet" />
    </div>
  ),
  turned: () => (
    <div className={row}>
      <Frame scale={0.4} orientation="landscape" />
      <Frame scale={0.4} device="android-phone" orientation="landscape" />
      <Frame scale={0.3} device="ipad" orientation="landscape" />
    </div>
  ),
  real: () => <Frame />,
  rtl: () => <div dir="rtl" className={`${row} w-[340px]`}><Frame scale={0.4} /></div>,
}
export default examples
