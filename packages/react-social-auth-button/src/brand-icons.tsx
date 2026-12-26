import * as React from 'react'
import { PROVIDER_MARKS, PROVIDER_MONO, type SocialProvider } from '@refraction-ui/social-auth-button'

export interface BrandMarkProps extends React.SVGProps<SVGSVGElement> {
  provider: SocialProvider
}

/**
 * A provider's mark. GitHub and Apple take the text colour; Google and
 * Microsoft keep their own, which `data-brand-colour` says out loud.
 */
export function BrandMark({ provider, ...props }: BrandMarkProps) {
  const { viewBox, paths } = PROVIDER_MARKS[provider]
  return (
    <svg
      width={18}
      height={18}
      viewBox={viewBox}
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden
      data-brand-colour={PROVIDER_MONO[provider] ? undefined : ''}
      {...props}
    >
      {paths.map((path) => (
        <path key={path.d} fill={path.fill} d={path.d} />
      ))}
    </svg>
  )
}
