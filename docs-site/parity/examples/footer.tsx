import * as React from 'react'
import { Footer } from '@refraction-ui/react-footer'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const columns = [
  {
    title: 'Product',
    links: [
      { label: 'Pricing', href: '#pricing' },
      { label: 'Documents', href: '#documents' },
      { label: 'Changes', href: '#changes' },
    ],
  },
  {
    title: 'Society',
    links: [
      { label: 'About us', href: '#about' },
      { label: 'Members', href: '#members' },
    ],
  },
]
const social = [
  { label: 'Letters', href: '#letters' },
  { label: 'News', href: '#news' },
]

const examples: Examples = {
  full: () => <Footer year={2026} columns={columns} socialLinks={social} />,
  icons: () => (
    <Footer
      copyright="© 2026 Ada Lovelace"
      socialLinks={[
        { label: 'Mail', href: '#mail', icon: <Mail /> },
        { label: 'Add', href: '#add', icon: <Plus /> },
      ]}
    />
  ),
  bare: () => <Footer year={2026} />,
  long: () => (
    <Footer
      copyright="© 2026 The society for the study of the analytical engine and of everything that was written about it"
      socialLinks={social}
      columns={[
        {
          title: 'Everything that is kept for the whole society',
          links: [{ label: 'Correspondence and collected papers of the members', href: '#papers' }],
        },
        ...columns,
        { title: 'Events', links: [{ label: 'Meetings', href: '#meetings' }] },
        { title: 'Help', links: [{ label: 'Contact', href: '#contact' }] },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Footer year={2026} columns={columns} socialLinks={social} />
    </div>
  ),
}

export default examples
