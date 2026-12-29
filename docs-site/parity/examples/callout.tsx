import { Button } from '@refraction-ui/react-button'
import { Callout, CalloutAction, CalloutContent, CalloutDescription, CalloutTitle } from '@refraction-ui/react-callout'
import type { Examples } from '../main'

const column = 'flex w-[340px] flex-col gap-3'
const nothing = () => {}

const Calendar = () => (
  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M3 5h18v16H3zM3 10h18M8 3v4M16 3v4" />
  </svg>
)

const examples: Examples = {
  variants: () => (
    <div className={column}>
      <Callout>A note about your notes.</Callout>
      <Callout variant="info">This feature is in beta.</Callout>
      <Callout variant="success">Your changes were saved.</Callout>
      <Callout variant="warning">This will overwrite your settings.</Callout>
      <Callout variant="destructive">Deleting a project cannot be undone.</Callout>
    </div>
  ),
  composed: () => (
    <div className={column}>
      {(['default', 'info', 'success', 'warning', 'destructive'] as const).map((variant) => (
        <Callout key={variant} variant={variant}>
          <CalloutContent>
            <CalloutTitle>Storage</CalloutTitle>
            <CalloutDescription>You have used 8 of 10 GB.</CalloutDescription>
          </CalloutContent>
        </Callout>
      ))}
    </div>
  ),
  action: () => (
    <div className={column}>
      <Callout variant="warning">
        <CalloutContent>
          <CalloutTitle>Your trial ends soon</CalloutTitle>
          <CalloutDescription>Choose a plan to keep your projects.</CalloutDescription>
        </CalloutContent>
        <CalloutAction><Button size="sm" onClick={nothing}>Choose a plan</Button></CalloutAction>
      </Callout>
      <Callout variant="success">
        <CalloutContent><CalloutDescription>Archived.</CalloutDescription></CalloutContent>
        <CalloutAction><Button size="sm" variant="outline" onClick={nothing}>Undo</Button></CalloutAction>
      </Callout>
    </div>
  ),
  icons: () => (
    <div className={column}>
      <Callout variant="info" icon={<Calendar />}>The demo is on 12 March.</Callout>
      <Callout icon={<Calendar />}>A default callout with an icon.</Callout>
      <Callout variant="warning" icon={false}>Warning: without an icon.</Callout>
      <Callout variant="success">
        <CalloutContent><CalloutTitle>A title alone</CalloutTitle></CalloutContent>
      </Callout>
    </div>
  ),
  long: () => (
    <div className={column}>
      <Callout variant="info">
        <CalloutContent>
          <CalloutTitle>A very long title that has to go on to a second line in a narrow column</CalloutTitle>
          <CalloutDescription>
            The description is long too. It says what happened, why it happened and what can be done about it, over several lines of text.
          </CalloutDescription>
        </CalloutContent>
      </Callout>
      <Callout variant="destructive">Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious</Callout>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Callout variant="info">
        <CalloutContent>
          <CalloutTitle>Storage</CalloutTitle>
          <CalloutDescription>You have used 8 of 10 GB.</CalloutDescription>
        </CalloutContent>
        <CalloutAction><Button size="sm" onClick={nothing}>Upgrade</Button></CalloutAction>
      </Callout>
    </div>
  ),
}
export default examples
