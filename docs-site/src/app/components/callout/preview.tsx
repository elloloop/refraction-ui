import { Callout, CalloutContent, CalloutDescription, CalloutTitle } from '@refraction-ui/react-callout'

/** What the components page shows for Callout. */
export default function Preview() {
  return (
    <div className="w-full max-w-72">
      <Callout variant="info">
        <CalloutContent>
          <CalloutTitle>Scheduled maintenance</CalloutTitle>
          <CalloutDescription>Reports will be read-only on Sunday from 02:00 to 04:00 UTC.</CalloutDescription>
        </CalloutContent>
      </Callout>
    </div>
  )
}
