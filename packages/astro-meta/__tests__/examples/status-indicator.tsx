import { StatusIndicator } from '@refraction-ui/react-status-indicator'

/** Words between the tags are the label, and name the status. */
export const words = <StatusIndicator type="success">Search &amp; exports are back</StatusIndicator>

/** With markup in the label, the status is named after its type. */
export const markup = (
  <StatusIndicator type="warning">
    <strong>Search</strong> is slower than usual
  </StatusIndicator>
)

export const dotAlone = (
  <StatusIndicator type="error" showLabel={false}>
    Webhooks are not delivering
  </StatusIndicator>
)

/** A label is shown in place of what is between the tags. */
export const labelled = (
  <StatusIndicator type="info" label="Maintenance">
    Exports
  </StatusIndicator>
)

export const typeOnly = <StatusIndicator type="pending" />
