import { AuthShell } from '@refraction-ui/react-app-shell'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const Words = () => (
  <div className="flex flex-col gap-3 text-[14px] leading-[21px]">
    <span className="font-semibold">Sign in to your workspace</span>
    <span>We send a link to your email address.</span>
    <Button>Send the link</Button>
  </div>
)

const examples: Examples = {
  default: () => (
    <AuthShell>
      <AuthShell.Card>
        <Words />
      </AuthShell.Card>
    </AuthShell>
  ),
  'extra-small': () => (
    <AuthShell config={{ maxWidth: 'xs' }}>
      <AuthShell.Card>
        <Words />
      </AuthShell.Card>
    </AuthShell>
  ),
  medium: () => (
    <AuthShell config={{ maxWidth: 'md' }}>
      <AuthShell.Card>
        <Words />
      </AuthShell.Card>
    </AuthShell>
  ),
  'start-position': () => (
    <AuthShell config={{ position: 'left' }}>
      <AuthShell.Card>
        <Words />
      </AuthShell.Card>
    </AuthShell>
  ),
  'no-background': () => (
    <AuthShell config={{ showBackground: false }}>
      <AuthShell.Card>
        <Words />
      </AuthShell.Card>
    </AuthShell>
  ),
  'inherited-text': () => (
    <AuthShell>
      <AuthShell.Card>
        <p>Words with no size of their own, long enough to run on to a second line of the card.</p>
      </AuthShell.Card>
    </AuthShell>
  ),
  tall: () => (
    <AuthShell>
      <AuthShell.Card>
        <div className="flex flex-col gap-3 text-[14px] leading-[21px]">
          {Array.from({ length: 36 }, (_, i) => (
            <span key={i}>{`Step ${i + 1}`}</span>
          ))}
        </div>
      </AuthShell.Card>
    </AuthShell>
  ),
  rtl: () => (
    <div dir="rtl">
      <AuthShell config={{ position: 'left' }}>
        <AuthShell.Card>
          <Words />
        </AuthShell.Card>
      </AuthShell>
    </div>
  ),
}
export default examples
