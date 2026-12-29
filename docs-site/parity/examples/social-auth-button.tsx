import { SocialAuthButton, SocialAuthRow } from '@refraction-ui/react-social-auth-button'
import type { Examples } from '../main'

const nothing = () => {}
const column = 'flex w-72 flex-col gap-4'
const providers = ['google', 'github', 'microsoft', 'apple'] as const

const examples: Examples = {
  providers: () => (
    <div className={column}>
      {providers.map((provider) => (
        <SocialAuthButton key={provider} provider={provider} onClick={nothing} />
      ))}
    </div>
  ),
  sizes: () => (
    <div className={column}>
      {(['xs', 'sm', 'default', 'lg'] as const).map((size) => (
        <SocialAuthButton key={size} size={size} provider="google" onClick={nothing} />
      ))}
    </div>
  ),
  'last-used': () => (
    <div className="flex w-72 flex-col gap-6 pt-4">
      <SocialAuthButton provider="google" lastUsed onClick={nothing} />
      <SocialAuthButton size="sm" provider="github" lastUsed onClick={nothing} />
    </div>
  ),
  states: () => (
    <div className={column}>
      <SocialAuthButton provider="google" loading onClick={nothing} />
      <SocialAuthButton provider="github" loading loadingLabel="Signing in…" onClick={nothing} />
      <SocialAuthButton provider="microsoft" disabled />
      <SocialAuthButton provider="apple" lastUsed disabled />
    </div>
  ),
  row: () => (
    <div className="pt-4">
      <SocialAuthRow>
        {providers.map((provider) => (
          <SocialAuthButton key={provider} provider={provider} lastUsed={provider === 'github'} onClick={nothing} />
        ))}
      </SocialAuthRow>
    </div>
  ),
  narrow: () => (
    <div className="w-40">
      <SocialAuthButton provider="microsoft" onClick={nothing} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="flex w-72 flex-col gap-4 pt-4">
      <SocialAuthButton provider="google" lastUsed onClick={nothing} />
    </div>
  ),
}
export default examples
