import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Tooltip, TooltipContent, TooltipTrigger } from '@refraction-ui/react-tooltip'
import type { Examples } from '../main'

const Example = ({
  trigger,
  message,
  placement,
  open,
  disabled,
}: {
  trigger: string
  message: string
  placement?: 'top' | 'right' | 'bottom' | 'left'
  open?: boolean
  disabled?: boolean
}) => (
  <Tooltip placement={placement}>
    <TooltipTrigger>
      <Button variant="outline" disabled={disabled}>{trigger}</Button>
    </TooltipTrigger>
    <TooltipContent>{message}</TooltipContent>
  </Tooltip>
)

const examples: Examples = {
  top: () => (
    <div style={{ padding: '80px 0 0 120px' }}>
      <Example trigger="Copy" message="Copy to clipboard" />
    </div>
  ),
  sides: () => (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 64, padding: '40px 0 0 120px' }}>
      <Example trigger="Right" message="Shown on the right" placement="right" />
      <Example trigger="Bottom" message="Shown below" placement="bottom" />
      <Example trigger="Left" message="On the left" placement="left" />
    </div>
  ),
  edge: () => <Example trigger="At the edge" message="There is no room above, so it goes below" />,
  long: () => (
    <div style={{ padding: '120px 0 0 40px' }}>
      <Example
        trigger="Why is this locked?"
        message="Ada Lovelace locked this document on Monday. Only the person who locked it, or somebody who looks after the workspace, can unlock it again."
      />
    </div>
  ),
  disabled: () => (
    <div style={{ padding: '80px 0 0 120px' }}>
      <Example trigger="Publish" message="Add a title first" disabled />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" style={{ padding: '80px 120px 0 0' }}>
      <Example trigger="Delete" message="Removes it for everyone" />
    </div>
  ),
}
export default examples
