import type { Device } from './fit'

const block = 'rounded-sm bg-muted'

/** The outline of a screen, until the screen itself is drawn over it. */
export function Sketch({ device }: { device: Device }) {
  if (device === 'phone') {
    return (
      <div className="absolute inset-0 flex flex-col gap-[3%] p-[8%]">
        <span className={`h-[6%] w-1/2 ${block}`} />
        <span className={`h-[22%] ${block}`} />
        <span className={`h-[9%] ${block}`} />
        <span className={`h-[9%] ${block}`} />
        <span className={`h-[9%] ${block}`} />
      </div>
    )
  }
  return (
    <div className="absolute inset-0 flex">
      <span className="w-[18%] border-r border-border" />
      <div className="flex flex-1 flex-col gap-[4%] p-[4%]">
        <span className={`h-[7%] w-1/3 ${block}`} />
        <span className={`h-[24%] ${block}`} />
        <span className={`flex-1 ${block}`} />
      </div>
    </div>
  )
}
