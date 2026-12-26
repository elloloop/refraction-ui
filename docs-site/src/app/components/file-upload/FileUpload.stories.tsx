import type * as React from 'react'
import { useState } from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { FileUpload, type FileEntry, type FileUploadProps } from '@refraction-ui/react-file-upload'

const meta: Meta<typeof FileUpload> = {
  title: 'Inputs/FileUpload',
  component: FileUpload,
  parameters: {
    layout: 'centered',
  },
  args: {
    accept: 'image/*,.pdf',
    maxFiles: 5,
    maxSize: 10 * 1024 * 1024,
    disabled: false,
  },
  argTypes: {
    onFilesSelected: { action: 'files selected' },
    onError: { action: 'files refused' },
    accept: { control: 'text' },
    maxFiles: { control: 'number' },
    maxSize: { control: 'number' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  render: (args) => (
    <div className="max-w-md w-full">
      <FileUpload {...args} />
    </div>
  ),
}

const demoFiles: FileEntry[] = [
  { id: 'plan', name: 'Floor plan.pdf', size: 348160, type: 'application/pdf', status: 'pending', progress: 0 },
  { id: 'kitchen', name: 'Kitchen, morning light.jpg', size: 2539520, type: 'image/jpeg', status: 'uploading', progress: 62 },
  { id: 'hallway', name: 'Hallway.jpg', size: 1966080, type: 'image/jpeg', status: 'complete', progress: 100 },
  {
    id: 'survey',
    name: 'Survey of the north and east facades, second revision with comments.pdf',
    size: 8908800,
    type: 'application/pdf',
    status: 'error',
    progress: 40,
    error: 'The connection was lost.',
  },
]

/** A list the page keeps, with a file in every state. */
function WithFiles({ files: first = demoFiles, ...props }: FileUploadProps) {
  const [files, setFiles] = useState(first)
  return <FileUpload onRetry={() => {}} {...props} multiple files={files} onFilesChange={setFiles} />
}

export const WithProgress: Story = {
  render: (args) => (
    <div className="max-w-md w-full">
      <WithFiles {...args} />
    </div>
  ),
}

export const Everything: Story = {
  render: () => (
    <div className="grid w-full max-w-4xl gap-8 md:grid-cols-2">
      <div className="space-y-6">
        <FileUpload />
        <FileUpload accept="image/*,.pdf,.doc,.docx,.odt,application/vnd.oasis.opendocument.text" maxSize={10 * 1024 * 1024} multiple />
        <FileUpload disabled accept=".pdf" />
        <FileUpload labels={{ title: 'Dateien hier ablegen oder auswählen', accepted: (types) => `Erlaubt: ${types}` }} accept="image/*" />
        <FileUpload>
          <p className="text-sm text-foreground">Drop your portrait here</p>
        </FileUpload>
      </div>
      <WithFiles maxSize={10 * 1024 * 1024} />
    </div>
  ),
}

export const Branded: Story = {
  render: () => (
    <div
      className="w-full max-w-sm"
      style={
        {
          '--rfr-file-upload-radius': '1.5rem',
          '--rfr-file-upload-border-width': '2px',
          '--rfr-file-upload-border': 'hsl(var(--primary) / 0.5)',
          '--rfr-file-upload-bg': 'hsl(var(--primary) / 0.05)',
          '--rfr-file-upload-icon-bg': 'hsl(var(--primary-soft, var(--accent)))',
          '--rfr-file-upload-icon-fg': 'hsl(var(--primary-soft-foreground, var(--accent-foreground)))',
          '--rfr-file-upload-icon-radius': '999px',
          '--rfr-file-upload-item-radius': '1rem',
          '--rfr-file-upload-progress-height': '0.5rem',
        } as React.CSSProperties
      }
    >
      <WithFiles files={demoFiles.slice(0, 2)} />
    </div>
  ),
}
