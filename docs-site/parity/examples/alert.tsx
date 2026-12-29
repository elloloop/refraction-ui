import { Button } from '@refraction-ui/react-button'
import { Callout, CalloutAction, CalloutContent, CalloutDescription, CalloutTitle } from '@refraction-ui/react-callout'
import type { Examples } from '../main'

const column = 'flex w-[340px] flex-col gap-3'
const nothing = () => {}
const variants = ['default', 'destructive', 'warning', 'success', 'info'] as const

const examples: Examples = {
  variants: () => (
    <div className={column}>
      {variants.map((variant) => (
        <Callout key={variant} role="alert" variant={variant}>
          <CalloutContent>
            <CalloutTitle>Sync status</CalloutTitle>
            <CalloutDescription>Your files were checked a minute ago.</CalloutDescription>
          </CalloutContent>
        </Callout>
      ))}
    </div>
  ),
  titles: () => (
    <div className={column}>
      {variants.map((variant) => (
        <Callout key={variant} role="alert" variant={variant}>
          <CalloutContent><CalloutTitle>Sync status</CalloutTitle></CalloutContent>
        </Callout>
      ))}
    </div>
  ),
  action: () => (
    <div className={column}>
      <Callout role="alert" variant="destructive">
        <CalloutContent>
          <CalloutTitle>Could not save changes</CalloutTitle>
          <CalloutDescription>Check your network connection and try again.</CalloutDescription>
        </CalloutContent>
        <CalloutAction><Button size="sm" variant="outline" onClick={nothing}>Retry</Button></CalloutAction>
      </Callout>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Callout role="alert" variant="warning">
        <CalloutContent>
          <CalloutTitle>Storage</CalloutTitle>
          <CalloutDescription>You have used 8 of 10 GB.</CalloutDescription>
        </CalloutContent>
      </Callout>
    </div>
  ),
}
export default examples
