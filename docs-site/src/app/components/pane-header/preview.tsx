import { PaneHeader } from '@refraction-ui/react-pane-header'
import { Face } from '../cast'
import { IconAction } from './examples'

/** What the components page shows for Pane header: the pane it stands on, with a conversation below. */
export default function Preview() {
  return (
    <div className="w-full max-w-[19rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      <PaneHeader
        headingLevel={3}
        avatar={<Face who="katherine" size="sm" />}
        title="Katherine Johnson"
        subtitle="Online"
        actions={
          <>
            <IconAction label="Start call" icon="call" />
            <IconAction label="More options" icon="more" />
          </>
        }
      />
      <div className="flex flex-col gap-1.5 p-3 text-sm" aria-hidden="true">
        <p className="w-fit rounded-[var(--radius)] bg-muted px-3 py-1.5 text-foreground">Are you on the early train?</p>
        <p className="ms-auto w-fit rounded-[var(--radius)] bg-primary px-3 py-1.5 text-primary-foreground">Yes, coach four</p>
      </div>
    </div>
  )
}
