import type { ComponentProps } from 'react'
import type { CallControlItem } from '@refraction-ui/call-controls'
import { CallControlButton, CallControls } from '@refraction-ui/react-call-controls'

const buttons: CallControlItem[] = [
  { id: 'mic', label: 'Mute' },
  { id: 'camera', label: 'Start camera', tone: 'destructive' },
  { id: 'share', label: 'Stop sharing', tone: 'active', pressed: true },
  { id: 'hand', label: 'Raise hand', pressed: false },
]

/** In Astro the buttons are data; React has a component for one. */
function pair(props: Omit<ComponentProps<typeof CallControls>, 'children'>) {
  const data = { controls: buttons } as object
  return {
    react: (
      <CallControls {...props}>
        {buttons.map(({ id, ...button }) => (
          <CallControlButton key={id} size={props.size} {...button} />
        ))}
      </CallControls>
    ),
    astro: <CallControls {...props} {...data} />,
  }
}

const basic = pair({})
export default basic
export const small = pair({ size: 'sm', 'aria-label': 'Call', className: 'w-full' })
