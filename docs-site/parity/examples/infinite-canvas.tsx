import { InfiniteCanvas } from '@refraction-ui/react-infinite-canvas'
import type { Examples } from '../main'

const Box = ({ x, y, children }: { x: number; y: number; children: string }) => (
  <div
    className="absolute flex items-center justify-center rounded-md border border-border bg-card text-sm text-card-foreground"
    style={{ left: x, top: y, width: 120, height: 48 }}
  >
    {children}
  </div>
)

const boxes = (
  <>
    <Box x={60} y={40}>Idea</Box>
    <Box x={200} y={130}>Draft</Box>
    <Box x={90} y={220}>Publish</Box>
  </>
)
const frame = 'h-80 w-full rounded-lg border border-border'

const examples: Examples = {
  full: () => (
    <InfiniteCanvas className={frame} showGrid showControls>
      {boxes}
    </InfiniteCanvas>
  ),
  plain: () => <InfiniteCanvas className={frame}>{boxes}</InfiniteCanvas>,
  limits: () => (
    <InfiniteCanvas className={frame} showGrid showControls minZoom={1} maxZoom={1.5}>
      {boxes}
    </InfiniteCanvas>
  ),
  held: () => (
    <InfiniteCanvas className={frame} showGrid showControls zoom={0.5} x={40} y={20}>
      {boxes}
    </InfiniteCanvas>
  ),
  rtl: () => (
    <div dir="rtl">
      <InfiniteCanvas className={frame} showGrid showControls>
        {boxes}
      </InfiniteCanvas>
    </div>
  ),
}

export default examples
