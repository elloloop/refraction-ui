import { ResizableLayout, ResizablePane, ResizableDivider } from '@refraction-ui/react-resizable-layout'
import type { Examples } from '../main'

const Words = ({ children }: { children: string }) => <div className="p-3">{children}</div>

const Two = () => (
  <ResizableLayout className="h-64 border border-border" defaultSizes={[40, 60]}>
    <ResizablePane index={0}>
      <Words>Files</Words>
    </ResizablePane>
    <ResizableDivider index={0} />
    <ResizablePane index={1}>
      <Words>Editor</Words>
    </ResizablePane>
  </ResizableLayout>
)

const examples: Examples = {
  two: () => <Two />,
  limits: () => (
    <ResizableLayout className="h-64 border border-border" defaultSizes={[50, 50]} minSizes={[25, 20]} maxSizes={[70, 100]}>
      <ResizablePane index={0}>
        <Words>Between a quarter and seventy</Words>
      </ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>
        <Words>The rest</Words>
      </ResizablePane>
    </ResizableLayout>
  ),
  collapsible: () => (
    <ResizableLayout
      className="h-64 border border-border"
      panes={[{ defaultSize: '160px', minSize: '120px', collapsible: true, collapsedSize: '40px' }, {}]}
    >
      <ResizablePane index={0}>
        <Words>Places</Words>
      </ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>
        <Words>Page</Words>
      </ResizablePane>
    </ResizableLayout>
  ),
  vertical: () => (
    <ResizableLayout className="h-96 border border-border" orientation="vertical" defaultSizes={[50, 50]}>
      <ResizablePane index={0}>
        <Words>Preview</Words>
      </ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>
        <Words>Console</Words>
      </ResizablePane>
    </ResizableLayout>
  ),
  three: () => (
    <ResizableLayout className="h-64 border border-border">
      <ResizablePane index={0}>
        <Words>One</Words>
      </ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>
        <Words>Two</Words>
      </ResizablePane>
      <ResizableDivider index={1} />
      <ResizablePane index={2}>
        <Words>Three</Words>
      </ResizablePane>
    </ResizableLayout>
  ),
  pixels: () => (
    <ResizableLayout className="h-64 border border-border" panes={[{ defaultSize: '120px' }, {}]}>
      <ResizablePane index={0}>
        <div className="flex flex-col gap-2 p-3">
          {Array.from({ length: 20 }, (_, i) => (
            <span key={i}>{`File ${i + 1}`}</span>
          ))}
        </div>
      </ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>
        <Words>A long line of words that wraps inside its own pane however narrow that pane gets.</Words>
      </ResizablePane>
    </ResizableLayout>
  ),
  rtl: () => (
    <div dir="rtl">
      <Two />
    </div>
  ),
}
export default examples
