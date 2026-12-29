import { PageHeader } from '@refraction-ui/react-page-header'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const description = 'Everyone who can open this workspace.'
const invite = <Button>Invite</Button>
const two = (
  <>
    <Button variant="outline">Export</Button>
    <Button>Invite</Button>
  </>
)

const Full = () => <PageHeader kicker="Workspace" title="Members" description={description} actions={two} />

const examples: Examples = {
  full: () => <Full />,
  'title-only': () => <PageHeader title="Members" />,
  'title-and-actions': () => <PageHeader title="Members" actions={invite} />,
  long: () => (
    <PageHeader
      kicker="Settings of the whole workspace and everything in it"
      title="Members, guests and everyone else who has ever been asked to join"
      description="Add people, take them out, and choose what each of them may see and change. A change takes effect at once, and every one of them is written to the record that only admins can read."
      actions={two}
    />
  ),
  'full-width-actions': () => (
    <PageHeader title="Members" description={description} actions={two} fullWidthActions />
  ),
  'normal-case-kicker': () => <PageHeader kicker="Workspace" title="Members" />,
  'three-actions': () => (
    <PageHeader
      title="Quarterly report for the board"
      description={description}
      actions={
        <>
          <Button variant="ghost">Discard</Button>
          <Button variant="outline">Save as a draft</Button>
          <Button>Publish now</Button>
        </>
      }
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Full />
    </div>
  ),
}
export default examples
