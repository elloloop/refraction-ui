import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Navbar } from '@refraction-ui/react-navbar'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const links = [
  { label: 'Home', href: '#home' },
  { label: 'Docs', href: '#docs' },
  { label: 'Pricing', href: '#pricing' },
]
const logo = <span className="font-semibold">Notebook</span>
const signIn = <Button size="sm">Sign in</Button>
const below = <p className="pt-72 text-sm">Text below the bar</p>

const examples: Examples = {
  full: () => <Navbar logo={logo} links={links} currentPath="#docs" actions={signIn} />,
  icons: () => (
    <Navbar
      logo={logo}
      currentPath="#new"
      links={[
        { label: 'New', href: '#new', icon: <Plus /> },
        { label: 'Messages', href: '#messages', icon: <Mail /> },
      ]}
    />
  ),
  variants: () => (
    <div className="flex flex-col gap-4">
      <Navbar variant="solid" logo={logo} links={links} currentPath="#home" actions={signIn} />
      <Navbar variant="blur" logo={logo} links={links} currentPath="#home" actions={signIn} />
      <Navbar variant="gradient" logo={logo} links={links} currentPath="#home" actions={signIn} />
      <Navbar variant="transparent" logo={logo} links={links} currentPath="#home" actions={signIn} />
    </div>
  ),
  long: () => (
    <div className="flex flex-col gap-4">
      <Navbar
        logo={<span className="font-semibold">The notebook of the analytical engine society</span>}
        links={[
          { label: 'Correspondence and collected papers', href: '#papers' },
          { label: 'Minutes of the annual general meeting', href: '#minutes' },
        ]}
        currentPath="#papers"
        actions={signIn}
      />
      <Navbar links={links} currentPath="#home" />
      <Navbar logo={logo} links={links} />
    </div>
  ),
  compact: () => (
    <div>
      <Navbar logo={logo} links={links} currentPath="#docs" actions={signIn} forceMobileLayout />
      {below}
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Navbar logo={logo} links={links} currentPath="#docs" actions={signIn} />
      {below}
    </div>
  ),
}

export default examples
