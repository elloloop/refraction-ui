// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { fileUploadDropZoneVariants, type FileEntry, type FileStatus } from '@refraction-ui/file-upload'
import { initFileUploads } from '../src/file-upload-client.js'

// The markup FileUploadItem.astro and FileUpload.astro render, without looks.
const ROW = (status: FileStatus, id = '', label = '') => `
  <li tabindex="-1" data-status="${status}" ${id && `data-rfr-file-upload-id="${id}"`}>
    <div><bdi data-rfr-file-upload-name></bdi></div>
    <span data-rfr-file-upload-size></span>
    ${status === 'uploading' ? '<span data-rfr-file-upload-percent></span><div role="progressbar"><div></div></div>' : ''}
    ${status === 'error' ? '<div role="alert" data-rfr-file-upload-reason="Fehlgeschlagen"></div><button data-rfr-file-upload-retry></button>' : ''}
    <button data-rfr-file-upload-remove ${label && `data-rfr-file-upload-label="${label}"`}></button>
  </li>`

const UPLOAD = (attrs = '', files: FileEntry[] = []) => `
  <div data-rfr-file-upload ${attrs} data-rfr-file-upload-files='${JSON.stringify(files)}'>
    <input data-rfr-file-upload-input type="file" />
    <div data-rfr-file-upload-dropzone tabindex="0" class="idle"
      data-rfr-file-upload-idle="idle" data-rfr-file-upload-dragging="${fileUploadDropZoneVariants({ state: 'dragging' })}"><p></p></div>
    <ul data-rfr-file-upload-list style="${files.length ? '' : 'display: none;'}">${files.map((f) => ROW(f.status, f.id)).join('')}</ul>
    ${(['pending', 'uploading', 'complete', 'error'] as const)
      .map((status) => `<template data-rfr-file-upload-item="${status}">${ROW(status)}</template>`)
      .join('')}
  </div>`

const entry = (id: string, more: Partial<FileEntry> = {}): FileEntry => ({
  id,
  name: `${id}.txt`,
  size: 5,
  type: 'text/plain',
  progress: 0,
  status: 'pending',
  ...more,
})

let sent: Array<[string, any]> // eslint-disable-line @typescript-eslint/no-explicit-any
const EVENTS = ['change', 'retry', 'error'].map((name) => `rfr-file-upload-${name}`)
const hear = (event: Event) => void sent.push([event.type.slice('rfr-file-upload-'.length), (event as CustomEvent).detail])

beforeEach(() => {
  sent = []
  EVENTS.forEach((name) => document.addEventListener(name, hear))
})
afterEach(() => {
  EVENTS.forEach((name) => document.removeEventListener(name, hear))
  document.body.innerHTML = ''
})

const upload = () => document.querySelector<HTMLElement>('[data-rfr-file-upload]')!
const zone = () => document.querySelector<HTMLElement>('[data-rfr-file-upload-dropzone]')!
const list = () => document.querySelector<HTMLElement>('[data-rfr-file-upload-list]')!
const rows = () => [...list().children] as HTMLElement[]
const names = () => rows().map((row) => row.querySelector('bdi')!.textContent)
const button = (label: string) => [...document.querySelectorAll<HTMLElement>('[aria-label]')].find((element) => element.getAttribute('aria-label') === label)!

function start(attrs?: string, files?: FileEntry[]) {
  document.body.innerHTML = UPLOAD(attrs, files)
  initFileUploads()
}
function drag(type: string, files: File[] = [], relatedTarget: Element | null = null) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, relatedTarget })
  Object.defineProperty(event, 'dataTransfer', { value: { files } })
  zone().dispatchEvent(event)
}
const file = (name: string, type = 'text/plain') => new File(['hello'], name, { type })
const set = (files: FileEntry[]) => upload().dispatchEvent(new CustomEvent('rfr-file-upload-set', { detail: { files } }))

describe('the list', () => {
  it('takes dropped files, says so with the files themselves, and removes one', () => {
    start('data-rfr-file-upload-multiple="true"')
    const a = file('a.txt')
    drag('drop', [a, file('b.txt')])
    expect(names()).toEqual(['a.txt', 'b.txt'])
    expect(rows()[0].textContent).toContain('5 B')
    expect(list().style.display).toBe('')
    expect(sent[0][1].files[0]).toMatchObject({ name: 'a.txt', size: 5, status: 'pending', file: a })

    button('Remove a.txt').click()
    button('Remove b.txt').click()
    expect(sent.map(([name, detail]) => [name, detail.files.length])).toEqual([['change', 2], ['change', 1], ['change', 0]])
    expect(list().style.display).toBe('none')
  })

  it('refuses what is too large, of another type or too many', () => {
    start('data-rfr-file-upload-multiple="true" data-rfr-file-upload-max-files="1" data-rfr-file-upload-max-size="8" data-rfr-file-upload-accept=".txt"')
    drag('drop', [file('a.png', 'image/png'), new File(['far too long'], 'b.txt'), file('c.txt'), file('d.txt')])
    expect(names()).toEqual(['c.txt'])
    expect(sent[0]).toEqual([
      'error',
      {
        errors: [
          { file: 'a.png', code: 'type', message: 'File type not accepted' },
          { file: 'b.txt', code: 'size', message: 'File too large (max 8 B)' },
          { file: 'd.txt', code: 'count', message: 'Maximum of 1 files allowed' },
        ],
      },
    ])
  })

  it('starts with the files the page was made with', () => {
    start('data-rfr-file-upload-multiple="true"', [entry('a'), entry('b', { status: 'complete' })])
    drag('drop', [file('c.txt')])
    expect(names()).toEqual(['a.txt', 'b.txt', 'c.txt'])
  })
})

describe('a list the page keeps', () => {
  it('shows how far each file is, in the row it already has', () => {
    start()
    set([entry('a', { status: 'uploading', progress: 10 }), entry('b')])
    const [first, second] = rows()
    button('Remove a.txt').focus()
    set([entry('a', { status: 'uploading', progress: 62.4 }), entry('b')])
    expect(rows()).toEqual([first, second])
    expect(document.activeElement).toBe(button('Remove a.txt'))
    const bar = first.querySelector('[role="progressbar"]')!
    expect(bar.getAttribute('aria-valuenow')).toBe('62')
    expect(bar.getAttribute('aria-label')).toBe('Uploading a.txt')
    expect((bar.firstElementChild as HTMLElement).style.width).toBe('62.4%')
    expect(first.textContent).toContain('62%')
    expect(sent).toEqual([])
  })

  it('changes a row with its status, and keeps the keyboard on it', () => {
    start()
    set([entry('a', { status: 'uploading' }), entry('b')])
    button('Remove a.txt').focus()
    set([entry('a', { status: 'error', error: 'The connection was lost' }), entry('b')])
    expect(rows().map((row) => row.dataset.status)).toEqual(['error', 'pending'])
    const reason = rows()[0].querySelector<HTMLElement>('[role="alert"]')!
    expect(reason.textContent).toBe('The connection was lost')
    set([entry('a', { status: 'error' }), entry('b')])
    expect(reason.textContent).toBe('Fehlgeschlagen')
    expect(document.activeElement).toBe(button('Remove a.txt'))
  })

  it('follows the order and the length of the list', () => {
    start()
    set([entry('a'), entry('b'), entry('c')])
    set([entry('c'), entry('a'), entry('d')])
    expect(names()).toEqual(['c.txt', 'a.txt', 'd.txt'])
  })

  it('tries a failed file again', () => {
    start()
    set([entry('a', { status: 'error', error: 'No', progress: 70 })])
    button('Retry a.txt').focus()
    button('Retry a.txt').click()
    expect(sent.map(([name]) => name)).toEqual(['change', 'retry'])
    expect(sent[1][1].file).toMatchObject({ id: 'a', status: 'pending', progress: 0, error: undefined })
    expect(rows()[0].dataset.status).toBe('pending')
    expect(document.activeElement).toBe(rows()[0])
  })

  it('goes on from the next file, then from the drop zone, after a removal', () => {
    start('', [entry('a'), entry('b')])
    set([entry('a'), entry('b')])
    button('Remove a.txt').click()
    expect(document.activeElement).toBe(rows()[0])
    button('Remove b.txt').click()
    expect(document.activeElement).toBe(zone())
  })
})

describe('words of the page', () => {
  it('has the name of the file in them', () => {
    start()
    const pattern = document.querySelector('template[data-rfr-file-upload-item="pending"]')!
    pattern.innerHTML = ROW('pending', '', '{name} entfernen')
    set([entry('$& a')])
    expect(button('$& a.txt entfernen')).toBeDefined()
  })
})

describe('the drop zone', () => {
  it('takes no files while disabled', () => {
    start('data-rfr-file-upload-disabled="true"', [entry('a')])
    let opened = 0
    document.querySelector('input')!.click = () => void opened++
    drag('dragenter')
    expect(zone().className).toBe('idle')
    drag('drop', [file('b.txt')])
    zone().click()
    zone().dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }))
    expect(opened).toBe(0)
    expect(sent).toEqual([])
    set([entry('a')])
    button('Remove a.txt').click()
    expect(sent.map(([name]) => name)).toEqual(['change'])
  })

  it('stays lit while files are moved over what is inside it', () => {
    start()
    drag('dragenter')
    expect(zone().className).toContain('border-dragging')
    drag('dragleave', [], zone().querySelector('p'))
    expect(zone().className).toContain('border-dragging')
    drag('dragleave', [], document.body)
    expect(zone().className).toBe('idle')
  })

  it('opens the file dialog, once, also when it is set up twice', () => {
    start()
    initFileUploads()
    let opened = 0
    document.querySelector('input')!.click = () => void opened++
    zone().click()
    for (const key of ['Enter', ' ', 'a']) zone().dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true }))
    expect(opened).toBe(3)
  })
})
