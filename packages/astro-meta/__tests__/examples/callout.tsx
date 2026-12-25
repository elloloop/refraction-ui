import { Callout, CalloutAction, CalloutContent, CalloutDescription, CalloutIcon, CalloutTitle } from '@refraction-ui/react-callout'

export const ownIcon = (
  <Callout variant="destructive" icon={false}>
    <CalloutIcon>
      <svg viewBox="0 0 24 24">
        <path d="M12 9v4" />
      </svg>
    </CalloutIcon>
    <CalloutContent>
      <CalloutTitle as="h2">Payment failed</CalloutTitle>
      <CalloutDescription>Your card was declined.</CalloutDescription>
    </CalloutContent>
  </Callout>
)

export const withAction = (
  <Callout variant="warning">
    <CalloutContent>Your trial ends in 3 days.</CalloutContent>
    <CalloutAction className="extra">
      <button type="button">Choose a plan</button>
    </CalloutAction>
  </Callout>
)
