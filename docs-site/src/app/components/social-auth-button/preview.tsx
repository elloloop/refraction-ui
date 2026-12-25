import { SocialAuthButton } from '@refraction-ui/react-social-auth-button'

/** What the components page shows for Social Auth Button: a sign-in list. */
export default function Preview() {
  return (
    <div className="grid w-60 gap-2.5">
      <SocialAuthButton provider="google" lastUsed />
      <SocialAuthButton provider="github" />
      <SocialAuthButton provider="microsoft" />
    </div>
  )
}
