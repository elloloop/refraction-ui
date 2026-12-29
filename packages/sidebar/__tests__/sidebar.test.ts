import { describe, it, expect } from 'vitest'
import { createSidebar } from '../src/sidebar.js'
import { sidebarVariants, sidebarItemVariants } from '../src/sidebar.styles.js'
import * as exported from '../src/sidebar.styles.js'

const sections = [
  {
    title: 'Main',
    items: [
      { label: 'Dashboard', href: '/dashboard' },
      { label: 'Settings', href: '/settings' },
    ],
  },
  {
    title: 'Admin',
    items: [
      { label: 'Users', href: '/admin/users', roles: ['admin'] },
    ],
  },
]

describe('createSidebar', () => {
  it('provides sidebar ARIA', () => {
    const api = createSidebar()
    expect(api.ariaProps.role).toBe('navigation')
    expect(api.ariaProps['aria-label']).toBe('Sidebar')
  })

  it('detects active item', () => {
    const api = createSidebar({ currentPath: '/dashboard', sections })
    expect(api.isActive('/dashboard')).toBe(true)
    expect(api.isActive('/settings')).toBe(false)
  })

  it('filters items by user roles', () => {
    const noRoles = createSidebar({ sections, userRoles: [] })
    expect(noRoles.visibleSections).toHaveLength(1) // only Main

    const withAdmin = createSidebar({ sections, userRoles: ['admin'] })
    expect(withAdmin.visibleSections).toHaveLength(2) // Main + Admin
  })

  it('shows items without role restrictions to everyone', () => {
    const api = createSidebar({ sections, userRoles: [] })
    expect(api.isVisible({ label: 'Test', href: '/test' })).toBe(true)
  })

  it('hides items when user lacks required role', () => {
    const api = createSidebar({ sections, userRoles: ['student'] })
    expect(api.isVisible({ label: 'Admin', href: '/admin', roles: ['admin'] })).toBe(false)
  })

  it('returns aria-current for active item', () => {
    const api = createSidebar({ currentPath: '/dashboard', sections })
    expect(api.itemAriaProps('/dashboard')).toEqual({ 'aria-current': 'page' })
  })
})

// ── Additional tests ──

describe('createSidebar - multiple roles', () => {
  const roleSections = [
    {
      title: 'General',
      items: [{ label: 'Home', href: '/home' }],
    },
    {
      title: 'Editor',
      items: [{ label: 'Edit', href: '/edit', roles: ['editor'] }],
    },
    {
      title: 'Admin',
      items: [{ label: 'Users', href: '/users', roles: ['admin'] }],
    },
    {
      title: 'Multi-role',
      items: [{ label: 'Reports', href: '/reports', roles: ['admin', 'editor'] }],
    },
  ]

  it('filters correctly for multiple user roles', () => {
    const api = createSidebar({ sections: roleSections, userRoles: ['admin', 'editor'] })
    expect(api.visibleSections).toHaveLength(4) // all 4 sections visible
  })

  it('shows items requiring any of the user roles (OR logic)', () => {
    const api = createSidebar({ sections: roleSections, userRoles: ['editor'] })
    // General (no roles), Editor (editor), Multi-role (has editor) = 3
    expect(api.visibleSections).toHaveLength(3)
  })

  it('shows only unrestricted items for empty roles', () => {
    const api = createSidebar({ sections: roleSections, userRoles: [] })
    expect(api.visibleSections).toHaveLength(1) // only General
  })
})

describe('createSidebar - nested items (children)', () => {
  it('items can have children property', () => {
    const nestedSections = [
      {
        title: 'Nav',
        items: [
          {
            label: 'Settings',
            href: '/settings',
            children: [
              { label: 'Profile', href: '/settings/profile' },
              { label: 'Security', href: '/settings/security' },
            ],
          },
        ],
      },
    ]
    const api = createSidebar({ sections: nestedSections, currentPath: '/settings/profile' })
    expect(api.visibleSections).toHaveLength(1)
    expect(api.visibleSections[0].items[0].children).toHaveLength(2)
  })

  it('isActive matches nested child paths', () => {
    const api = createSidebar({ currentPath: '/settings/profile' })
    expect(api.isActive('/settings')).toBe(true)
    expect(api.isActive('/settings/profile')).toBe(true)
  })
})

describe('createSidebar - empty sections filtered', () => {
  it('filters out sections where all items are hidden by roles', () => {
    const restrictedSections = [
      {
        title: 'Admin Only',
        items: [{ label: 'Admin Panel', href: '/admin', roles: ['admin'] }],
      },
      {
        title: 'Public',
        items: [{ label: 'Home', href: '/home' }],
      },
    ]
    const api = createSidebar({ sections: restrictedSections, userRoles: [] })
    expect(api.visibleSections).toHaveLength(1)
    expect(api.visibleSections[0].title).toBe('Public')
  })

  it('all sections hidden when no items are visible', () => {
    const allRestricted = [
      {
        title: 'Admin',
        items: [{ label: 'A', href: '/a', roles: ['admin'] }],
      },
      {
        title: 'Editor',
        items: [{ label: 'B', href: '/b', roles: ['editor'] }],
      },
    ]
    const api = createSidebar({ sections: allRestricted, userRoles: [] })
    expect(api.visibleSections).toHaveLength(0)
  })
})

describe('createSidebar - collapsed prop', () => {
  it('accepts collapsed prop without error', () => {
    const api = createSidebar({ collapsed: true })
    expect(api.ariaProps.role).toBe('navigation')
  })

  it('works with collapsed=false', () => {
    const api = createSidebar({ collapsed: false, sections })
    expect(api.visibleSections.length).toBeGreaterThanOrEqual(0)
  })
})

describe('createSidebar - path matching edge cases', () => {
  it('root "/" only matches exact "/"', () => {
    const api = createSidebar({ currentPath: '/' })
    expect(api.isActive('/')).toBe(true)
    expect(api.isActive('/dashboard')).toBe(false)
  })

  it('itemAriaProps returns empty for inactive path', () => {
    const api = createSidebar({ currentPath: '/dashboard' })
    expect(api.itemAriaProps('/settings')).toEqual({})
  })

  it('marks nothing without a current path, not the home link either', () => {
    const api = createSidebar()
    expect(api.isActive('/')).toBe(false)
  })

  it('defaults sections to empty', () => {
    const api = createSidebar()
    expect(api.visibleSections).toEqual([])
  })
})

describe('sidebarVariants', () => {
  it('collapsed true produces narrow width', () => {
    const classes = sidebarVariants({ collapsed: 'true' })
    expect(classes).toContain('w-[var(--rfr-sidebar-width-collapsed,4rem)]')
  })

  it('collapsed false produces wide width', () => {
    const classes = sidebarVariants({ collapsed: 'false' })
    expect(classes).toContain('w-[var(--rfr-sidebar-width,16rem)]')
  })

  it('default is expanded', () => {
    const classes = sidebarVariants()
    expect(classes).toContain('w-[var(--rfr-sidebar-width,16rem)]')
  })

  it('includes border-e base class', () => {
    expect(sidebarVariants()).toContain('border-e')
  })
})

describe('sidebarItemVariants', () => {
  it('active item has the current fill', () => {
    expect(sidebarItemVariants({ active: 'true' })).toContain('bg-[var(--rfr-nav-bg-current,hsl(var(--sidebar-accent,var(--accent))))]')
  })

  it('inactive item has a fill under the pointer', () => {
    expect(sidebarItemVariants({ active: 'false' })).toContain('hover:bg-[var(--rfr-nav-bg-hover')
  })

  it('default is inactive', () => {
    expect(sidebarItemVariants()).toContain('text-[color:var(--rfr-nav-fg,')
  })

  it('base includes the corners of every navigation entry', () => {
    expect(sidebarItemVariants()).toContain('rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))]')
  })
})

describe('createSidebar - the children of an item', () => {
  const projects = {
    label: 'Projects',
    href: '/projects',
    children: [
      { label: 'All projects', href: '/projects' },
      { label: 'Archive', href: '/projects/archive' },
      { label: 'Costs', href: '/projects/costs', roles: ['admin'] },
    ],
  }

  it('hides a child whose role the reader does not have', () => {
    const labels = (userRoles: string[]) =>
      createSidebar({ sections: [{ items: [projects] }], userRoles }).visibleSections[0].items[0].children!.map((child) => child.label)
    expect(labels([])).toEqual(['All projects', 'Archive'])
    expect(labels(['admin'])).toEqual(['All projects', 'Archive', 'Costs'])
  })

  it('names the child closest to the page', () => {
    const at = (currentPath: string) => createSidebar({ currentPath }).currentChild(projects)?.label
    expect(at('/projects')).toBe('All projects')
    expect(at('/projects/archive/2024')).toBe('Archive')
    expect(at('/people')).toBeUndefined()
    expect(createSidebar().currentChild({ label: 'Home', href: '/' })).toBeUndefined()
  })
})

describe('sidebarVariants - where a narrow window shows it', () => {
  it('shows in the drawer of an app shell, in a sheet and in a dialog', () => {
    const classes = sidebarVariants().split(' ')
    for (const around of ['[data-shell-sidebar]', '[data-rfr-shell-sidebar]', '[role=dialog]'])
      expect(classes).toContain(`[${around}_&]:flex`)
  })
})

describe('sidebarTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      ...(['true', 'false'] as const).flatMap((flag) => [
        sidebarVariants({ collapsed: flag }),
        sidebarItemVariants({ active: flag, collapsed: flag }),
        exported.sidebarToggleVariants({ active: flag }),
      ]),
    ].join(' ')
    for (const { variable, fallback } of Object.values(exported.sidebarTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})
