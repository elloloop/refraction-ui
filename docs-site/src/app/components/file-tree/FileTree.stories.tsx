import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { FileTree, type FileTreeNode } from '@refraction-ui/react-file-tree'
import { FileTreeExamples } from './examples'

const meta: Meta<typeof FileTree> = {
  title: 'Data Display/FileTree',
  component: FileTree,
  parameters: {
    layout: 'centered',
  },
  args: {
    defaultExpandedIds: ['src'],
  },
  argTypes: {
    onExpandedChange: { action: 'expandedChange' },
    onSelectionChange: { action: 'selectionChange' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

const SAMPLE: FileTreeNode[] = [
  {
    id: 'src',
    label: 'src',
    children: [
      { id: 'src/index.ts', label: 'index.ts' },
      {
        id: 'src/components',
        label: 'components',
        children: [
          { id: 'src/components/button.tsx', label: 'button.tsx' },
          { id: 'src/components/input.tsx', label: 'input.tsx' },
        ],
      },
    ],
  },
  { id: 'package.json', label: 'package.json' },
  { id: 'README.md', label: 'README.md' },
]

export const Default: Story = {
  args: {
    nodes: SAMPLE,
    defaultSelectedId: 'package.json',
  },
  render: (args) => (
    <div className="w-72">
      <FileTree {...args} />
    </div>
  ),
}

/** The project beside its open file, as on the page. */
export const Project: Story = { render: () => <FileTreeExamples section="basic" /> }

const PROJECT: FileTreeNode[] = [
  {
    id: 'app',
    label: 'app',
    children: [
      {
        id: 'app/checkout',
        label: 'checkout',
        children: [
          {
            id: 'app/checkout/steps',
            label: 'steps',
            children: [
              { id: 'address', label: 'address.tsx' },
              { id: 'payment', label: 'payment.tsx' },
              { id: 'long', label: 'confirmation-with-a-name-that-does-not-fit-the-sidebar.tsx' },
            ],
          },
          { id: 'checkout-page', label: 'page.tsx' },
        ],
      },
      { id: 'app/generated', label: 'generated', disabled: true, children: [{ id: 'gen', label: 'client.ts' }] },
      { id: 'app/layout', label: 'layout.tsx' },
    ],
  },
  { id: 'public', label: 'public', children: [{ id: 'logo', label: 'logo.svg' }] },
  { id: 'env', label: '.env.local', disabled: true },
  { id: 'readme', label: 'README.md' },
]
const OPEN = ['app', 'app/checkout', 'app/checkout/steps']

/** Four levels, a file and a folder selected, a long name, disabled rows, one name wide, and no files. */
export const Everything: Story = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <div className="w-64">
        <FileTree nodes={PROJECT} defaultExpandedIds={OPEN} defaultSelectedId="payment" aria-label="A file selected" />
      </div>
      <div className="w-64">
        <FileTree nodes={PROJECT} defaultExpandedIds={['app']} defaultSelectedId="app/checkout" aria-label="A folder selected" />
      </div>
      <div className="w-36">
        <FileTree nodes={PROJECT} defaultExpandedIds={OPEN} defaultSelectedId="long" aria-label="Little room" />
      </div>
      <div className="w-64 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-2">
        <FileTree nodes={PROJECT} defaultSelectedId="readme" aria-label="On a card" />
      </div>
      <div dir="rtl" className="w-64">
        <FileTree nodes={PROJECT} defaultExpandedIds={['app', 'app/checkout']} defaultSelectedId="checkout-page" aria-label="Right to left" />
      </div>
      <FileTree nodes={[]} aria-label="No files" className="w-10" />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="w-72"
      style={
        {
          '--rfr-file-tree-height': '2.25rem',
          '--rfr-file-tree-radius': '9999px',
          '--rfr-file-tree-padding-x': '0.875rem',
          '--rfr-file-tree-indent': '1.25rem',
          '--rfr-file-tree-bg-selected': 'hsl(var(--primary))',
          '--rfr-file-tree-fg-selected': 'hsl(var(--primary-foreground))',
          '--rfr-file-tree-font-weight-selected': '600',
          '--rfr-file-tree-icon-fg': 'hsl(var(--primary-text,var(--primary)))',
        } as React.CSSProperties
      }
    >
      <FileTree nodes={PROJECT} defaultExpandedIds={['app', 'app/checkout']} defaultSelectedId="checkout-page" />
    </div>
  ),
}
