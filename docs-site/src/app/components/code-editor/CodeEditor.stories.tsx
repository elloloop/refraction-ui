import type * as React from 'react'
import { useState } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { CodeEditor, type CodeEditorProps } from '@refraction-ui/react-code-editor'

const meta: Meta<typeof CodeEditor> = {
  title: 'Editors & IDE/CodeEditor',
  component: CodeEditor,
  argTypes: {
    language: { control: 'text' },
    readOnly: { control: 'boolean' },
    theme: { control: 'radio', options: ['light', 'dark'] },
    size: { control: 'radio', options: ['sm', 'default', 'lg'] },
  },
  args: {
    language: 'javascript',
  },
}
export default meta

type Story = StoryObj<typeof CodeEditor>

const HELLO = 'function hello() {\n  console.log("Hello, World!")\n}'

function Editor({ value = HELLO, ...props }: CodeEditorProps) {
  const [code, setCode] = useState(value)
  return <CodeEditor {...props} value={code} onChange={setCode} />
}

export const Basic: Story = {
  render: (args) => (
    <div className="max-w-lg">
      <Editor {...args} />
    </div>
  ),
}

const actions = ['Format', 'Copy'].map((label) => ({ label, onClick: () => {} }))
const LONG = `const endpoint = "https://example.com/${'segment/'.repeat(16)}"\n\n${HELLO}`

/** Empty, with actions, read-only, a long line, a long name, and the dark palette of the theme. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-4 sm:grid-cols-2">
      <Editor language="javascript" actions={actions} />
      <Editor language="sql" value="" placeholder="Type a query" actions={actions} />
      <Editor language="python" value={'def hello():\n    print("Hello, World!")'} readOnly />
      <Editor language="sql" value="" placeholder="No query yet" readOnly />
      <Editor language="typescript" value={LONG} actions={actions} />
      <Editor language="a-language-with-a-name-that-does-not-fit-into-the-header" actions={actions} />
      {/* Its colours are those of the dark theme, not of the page. */}
      <div data-brand-colour className="sm:col-span-2">
        <Editor language="javascript" theme="dark" actions={actions} />
      </div>
    </div>
  ),
}

/** A brand's own editor, from custom properties alone. */
export const Branded: Story = {
  render: (args) => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-code-editor-radius': '1.25rem',
        '--rfr-code-editor-border-width': '2px',
        '--rfr-code-editor-border': 'hsl(var(--foreground))',
        '--rfr-code-editor-border-hover': 'hsl(var(--foreground))',
        '--rfr-code-editor-shadow': '0 4px 0 hsl(var(--foreground))',
        '--rfr-code-editor-header-bg': 'hsl(var(--foreground))',
        '--rfr-code-editor-header-fg': 'hsl(var(--background))',
        '--rfr-code-editor-header-border': 'hsl(var(--foreground))',
        '--rfr-code-editor-header-height': '3rem',
        '--rfr-code-editor-header-font-size': '0.875rem',
        '--rfr-code-editor-action-fg': 'hsl(var(--background))',
        '--rfr-code-editor-action-fg-hover': 'hsl(var(--background))',
        '--rfr-code-editor-action-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-code-editor-action-radius': '9999px',
        '--rfr-code-editor-padding-x': '1.25rem',
        '--rfr-code-editor-padding-y': '1rem',
        '--rfr-code-editor-height': '9rem',
        '--rfr-code-editor-line-height': '1.8',
      } as React.CSSProperties}
    >
      <Editor {...args} actions={actions} />
    </div>
  ),
}
