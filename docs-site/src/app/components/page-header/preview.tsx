import { Button } from '@refraction-ui/react-button'
import { PageHeader } from '@refraction-ui/react-page-header'

/** What the components page shows for Page header. */
export default function Preview() {
  return (
    <PageHeader
      as="h3"
      className="w-72"
      kicker="Workspace"
      title="Projects"
      description="Everything in progress, newest first."
      actions={
        <>
          <Button size="sm">New project</Button>
          <Button size="sm" variant="outline">
            Import
          </Button>
        </>
      }
    />
  )
}
