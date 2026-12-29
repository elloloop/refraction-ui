import { Sidebar } from '@refraction-ui/react-sidebar'
import type { Pair } from '../to-astro'

const sections = [
  {
    title: 'Workspace',
    items: [
      { label: 'Home', href: '/' },
      { label: 'Projects', href: '/projects', children: [{ label: 'Archive', href: '/projects/archive' }] },
      { label: 'Billing', href: '/billing', roles: ['admin'] },
    ],
  },
  { items: [{ label: 'Settings', href: '/settings' }] },
]

export const open = <Sidebar sections={sections} currentPath="/projects" />

export const child = <Sidebar sections={sections} currentPath="/projects/archive" />

const icons = <Sidebar sections={sections} currentPath="/" collapsed userRoles={['admin']} />
/** Each of Astro's tips has a root of its own around its trigger. */
export const collapsed: Pair = { react: icons, astro: icons, unwrap: '[data-rfr-tooltip]' }
