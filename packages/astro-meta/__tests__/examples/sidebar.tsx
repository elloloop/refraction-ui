import { Sidebar } from '@refraction-ui/react-sidebar'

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

export const collapsed = <Sidebar sections={sections} currentPath="/" collapsed userRoles={['admin']} />
