// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { act, useState } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { FileUpload, type FileEntry, type FileUploadProps } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const draw = (props: FileUploadProps = {}) => act(() => root.render(<FileUpload {...props} />))
const zone = () => container.querySelector<HTMLElement>('[role="button"]')!
const names = () => [...container.querySelectorAll('li bdi')].map((name) => name.textContent)
const file = (name: string) => new File(['hello'], name, { type: 'text/plain' })

function drag(type: string, init: { files?: File[]; relatedTarget?: Element | null } = {}) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, relatedTarget: init.relatedTarget ?? null })
  Object.defineProperty(event, 'dataTransfer', { value: { files: init.files ?? [] } })
  act(() => void zone().dispatchEvent(event))
}

describe('FileUpload list', () => {
  it('lists a dropped file with its size, and takes it off again', () => {
    draw()
    drag('drop', { files: [file('notes.txt')] })
    expect(names()).toEqual(['notes.txt'])
    expect(container.querySelector('li')!.textContent).toContain('5 B')

    act(() => container.querySelector<HTMLElement>('[aria-label="Remove notes.txt"]')!.click())
    expect(container.querySelector('li')).toBeNull()
  })

  it('keeps the files chosen so far when its handlers are written inline', () => {
    const seen: string[][] = []
    const props = (): FileUploadProps => ({
      multiple: true,
      onFilesSelected: (files) => seen.push(files.map((entry) => entry.name)),
    })
    draw(props())
    drag('drop', { files: [file('a.txt')] })
    draw(props())
    drag('drop', { files: [file('b.txt')] })
    expect(names()).toEqual(['a.txt', 'b.txt'])
    expect(seen).toEqual([['a.txt'], ['a.txt', 'b.txt']])
  })

  it('shows how far an upload is, that it is done, and why it failed', () => {
    const states: Partial<FileEntry>[] = [
      { status: 'uploading', progress: 42.4 },
      { status: 'complete', progress: 100 },
      { status: 'error', error: 'The connection was lost' },
    ]
    draw({ multiple: true, onFilesSelected: (files) => files.forEach((entry, i) => Object.assign(entry, states[i])) })
    drag('drop', { files: [file('a.txt'), file('b.txt'), file('c.txt')] })

    const [uploading, complete, failed] = container.querySelectorAll('li')
    const bar = uploading.querySelector('[role="progressbar"]')!
    expect(bar.getAttribute('aria-valuenow')).toBe('42')
    expect(bar.getAttribute('aria-label')).toBe('Uploading a.txt')
    expect(uploading.textContent).toContain('42%')
    expect(complete.querySelector('[role="progressbar"]')).toBeNull()
    expect(complete.querySelector('[role="img"]')!.getAttribute('aria-label')).toBe('Uploaded')
    expect(failed.textContent).toContain('The connection was lost')
    expect(failed.querySelector('[data-icon="error"]')).not.toBeNull()
  })
})

describe('the reason of a file', () => {
  it('shows only while the upload failed', () => {
    const files: FileEntry[] = [{ id: 'a', name: 'a.txt', size: 5, type: '', progress: 0, status: 'pending', error: 'Old reason' }]
    draw({ files })
    expect(container.textContent).not.toContain('Old reason')
  })
})

describe('a FileUpload that is disabled', () => {
  it('takes no files, and lets one on the list be removed', () => {
    const onFilesSelected = vi.fn()
    const onFilesChange = vi.fn()
    const files: FileEntry[] = [{ id: 'a', name: 'a.txt', size: 5, type: '', progress: 0, status: 'pending' }]
    draw({ disabled: true, files, onFilesSelected, onFilesChange })
    const input = container.querySelector('input')!
    input.click = vi.fn()

    expect(zone().getAttribute('aria-disabled')).toBe('true')
    expect(zone().tabIndex).toBe(-1)
    expect(input.disabled).toBe(true)
    drag('dragenter')
    expect(zone().className).toContain('cursor-not-allowed')
    drag('drop', { files: [file('b.txt')] })
    act(() => zone().click())
    act(() => void zone().dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true })))
    expect(input.click).not.toHaveBeenCalled()
    expect(onFilesSelected).not.toHaveBeenCalled()
    expect(onFilesChange).not.toHaveBeenCalled()

    act(() => container.querySelector<HTMLElement>('[aria-label="Remove a.txt"]')!.click())
    expect(onFilesChange).toHaveBeenCalledWith([])
  })
})

describe('FileUpload with a list the app keeps', () => {
  const entry = (id: string, more: Partial<FileEntry> = {}): FileEntry => ({
    id,
    name: `${id}.txt`,
    size: 5,
    type: 'text/plain',
    progress: 0,
    status: 'pending',
    ...more,
  })
  const press = (label: string) => {
    const button = container.querySelector<HTMLElement>(`[aria-label="${label}"]`)!
    act(() => {
      button.focus()
      button.click()
    })
  }

  it('shows how far each file is as the app says', () => {
    const files = [entry('a', { status: 'uploading', progress: 10 }), entry('b', { status: 'error', error: 'Too slow' })]
    draw({ files, onFilesChange: () => {} })
    expect(container.querySelector('[role="progressbar"]')!.getAttribute('aria-valuenow')).toBe('10')
    expect(container.querySelector('[role="alert"]')!.textContent).toBe('Too slow')

    draw({ files: [{ ...files[0], progress: 80 }], onFilesChange: () => {} })
    expect(container.querySelector('[role="progressbar"]')!.getAttribute('aria-valuenow')).toBe('80')
    expect(names()).toEqual(['a.txt'])
  })

  it('leaves the list to the app when files are added and removed', () => {
    const seen: string[][] = []
    const files = [entry('a')]
    draw({ multiple: true, files, onFilesChange: (next) => seen.push(next.map((file) => file.name)) })
    drag('drop', { files: [file('b.txt')] })
    press('Remove a.txt')
    expect(seen).toEqual([['a.txt', 'b.txt'], []])
    expect(names()).toEqual(['a.txt'])
  })

  it('cannot be removed from when nobody hears of it', () => {
    draw({ files: [entry('a')] })
    expect(container.querySelector('li button')).toBeNull()
  })

  it('goes from dropped, over failed and tried again, to removed', () => {
    const sent: string[] = []
    let patch = (_: Partial<FileEntry>) => {}
    let last: FileEntry | undefined
    function App() {
      const [files, setFiles] = useState<FileEntry[]>([])
      const send = (one: FileEntry) => {
        last = one
        sent.push(`${one.name} ${one.status} ${one.file?.size}`)
        patch = (change) => setFiles((all) => all.map((f) => (f.id === one.id ? { ...f, ...change } : f)))
        patch({ status: 'uploading' })
      }
      return (
        <FileUpload
          files={files}
          onFilesChange={setFiles}
          onFilesSelected={(all) => all.filter((f) => f.status === 'pending').forEach(send)}
          onRetry={send}
        />
      )
    }
    const status = () => container.querySelector('li')?.getAttribute('data-status')
    act(() => root.render(<App />))
    drag('drop', { files: [file('a.txt')] })
    expect(status()).toBe('uploading')

    act(() => patch({ status: 'error', error: 'The connection was lost', progress: 60 }))
    press('Retry a.txt')
    expect(status()).toBe('uploading')
    expect(last!.progress).toBe(0)
    expect(sent).toEqual(['a.txt pending 5', 'a.txt pending 5'])
    expect(container.querySelector('[role="alert"]')).toBeNull()
    expect(container.querySelector('[aria-label="Retry a.txt"]')).toBeNull()

    press('Remove a.txt')
    expect(container.querySelector('li')).toBeNull()
  })

  it('offers to try again only for a failed file, and only when the app can', () => {
    const files = [entry('a', { status: 'error', error: 'No' }), entry('b', { status: 'complete' })]
    draw({ files })
    expect(container.querySelector('[aria-label^="Retry"]')).toBeNull()
    draw({ files, onRetry: () => {} })
    expect([...container.querySelectorAll('[aria-label^="Retry"]')].map((b) => b.getAttribute('aria-label'))).toEqual(['Retry a.txt'])
  })

  it('tells of a removal in its own list too, and tries again there', () => {
    const seen: string[][] = []
    const retried: string[] = []
    draw({
      onFilesSelected: (files) => Object.assign(files[0], { status: 'error', error: 'No' }),
      onFilesChange: (files) => seen.push(files.map((f) => f.status)),
      onRetry: (one) => retried.push(one.name),
    })
    drag('drop', { files: [file('a.txt')] })
    press('Retry a.txt')
    press('Remove a.txt')
    expect(retried).toEqual(['a.txt'])
    expect(seen).toEqual([['pending'], ['pending'], []])
  })

  it('keeps the keyboard near when a button goes away', () => {
    function App() {
      const [files, setFiles] = useState([entry('a', { status: 'error', error: 'No' }), entry('b')])
      return <FileUpload files={files} onFilesChange={setFiles} onRetry={() => {}} />
    }
    act(() => root.render(<App />))
    press('Retry a.txt')
    expect(document.activeElement).toBe(container.querySelectorAll('li')[0])
    press('Remove a.txt')
    expect(document.activeElement).toBe(container.querySelector('li'))
    press('Remove b.txt')
    expect(document.activeElement).toBe(zone())
  })
})

describe('FileUpload drop zone', () => {
  it('stays lit while files are moved over what is inside it', () => {
    draw()
    const lit = () => zone().className.includes('border-dragging')
    expect(lit()).toBe(false)
    drag('dragenter')
    expect(lit()).toBe(true)
    drag('dragleave', { relatedTarget: zone().querySelector('p') })
    expect(lit()).toBe(true)
    drag('dragleave', { relatedTarget: document.body })
    expect(lit()).toBe(false)
  })

  it('opens the file dialog with Enter and Space', () => {
    draw()
    const click = vi.spyOn(container.querySelector('input')!, 'click').mockImplementation(() => {})
    for (const key of ['Enter', ' ', 'a']) {
      act(() => void zone().dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true })))
    }
    expect(click).toHaveBeenCalledTimes(2)
  })

  it('reads its limits out with its name', () => {
    draw({ accept: 'image/*', maxSize: 2048 })
    const hint = document.getElementById(zone().getAttribute('aria-describedby')!)!
    expect(hint.textContent).toBe('Accepted: ImagesMax size: 2.0 KB')
  })
})
