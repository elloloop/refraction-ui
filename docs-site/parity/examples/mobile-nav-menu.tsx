import * as React from 'react'
import { MobileNav, MobileNavContent, MobileNavLink, MobileNavTrigger } from '@refraction-ui/react-mobile-nav'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const pages = [
  { label: 'Home', href: '#home' },
  { label: 'Documents', href: '#documents' },
  { label: 'Settings', href: '#settings' },
]

const Menu = ({
  defaultOpen,
  icons = false,
  links = pages,
}: {
  defaultOpen?: boolean
  icons?: boolean
  links?: { label: string; href: string }[]
}) => (
  <div>
    <MobileNav defaultOpen={defaultOpen}>
      <div className="flex items-center justify-between">
        <span className="font-semibold">Notebook</span>
        <MobileNavTrigger />
      </div>
      <MobileNavContent>
        {links.map((page, index) => (
          <MobileNavLink key={page.href} href={page.href} aria-current={index === 0 ? 'page' : undefined}>
            {icons ? index === 0 ? <Plus /> : <Mail /> : null}
            {page.label}
          </MobileNavLink>
        ))}
      </MobileNavContent>
    </MobileNav>
    <p className="pt-4 text-sm">Text below the menu</p>
  </div>
)

const examples: Examples = {
  menu: () => <Menu />,
  'default-open': () => <Menu defaultOpen icons />,
  long: () => (
    <Menu
      defaultOpen
      links={[
        { label: 'Correspondence and collected papers of all the members of the society', href: '#papers' },
        { label: 'Minutes', href: '#minutes' },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Menu defaultOpen icons />
    </div>
  ),
}

export default examples
