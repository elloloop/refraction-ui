/** A light band of the chart colours along the foot of the stage, as light leaves a prism. */
export function Band() {
  return (
    <span
      aria-hidden="true"
      className="absolute inset-x-0 bottom-0 flex h-[3px] origin-left scale-x-0 transition-transform duration-300 ease-out group-focus-within:scale-x-100 group-hover:scale-x-100 motion-reduce:transition-none"
    >
      <span className="flex-[5] bg-primary" />
      <span className="-ml-px flex-[3] -skew-x-[40deg] bg-chart-5" />
      <span className="-ml-px flex-[2] -skew-x-[40deg] bg-chart-2" />
      <span className="-ml-px flex-[2] -skew-x-[40deg] bg-chart-3" />
      <span className="-ml-px flex-1 -skew-x-[40deg] bg-chart-4" />
    </span>
  )
}
