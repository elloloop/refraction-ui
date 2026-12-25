import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { DiffViewer, type DiffFile } from '@refraction-ui/react-diff-viewer'

const ORIGINAL = `export function greet(name) {
  return 'Hi ' + name
}
`

const MODIFIED = `export function greet(name: string): string {
  return \`Hello, \${name}!\`
}
`

const FILES: DiffFile[] = [
  { path: 'src/greet.ts', status: 'modified', additions: 2, deletions: 2 },
  { path: 'src/utils/format.ts', status: 'added', additions: 14, deletions: 0 },
  { path: 'src/legacy/old-greet.js', status: 'deleted', additions: 0, deletions: 9 },
]

const meta: Meta<typeof DiffViewer> = {
  title: 'Data Display/DiffViewer',
  component: DiffViewer,
  argTypes: {
    viewMode: { control: 'radio', options: ['side-by-side', 'inline'] },
    theme: { control: 'radio', options: ['light', 'dark'] },
    showSidebar: { control: 'boolean' },
    showTabs: { control: 'boolean' },
  },
  args: {
    files: FILES,
    original: ORIGINAL,
    modified: MODIFIED,
    theme: 'light',
    statusBarTitle: 'feature/typed-greeting',
    statusBarStatus: 'Ready',
  },
}

export default meta

type Story = StoryObj<typeof DiffViewer>

const frame = 'overflow-hidden rounded-[var(--card-radius)] border border-border'

export const Default: Story = {
  render: (args) => (
    <div className={`h-[360px] ${frame}`}>
      <DiffViewer {...args} />
    </div>
  ),
}

export const Inline: Story = {
  args: {
    viewMode: 'inline',
    showSidebar: false,
  },
  render: (args) => (
    <div className={`h-[300px] ${frame}`}>
      <DiffViewer {...args} />
    </div>
  ),
}

export const LightTheme: Story = {
  args: {
    theme: 'light',
    showSidebar: false,
    showTabs: false,
  },
  render: (args) => (
    <div className={`h-[300px] ${frame}`}>
      <DiffViewer {...args} files={[FILES[0]]} />
    </div>
  ),
}

/** The dark palette of the theme on any page. Its colours are not those of the page, hence `data-brand-colour`. */
export const DarkTheme: Story = {
  args: { theme: 'dark' },
  render: (args) => (
    <div data-brand-colour className={`h-[300px] ${frame}`}>
      <DiffViewer {...args} />
    </div>
  ),
}

const MANY: DiffFile[] = [
  { path: 'README.md', status: 'modified', additions: 3, deletions: 1 },
  { path: 'src/components/navigation/breadcrumb-overflow-menu-with-a-long-name.tsx', status: 'added', additions: 1240, deletions: 0 },
  { path: 'src/components/navigation/internal/measurements/breadcrumb.ts', oldPath: 'src/breadcrumb.ts', status: 'renamed', additions: 4, deletions: 4 },
  { path: 'src/legacy/old-greet.js', status: 'deleted', additions: 0, deletions: 318 },
]

/** Every status, a long name, a long path, one file, no files, and the bare editor. */
export const Everything: Story = {
  render: ({ original, modified }) => {
    const shared = { original, modified, theme: 'light' as const }
    return (
      <div className="space-y-4">
        <div className={`h-[300px] ${frame}`}>
          <DiffViewer {...shared} files={MANY} activeFileIndex={2} statusBarTitle="feature/breadcrumb" statusBarStatus="2 comments" />
        </div>
        <div className="flex gap-4">
          <div className={`h-[200px] min-w-0 flex-1 ${frame}`}>
            <DiffViewer {...shared} files={[MANY[0]]} viewMode="inline" sidebarWidth={180} />
          </div>
          <div className={`h-[200px] min-w-0 flex-1 ${frame}`}>
            <DiffViewer {...shared} files={[]} sidebarWidth={180} />
          </div>
          <div className={`h-[200px] min-w-0 flex-1 ${frame}`}>
            <DiffViewer {...shared} files={[MANY[0]]} showSidebar={false} showTabs={false} showStatusBar={false} />
          </div>
        </div>
      </div>
    )
  },
}

/** A brand's own viewer, from custom properties alone. */
export const Branded: Story = {
  render: (args) => (
    <div
      className="h-[300px] rounded-[1.25rem] border-2 border-foreground p-2"
      style={{
        '--rfr-diff-viewer-radius': '0.75rem',
        '--rfr-diff-viewer-bg': 'hsl(var(--card))',
        '--rfr-diff-viewer-font-size': '0.8125rem',
        '--rfr-diff-viewer-sidebar-bg': 'hsl(var(--primary) / 0.06)',
        '--rfr-diff-viewer-item-bg-active': 'hsl(var(--card))',
        '--rfr-diff-viewer-indicator': 'hsl(var(--foreground))',
        '--rfr-diff-viewer-border-width': '0px',
        '--rfr-diff-viewer-tab-height': '2.75rem',
        '--rfr-diff-viewer-status-bar-height': '2.25rem',
        '--rfr-diff-viewer-status-bar-bg': 'hsl(var(--primary))',
        '--rfr-diff-viewer-status-bar-fg': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <DiffViewer {...args} />
    </div>
  ),
}
