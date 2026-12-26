import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import type { FileEntry } from '@refraction-ui/file-upload'
import { FileUpload } from '../src/file-upload.js'

// SSR suite — structure and ARIA only. Drag & drop, file selection, the file
// list, progress bars, and removal are in file-upload.dom.test.tsx; the
// headless add/validate logic is covered by packages/file-upload's core tests.

describe('FileUpload (React)', () => {
  it('renders a hidden file input', () => {
    const html = renderToString(React.createElement(FileUpload, null))
    expect(html).toContain('type="file"')
    expect(html).toContain('display:none')
    expect(html).toContain('aria-hidden="true"')
    expect(html).toContain('tabindex="-1"')
  })

  it('renders the drop zone as a focusable button with an accessible label', () => {
    const html = renderToString(React.createElement(FileUpload, null))
    expect(html).toContain('role="button"')
    expect(html).toContain('aria-label="Drop files here or click to upload"')
    expect(html).toContain('tabindex="0"')
  })

  it('emits no dangling aria-describedby on the drop zone', () => {
    const html = renderToString(React.createElement(FileUpload, null))
    // Regression guard: dropZoneProps used to reference a generated label id
    // (rfr-file-upload-label-N) that nothing renders. Any describedby that is
    // emitted must point at an element that exists in the markup.
    const describedby = html.match(/aria-describedby="([^"]+)"/)
    if (describedby) {
      expect(html).toContain(`id="${describedby[1]}"`)
    }
    expect(html).not.toContain('rfr-file-upload-label')
  })

  it('renders the default drop-zone content', () => {
    const html = renderToString(React.createElement(FileUpload, null))
    expect(html).toContain('data-icon="upload"')
    expect(html).toContain('>Drop files here or click to upload</p>')
  })

  it('maps accept onto the input and the hint text', () => {
    const html = renderToString(React.createElement(FileUpload, { accept: 'image/*' }))
    expect(html).toContain('accept="image/*"')
    expect(html).toContain('Accepted: Images')
  })

  it('shows the formatted max size hint', () => {
    const html = renderToString(React.createElement(FileUpload, { maxSize: 10 * 1024 * 1024 }))
    expect(html).toContain('Max size: 10.0 MB')
  })

  it('maps multiple onto the input', () => {
    const html = renderToString(React.createElement(FileUpload, { multiple: true }))
    expect(html).toContain('multiple=""')
    expect(renderToString(React.createElement(FileUpload, null))).not.toContain('multiple')
  })

  it('replaces the default content with custom children', () => {
    const html = renderToString(
      React.createElement(
        FileUpload,
        null,
        React.createElement('p', null, 'Drop your résumé'),
      ),
    )
    expect(html).toContain('Drop your résumé')
    expect(html).not.toContain('>Drop files here')
  })

  it('appends a custom className to the root', () => {
    const html = renderToString(React.createElement(FileUpload, { className: 'my-upload' }))
    expect(html).toContain('my-upload')
  })

  it('renders a list that is given to it', () => {
    const html = renderToString(
      React.createElement(FileUpload, {
        files: [{ id: 'a', name: 'plan.pdf', size: 1024, type: '', status: 'uploading', progress: 40 }],
      }),
    )
    expect(html).toContain('plan.pdf')
    expect(html).toContain('aria-valuenow="40"')
  })

  it('says words of yours, and why a file failed that gives no reason', () => {
    const files: FileEntry[] = [
      { id: 'a', name: 'a.pdf', size: 1, type: '', status: 'uploading', progress: 40 },
      { id: 'b', name: 'b.pdf', size: 1, type: '', status: 'complete', progress: 100 },
      { id: 'c', name: 'c.pdf', size: 1, type: '', status: 'error', progress: 0 },
    ]
    const props = { files, accept: '.pdf', maxSize: 1024, onRetry: () => {}, onFilesChange: () => {} }
    expect(renderToString(React.createElement(FileUpload, props))).toMatch(/role="alert"[^>]*>Upload failed</)

    const html = renderToString(
      React.createElement(FileUpload, {
        ...props,
        labels: {
          title: 'Dateien hier ablegen',
          accepted: (types) => `Erlaubt: ${types}`,
          maxSize: (size) => `Bis ${size}`,
          uploaded: 'Fertig',
          failed: 'Fehlgeschlagen',
          uploading: (name) => `${name} wird geladen`,
          retry: (name) => `${name} noch einmal`,
          remove: (name) => `${name} entfernen`,
        },
      }),
    )
    for (const words of [
      'aria-label="Dateien hier ablegen"',
      '>Dateien hier ablegen</p>',
      'Erlaubt: PDF',
      'Bis 1.0 KB',
      'aria-label="Fertig"',
      '>Fehlgeschlagen<',
      'aria-label="a.pdf wird geladen"',
      'aria-label="c.pdf noch einmal"',
      'aria-label="b.pdf entfernen"',
    ]) {
      expect(html).toContain(words)
    }
  })

  it('renders no file list before any files are added', () => {
    const html = renderToString(React.createElement(FileUpload, null))
    expect(html).not.toContain('Remove ')
  })
})
