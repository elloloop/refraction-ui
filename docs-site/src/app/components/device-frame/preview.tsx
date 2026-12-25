import type * as React from 'react'
import { DeviceFrame } from '@refraction-ui/react-device-frame'
import { Scenery, type Scene } from '../scenery'

const scaled = (scale: number) => ({ '--rfr-device-frame-scale': scale }) as React.CSSProperties

/** What the components page shows for DeviceFrame: the weather, on two screens. */
export default function Preview() {
  return (
    <div className="flex items-end justify-center gap-4">
      <DeviceFrame device="ipad" style={scaled(0.18)}>
        <Weather scene="dawn" degrees="21°" place="North bay" />
      </DeviceFrame>
      <DeviceFrame device="iphone" style={scaled(0.2)}>
        <Weather scene="night" degrees="9°" place="Red dunes" />
      </DeviceFrame>
    </div>
  )
}

/** The type is huge, because the screen is shown at a fifth of its size. */
function Weather({ scene, degrees, place }: { scene: Scene; degrees: string; place: string }) {
  return (
    <div className="relative h-full overflow-hidden text-background dark:text-foreground">
      <Scenery scene={scene} className="absolute inset-0 size-full" />
      <div className="absolute inset-x-0 bottom-20 px-10">
        <p className="text-[9rem] font-semibold leading-none tracking-tight">{degrees}</p>
        <p className="mt-4 text-[3.25rem] font-medium leading-none">{place}</p>
      </div>
    </div>
  )
}
