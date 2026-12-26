import { Navbar } from '@refraction-ui/react-navbar'

const links = [
  { label: 'Trips', href: '#trips' },
  { label: 'Guides', href: '#guides', icon: '⚑' },
]

export const menu = <Navbar links={links} currentPath="#trips" logo={<b>Northwind</b>} menuLabel="All pages" />

export const withoutMenu = <Navbar links={links} hideMenu />
