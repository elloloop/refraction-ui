import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/react-resizable-layout'

export const twoPanes = (
  <ResizableLayout defaultSizes={[30, 70]} className="h-40">
    <ResizablePane index={0}>Orders</ResizablePane>
    <ResizableDivider index={0} />
    <ResizablePane index={1}>One order</ResizablePane>
  </ResizableLayout>
)
