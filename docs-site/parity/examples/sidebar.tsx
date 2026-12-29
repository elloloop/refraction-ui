import * as React from 'react'
import { Sidebar } from '@refraction-ui/react-sidebar'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const sections = [
  {
    title: 'Mail',
    items: [
      { label: 'Inbox', href: '#inbox', icon: <Mail /> },
      { label: 'Drafts', href: '#drafts', icon: <Plus /> },
      { label: 'Archive', href: '#archive', icon: <Mail /> },
      { label: 'Administration', href: '#admin', icon: <Plus />, roles: ['admin'] },
    ],
  },
  {
    title: 'Everything that is kept for the whole society',
    items: [{ label: 'Correspondence and collected papers of the members', href: '#papers', icon: <Mail /> }],
  },
]

const tree = [
  {
    items: [
      {
        label: 'Projects',
        href: '#projects',
        icon: <Plus />,
        children: [
          { label: 'Analytical engine', href: '#projects/engine' },
          { label: 'Compiler', href: '#projects/compiler' },
        ],
      },
      {
        label: 'Settings',
        href: '#settings',
        icon: <Mail />,
        children: [
          { label: 'Account', href: '#settings/account' },
          { label: 'Members', href: '#settings/members' },
        ],
      },
    ],
  },
]

const examples: Examples = {
  sections: () => <Sidebar sections={sections} currentPath="#inbox" />,
  children: () => <Sidebar sections={tree} currentPath="#projects/engine" />,
  collapsed: () => (
    <Sidebar
      collapsed
      currentPath="#inbox"
      sections={[
        {
          title: 'Mail',
          items: [
            { label: 'Inbox', href: '#inbox', icon: <Mail /> },
            { label: 'Drafts', href: '#drafts', icon: <Plus /> },
            { label: 'Archive', href: '#archive' },
          ],
        },
        { title: 'More', items: [{ label: 'Trash', href: '#trash' }] },
      ]}
    />
  ),
  plain: () => (
    <Sidebar
      currentPath="#settings"
      sections={[
        {
          items: [
            { label: 'Overview', href: '#home' },
            { label: 'Settings', href: '#settings' },
          ],
        },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Sidebar sections={tree} currentPath="#projects" />
    </div>
  ),
}

export default examples
