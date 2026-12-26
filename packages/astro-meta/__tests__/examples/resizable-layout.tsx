import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/react-resizable-layout'
import type { Pair } from '../to-astro'

export const twoPanes = (
  <ResizableLayout defaultSizes={[30, 70]} className="h-40">
    <ResizablePane index={0}>Orders</ResizablePane>
    <ResizableDivider index={0} />
    <ResizablePane index={1}>One order</ResizablePane>
  </ResizableLayout>
)

export const inPixels = (
  <ResizableLayout
    panes={[{ defaultSize: '160px', minSize: '120px', collapsible: true, collapsedSize: '48px' }, { minSize: '120px' }]}
    dividerLabel="Width of the list"
    className="h-40 w-[600px] max-w-full"
  >
    <ResizablePane index={0}>Orders</ResizablePane>
    <ResizableDivider index={0} />
    <ResizablePane index={1}>
      <button type="button" data-rfr-pane-toggle="0">
        List
      </button>
    </ResizablePane>
  </ResizableLayout>
)

/** In Astro a pane and a divider do not know the direction of their layout. */
const upright = (own: object) => (
  <ResizableLayout
    orientation="vertical"
    defaultSizes={[60, 40]}
    panes={[{}, { collapsible: true }]}
    defaultCollapsed={[false, true]}
    className="h-40"
  >
    <ResizablePane index={0} {...own}>
      Editor
    </ResizablePane>
    <ResizableDivider index={0} aria-label="Height of the output" {...own} />
    <ResizablePane index={1} {...own}>
      Output
    </ResizablePane>
  </ResizableLayout>
)
export const closed: Pair = { react: upright({}), astro: upright({ orientation: 'vertical' }) }
