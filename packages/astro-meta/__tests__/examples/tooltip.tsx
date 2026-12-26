import { Button } from '@refraction-ui/react-button'
import { Tooltip, TooltipContent, TooltipTrigger } from '@refraction-ui/react-tooltip'
import type { Pair } from '../to-astro'

const tip = (defaultOpen: boolean) => (
  <Tooltip defaultOpen={defaultOpen}>
    <TooltipTrigger>
      <Button variant="outline">Archive</Button>
    </TooltipTrigger>
    <TooltipContent side="bottom">Archive conversation</TooltipContent>
  </Tooltip>
)

const pair = (defaultOpen: boolean): Pair => ({
  react: tip(defaultOpen),
  astro: tip(defaultOpen),
  unwrap: '[data-rfr-tooltip]',
  floats: true,
})

export default pair(true)

export const closed = pair(false)
