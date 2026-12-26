import { SocialAuthButton, SocialAuthRow } from '@refraction-ui/react-social-auth-button'

export const row = (
  <SocialAuthRow>
    <SocialAuthButton provider="google" />
    <SocialAuthButton provider="apple" loading />
  </SocialAuthRow>
)
