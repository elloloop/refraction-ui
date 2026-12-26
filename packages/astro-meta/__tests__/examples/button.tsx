import { Button } from '@refraction-ui/react-button'

const icon = <svg viewBox="0 0 24 24" aria-hidden="true" />

export const loading = (
  <div>
    <Button loading>Save changes</Button>
    <Button size="icon" loading aria-label="Download">
      {icon}
    </Button>
  </div>
)

export const withWords = (
  <div>
    <Button loadingLabel="Saving…">Save changes</Button>
    <Button loading loadingLabel="Saving…">
      {icon}
      Save changes
    </Button>
    <Button size="icon" loading loadingLabel="Downloading…" aria-label="Download">
      {icon}
    </Button>
  </div>
)

export const sizes = (
  <div>
    <Button size="xs">Reply</Button>
    <Button size="lg" variant="soft">
      Get started
    </Button>
    <Button size="icon-xs" touchTarget disabled aria-label="Search">
      {icon}
    </Button>
  </div>
)
