import { MobileNav, MobileNavContent, MobileNavLink, MobileNavTrigger } from '@refraction-ui/react-mobile-nav'
import { Bar } from './examples'

/** What the components page shows for Mobile Nav. */
export default function Preview() {
  return (
    <div className="w-full max-w-60 overflow-hidden rounded-[var(--radius)] border border-border bg-background">
      <MobileNav defaultOpen>
        <Bar>
          <MobileNavTrigger />
        </Bar>
        <MobileNavContent className="border-b-0">
          <MobileNavLink href="#home">Home</MobileNavLink>
          <MobileNavLink href="#classes" aria-current="page">
            Classes
          </MobileNavLink>
        </MobileNavContent>
      </MobileNav>
    </div>
  )
}
