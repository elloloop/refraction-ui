import { describe, it, expect } from 'vitest'
import type { ComposerDraft, ComposerDraftStore, ComposerTrigger } from '../src/index.js'
import {
  appendHistory,
  capHistory,
  caretOnFirstLine,
  caretOnLastLine,
  countLines,
  defaultPasteLabel,
  expandRange,
  expandTokens,
  resolvePasteCollapse,
  searchHistory,
  shouldCollapsePaste,
  DEFAULT_COLLAPSE_MIN_CHARS,
  DEFAULT_COLLAPSE_MIN_LINES,
} from '../src/index.js'
import { backspace, makeComposer, mentionTrigger, typeText } from './helpers.js'

const SHELL = { id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command' }

function memoryStore(): ComposerDraftStore & { data: Map<string, ComposerDraft> } {
  const data = new Map<string, ComposerDraft>()
  return {
    data,
    read: (key) => data.get(key) ?? null,
    write: (key, draft) => void data.set(key, draft),
    clear: (key) => void data.delete(key),
  }
}

function slashTrigger(overrides: Partial<ComposerTrigger> = {}): ComposerTrigger {
  return {
    id: 'command',
    symbol: '/',
    scope: 'startOfMessage',
    resolve: (query) =>
      [
        { id: 'review', display: 'review', hint: '<pull request>' },
        { id: 'compact', display: 'compact' },
        { id: 'blank', display: 'blank', hint: '   ' },
      ].filter((c) => c.display.startsWith(query)),
    ...overrides,
  }
}

const LONG = Array.from({ length: 12 }, (_, i) => `line ${i + 1}`).join('\n')

describe('Prefix modes', () => {
  it('enters a mode when its symbol is typed first, and does not keep the symbol', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, '!')
    expect(c.getState()).toMatchObject({ prefixMode: 'shell', value: '', selection: { start: 0, end: 0 } })
    typeText(c, 'ls -la')
    expect(c.getState().value).toBe('ls -la')
  })

  it('enters a mode from a paste that starts with the symbol', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    c.pasteText('!git status')
    expect(c.getState()).toMatchObject({ prefixMode: 'shell', value: 'git status' })
  })

  it('keeps the symbol when the field holds text, or when the write is programmatic', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, 'hi !')
    expect(c.getState()).toMatchObject({ prefixMode: null, value: 'hi !' })
    const d = makeComposer({ prefixModes: [SHELL] })
    d.setValue('!x', undefined, { programmatic: true })
    expect(d.getState()).toMatchObject({ prefixMode: null, value: '!x' })
  })

  it('ignores a mode whose symbol is empty', () => {
    const c = makeComposer({ prefixModes: [{ id: 'none', symbol: '', label: 'None' }] })
    typeText(c, 'a')
    expect(c.getState()).toMatchObject({ prefixMode: null, value: 'a' })
  })

  it('leaves the mode on Backspace in the empty field, and only then', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    expect(c.exitPrefixMode()).toBe(false)
    typeText(c, '!a')
    expect(c.exitPrefixMode()).toBe(false)
    backspace(c)
    expect(c.exitPrefixMode()).toBe(true)
    expect(c.getState().prefixMode).toBeNull()
  })

  it('is set and cleared by the host; an unknown id is ignored', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    c.setPrefixMode('nope')
    expect(c.getState().prefixMode).toBeNull()
    c.setPrefixMode('shell')
    expect(c.getState().prefixMode).toBe('shell')
    c.setPrefixMode('shell')
    expect(c.getState().prefixMode).toBe('shell')
    c.setPrefixMode(null)
    expect(c.getState().prefixMode).toBeNull()
    c.setDisabled(true)
    c.setPrefixMode('shell')
    expect(c.getState().prefixMode).toBeNull()
  })

  it('names the mode in the submission, then leaves it', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, '!pwd')
    expect(c.submit()).toMatchObject({ plainText: 'pwd', prefixMode: 'shell' })
    expect(c.getState().prefixMode).toBeNull()
    typeText(c, 'hello')
    expect(c.submit()).not.toHaveProperty('prefixMode')
  })

  it('arms only the triggers that list the mode', () => {
    const c = makeComposer({ prefixModes: [SHELL], triggers: [slashTrigger(), mentionTrigger({ prefixModes: ['shell'] })] })
    typeText(c, '!/rev')
    expect(c.getState().activeTrigger).toBeNull()
    c.setValue('', { start: 0, end: 0 })
    typeText(c, '@Al')
    expect(c.getState().activeTrigger).toMatchObject({ triggerId: 'mention', query: 'Al' })
  })

  it('keeps the mode in the draft and restores it; an unknown saved mode is dropped', async () => {
    const store = memoryStore()
    const c = makeComposer({ prefixModes: [SHELL], draftStore: store, draftKey: 'k', draftDebounceMs: 0 })
    typeText(c, '!make')
    await new Promise((r) => setTimeout(r, 5))
    expect(store.data.get('k')).toMatchObject({ value: 'make', prefixMode: 'shell' })
    const restored = makeComposer({ prefixModes: [SHELL], draftStore: store, draftKey: 'k' })
    expect(restored.getState()).toMatchObject({ value: 'make', prefixMode: 'shell' })
    store.data.set('k', { value: 'x', tokens: [], attachmentIds: [], updatedAt: 1, prefixMode: 'gone' })
    expect(makeComposer({ prefixModes: [SHELL], draftStore: store, draftKey: 'k' }).getState().prefixMode).toBeNull()
  })

  it('is put aside by an edit of a sent message and back by cancelling it', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, '!ls')
    c.beginEdit({ value: 'old', messageId: 'm1' })
    expect(c.getState().prefixMode).toBeNull()
    c.cancelEdit()
    expect(c.getState()).toMatchObject({ prefixMode: 'shell', value: 'ls' })
  })

  it('survives going from one edit to another', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, '!ls')
    c.beginEdit({ value: 'old', messageId: 'm1' })
    c.beginEdit({ value: 'older', messageId: 'm2' })
    c.cancelEdit()
    expect(c.getState()).toMatchObject({ prefixMode: 'shell', value: 'ls' })
  })

  it('is cleared by reset', () => {
    const c = makeComposer({ prefixModes: [SHELL] })
    typeText(c, '!ls')
    c.reset()
    expect(c.getState().prefixMode).toBeNull()
  })
})

describe('History walk', () => {
  const sent = [{ text: 'first' }, { text: 'second\nline two' }, { text: 'third', prefixMode: 'shell' }]

  it('ArrowUp shows older messages, keeping the draft; ArrowDown walks back to it', () => {
    const c = makeComposer({ history: sent, prefixModes: [SHELL] })
    typeText(c, 'draft')
    expect(c.historyPrevious()).toBe(true)
    expect(c.getState()).toMatchObject({ value: 'third', prefixMode: 'shell', browsingHistory: true })
    expect(c.historyPrevious()).toBe(true)
    expect(c.getState()).toMatchObject({ value: 'second\nline two', prefixMode: null })
    // The caret ends the entry, on its last line: ArrowUp first moves it up natively.
    expect(c.historyPrevious()).toBe(false)
    c.setSelection({ start: 0, end: 0 })
    expect(c.historyPrevious()).toBe(true)
    expect(c.getState().value).toBe('first')
    expect(c.historyPrevious()).toBe(false)
    expect(c.historyNext()).toBe(true)
    expect(c.getState().value).toBe('second\nline two')
    c.setSelection({ start: 0, end: 0 })
    expect(c.historyNext()).toBe(false)
    c.setSelection({ start: 15, end: 15 })
    expect(c.historyNext()).toBe(true)
    expect(c.historyNext()).toBe(true)
    expect(c.getState()).toMatchObject({ value: 'draft', browsingHistory: false, prefixMode: null })
    expect(c.historyNext()).toBe(false)
  })

  it('brings back a draft that held a collapsed paste', () => {
    const c = makeComposer({ history: [{ text: 'old' }], collapsePastes: true })
    c.pasteText(LONG)
    c.historyPrevious()
    expect(c.getState().tokens).toEqual([])
    c.historyNext()
    expect(c.getState().tokens).toHaveLength(1)
    c.pasteText(LONG)
    expect(c.getState().tokens[1]?.display).toBe('[Pasted text #2 +12 lines]')
  })

  it('refuses with no history, below the first line, with a selection, or a menu open', () => {
    expect(makeComposer().historyPrevious()).toBe(false)
    const c = makeComposer({ history: sent, triggers: [mentionTrigger()] })
    c.setValue('a\nb', { start: 3, end: 3 })
    expect(c.historyPrevious()).toBe(false)
    c.setValue('ab', { start: 0, end: 2 })
    expect(c.historyPrevious()).toBe(false)
    c.setValue('', { start: 0, end: 0 })
    typeText(c, '@')
    expect(c.getState().suggestion.isOpen).toBe(true)
    expect(c.historyPrevious()).toBe(false)
    expect(c.historyNext()).toBe(false)
  })

  it('refuses while disabled, read-only or composing', () => {
    const c = makeComposer({ history: sent })
    c.setComposing(true)
    expect(c.historyPrevious()).toBe(false)
    c.setComposing(false)
    c.setReadOnly(true)
    expect(c.historyPrevious()).toBe(false)
    c.setReadOnly(false)
    c.setDisabled(true)
    expect(c.historyPrevious()).toBe(false)
  })

  it('an edit ends the walk: the edited text is the draft', () => {
    const c = makeComposer({ history: sent })
    c.historyPrevious()
    typeText(c, '!')
    expect(c.getState()).toMatchObject({ value: 'third!', browsingHistory: false })
    expect(c.historyNext()).toBe(false)
  })

  it('a sent message joins the history once; blank ones do not; the cap drops the oldest', () => {
    const c = makeComposer({ maxHistory: 2, prefixModes: [SHELL] })
    typeText(c, 'one')
    c.submit()
    typeText(c, 'one')
    c.submit()
    typeText(c, '!two')
    c.submit()
    typeText(c, 'three')
    c.submit()
    c.historyPrevious()
    expect(c.getState().value).toBe('three')
    c.historyPrevious()
    expect(c.getState()).toMatchObject({ value: 'two', prefixMode: 'shell' })
    expect(c.historyPrevious()).toBe(false)
  })

  it('setHistory replaces the list and ends the walk', () => {
    const c = makeComposer({ history: sent })
    c.historyPrevious()
    c.setHistory([{ text: 'only' }])
    expect(c.getState().browsingHistory).toBe(false)
    c.setValue('', { start: 0, end: 0 })
    c.historyPrevious()
    expect(c.getState().value).toBe('only')
  })

  it('is left by reset and by an edit of a sent message', () => {
    const c = makeComposer({ history: sent })
    c.historyPrevious()
    c.reset()
    expect(c.getState().browsingHistory).toBe(false)
    c.historyPrevious()
    c.beginEdit({ value: 'x', messageId: 'm' })
    expect(c.getState().browsingHistory).toBe(false)
  })
})

describe('History search', () => {
  const sent = [
    { text: 'npm test' },
    { text: 'git status', prefixMode: 'shell' },
    { text: 'npm run build' },
    { text: 'npm test' },
  ]

  it('lists matches newest first, each once; Enter takes the chosen one into the field', () => {
    const c = makeComposer({ history: sent, prefixModes: [SHELL] })
    expect(c.openHistorySearch()).toBe(true)
    expect(c.getState().historySearch.matches.map((m) => m.text)).toEqual(['npm test', 'npm run build', 'git status'])
    c.setHistorySearchQuery('NPM')
    expect(c.getState().historySearch).toMatchObject({ query: 'NPM', activeIndex: 0 })
    expect(c.getState().historySearch.matches.map((m) => m.text)).toEqual(['npm test', 'npm run build'])
    c.moveHistorySearchNext()
    expect(c.getState().historySearch.activeIndex).toBe(1)
    c.moveHistorySearchNext()
    expect(c.getState().historySearch.activeIndex).toBe(0)
    c.moveHistorySearchPrevious()
    expect(c.getState().historySearch.activeIndex).toBe(1)
    expect(c.applyEnter({ shiftPressed: false })).toBe('committed-suggestion')
    expect(c.getState()).toMatchObject({ value: 'npm run build', historySearch: { isOpen: false } })
  })

  it('takes a match back into its prefix mode', () => {
    const c = makeComposer({ history: sent, prefixModes: [SHELL] })
    c.openHistorySearch()
    c.setHistorySearchQuery('git')
    expect(c.acceptHistorySearch()).toBe(true)
    expect(c.getState()).toMatchObject({ value: 'git status', prefixMode: 'shell' })
  })

  it('with no match, accepting closes and changes nothing; moving does nothing', () => {
    const c = makeComposer({ history: sent })
    typeText(c, 'kept')
    c.openHistorySearch()
    c.setHistorySearchQuery('zzz')
    c.moveHistorySearchNext()
    c.moveHistorySearchPrevious()
    expect(c.applyEnter({ shiftPressed: false })).toBe('noop')
    expect(c.getState()).toMatchObject({ value: 'kept', historySearch: { isOpen: false } })
  })

  it('closes without a change; calls while closed do nothing', () => {
    const c = makeComposer({ history: sent })
    c.setHistorySearchQuery('npm')
    c.moveHistorySearchNext()
    c.closeHistorySearch()
    expect(c.acceptHistorySearch()).toBe(false)
    c.openHistorySearch()
    c.closeHistorySearch()
    expect(c.getState().historySearch.isOpen).toBe(false)
  })

  it('refuses to open while disabled, read-only or composing; blocks the history walk while open', () => {
    const c = makeComposer({ history: sent })
    c.setComposing(true)
    expect(c.openHistorySearch()).toBe(false)
    c.setComposing(false)
    c.setReadOnly(true)
    expect(c.openHistorySearch()).toBe(false)
    c.setReadOnly(false)
    expect(c.openHistorySearch()).toBe(true)
    expect(c.historyPrevious()).toBe(false)
  })

  it('a new history while searching searches the new list', () => {
    const c = makeComposer({ history: sent })
    c.openHistorySearch()
    c.setHistorySearchQuery('make')
    c.setHistory([{ text: 'make all' }])
    expect(c.getState().historySearch.matches).toEqual([{ text: 'make all' }])
  })
})

describe('Collapsed pastes', () => {
  it('a long paste becomes one token that stands for the whole text', () => {
    const c = makeComposer({ collapsePastes: true })
    typeText(c, 'see ')
    c.pasteText(LONG)
    const s = c.getState()
    expect(s.value).toBe('see [Pasted text #1 +12 lines]')
    expect(s.tokens).toEqual([expect.objectContaining({ triggerId: 'paste', expandsTo: LONG })])
    typeText(c, ' ok')
    const output = c.serialize()
    expect(output.plainText).toBe(`see ${LONG} ok`)
    expect(output.tokens).toEqual([{ type: 'paste', id: expect.any(String), display: LONG, start: 4, end: 4 + LONG.length }])
    const submission = c.submit()
    expect(submission?.plainText).toBe(`see ${LONG} ok`)
    expect(submission?.tokens[0]).toMatchObject({ start: 4, end: 4 + LONG.length })
  })

  it("numbers the message's collapsed pastes and starts again after a send", () => {
    const c = makeComposer({ collapsePastes: { minLines: 2, label: ({ index, chars }) => `<${index}:${chars}>` } })
    c.pasteText('a\nb')
    c.pasteText('c\nd')
    expect(c.getState().value).toBe('<1:3><2:3>')
    c.submit()
    c.pasteText('e\nf')
    expect(c.getState().value).toBe('<1:3>')
  })

  it('collapses by length alone, and leaves short or blank pastes as they are', () => {
    const c = makeComposer({ collapsePastes: { minChars: 5 } })
    c.pasteText('abcdef')
    expect(c.getState().tokens).toHaveLength(1)
    const d = makeComposer({ collapsePastes: true })
    d.pasteText('short')
    d.pasteText(' \n \n \n \n \n \n \n \n \n \n ')
    expect(d.getState().tokens).toEqual([])
    const off = makeComposer()
    off.pasteText(LONG)
    expect(off.getState().value).toBe(LONG)
  })

  it('replaces a selection, removing the tokens inside it', () => {
    const c = makeComposer({ collapsePastes: true, triggers: [mentionTrigger()] })
    typeText(c, 'hi @Ali')
    c.applySuggestion(0)
    c.setSelection({ start: 0, end: c.getState().value.length })
    c.pasteText(LONG)
    expect(c.getState().tokens).toHaveLength(1)
    expect(c.getState().tokens[0]?.triggerId).toBe('paste')
  })

  it('is refused whole when its label would pass the length budget', () => {
    const events: string[] = []
    const c = makeComposer({ collapsePastes: true, maxLength: 10, onEvent: (e) => events.push(e.type) })
    c.pasteText(LONG)
    expect(c.getState().value).toBe('')
    expect(events).toContain('insert-rejected')
    c.pasteText('ab\ncd\nef\ngh\nij\nkl\nmn\nop\nqr\nst')
    expect(c.getState().value).toBe('')
  })

  it('copies and cuts as the whole text', () => {
    const c = makeComposer({ collapsePastes: true })
    typeText(c, 'x')
    c.pasteText(LONG)
    c.setSelection({ start: 0, end: c.getState().value.length })
    expect(c.copySelection()).toBe(`x${LONG}`)
    expect(c.cutSelection()).toBe(`x${LONG}`)
    expect(c.getState().value).toBe('')
    // The clipboard holds the text itself; pasting it collapses it again.
    c.pasteText(`x${LONG}`)
    expect(c.getState().tokens).toHaveLength(1)
  })

  it('gives the validator the expanded text', () => {
    let seen = ''
    const c = makeComposer({
      collapsePastes: true,
      validator: (text) => {
        seen = text
        return { isValid: true }
      },
    })
    c.pasteText(LONG)
    c.submit()
    expect(seen).toBe(LONG)
  })

  it('a restored draft keeps counting its pastes', () => {
    const store = memoryStore()
    store.data.set('k', {
      value: '[P]',
      tokens: [{ triggerId: 'paste', symbol: '', id: 'p1', label: '[P]', display: '[P]', expandsTo: 'x', start: 0, end: 3 }],
      attachmentIds: [],
      updatedAt: 1,
    })
    const c = makeComposer({ collapsePastes: { minLines: 2 }, draftStore: store, draftKey: 'k' })
    c.pasteText('a\nb')
    expect(c.getState().tokens[1]?.display).toBe('[Pasted text #2 +2 lines]')
  })

  it('while composing, a paste is not collapsed', () => {
    const c = makeComposer({ collapsePastes: true })
    c.setComposing(true)
    c.pasteText(LONG)
    expect(c.getState().tokens).toEqual([])
  })
})

describe('Argument hints', () => {
  it("shows a candidate's hint after its token until the arguments are typed", () => {
    const c = makeComposer({ triggers: [slashTrigger()] })
    typeText(c, '/rev')
    c.applySuggestion(0)
    expect(c.getState()).toMatchObject({ value: '/review', hint: '<pull request>' })
    typeText(c, ' ')
    expect(c.getState().hint).toBe('<pull request>')
    typeText(c, '12')
    expect(c.getState().hint).toBeNull()
  })

  it('hides when the caret leaves, text is selected, or the token goes', () => {
    const c = makeComposer({ triggers: [slashTrigger()] })
    typeText(c, '/rev')
    c.applySuggestion(0)
    c.setSelection({ start: 0, end: 0 })
    expect(c.getState().hint).toBeNull()
    c.setSelection({ start: 0, end: 7 })
    expect(c.getState().hint).toBeNull()
    c.setSelection({ start: 7, end: 7 })
    expect(c.getState().hint).toBe('<pull request>')
    backspace(c)
    expect(c.getState().hint).toBeNull()
  })

  it('hides when the token is gone though the caret still rests at its end', () => {
    const c = makeComposer({ triggers: [slashTrigger()] })
    typeText(c, '/rev')
    c.applySuggestion(0)
    c.setValue('abcdefg', { start: 7, end: 7 }, { programmatic: true })
    expect(c.getState().tokens).toEqual([])
    expect(c.getState().hint).toBeNull()
  })

  it('shows nothing for a candidate without a hint, or with a blank one', () => {
    const c = makeComposer({ triggers: [slashTrigger()] })
    typeText(c, '/com')
    c.applySuggestion(0)
    expect(c.getState().hint).toBeNull()
    const d = makeComposer({ triggers: [slashTrigger()] })
    typeText(d, '/bla')
    d.applySuggestion(0)
    expect(d.getState().hint).toBeNull()
  })

  it('is cleared by sending, reset, a history entry and an edit of a sent message', () => {
    const c = makeComposer({ triggers: [slashTrigger()], history: [{ text: 'h' }] })
    const commit = () => {
      c.setValue('', { start: 0, end: 0 })
      typeText(c, '/rev')
      c.applySuggestion(0)
      expect(c.getState().hint).not.toBeNull()
    }
    commit()
    c.submit()
    expect(c.getState().hint).toBeNull()
    commit()
    c.reset()
    expect(c.getState().hint).toBeNull()
    commit()
    c.beginEdit({ value: '/review', messageId: 'm' })
    expect(c.getState().hint).toBeNull()
    c.cancelEdit()
    c.setValue('', { start: 0, end: 0 })
    typeText(c, '/rev')
    c.applySuggestion(0)
    c.setSelection({ start: 0, end: 0 })
    c.historyPrevious()
    c.setSelection({ start: 1, end: 1 })
    expect(c.getState().hint).toBeNull()
  })
})

describe('After destroy', () => {
  it('the new calls do nothing', () => {
    const c = makeComposer({ prefixModes: [SHELL], history: [{ text: 'a' }] })
    c.destroy()
    c.setPrefixMode('shell')
    c.setHistory([{ text: 'b' }])
    c.setHistorySearchQuery('a')
    c.moveHistorySearchNext()
    c.moveHistorySearchPrevious()
    c.closeHistorySearch()
    expect(c.exitPrefixMode()).toBe(false)
    expect(c.historyPrevious()).toBe(false)
    expect(c.historyNext()).toBe(false)
    expect(c.openHistorySearch()).toBe(false)
    expect(c.acceptHistorySearch()).toBe(false)
    expect(c.getState()).toMatchObject({ prefixMode: null, browsingHistory: false })
  })
})

describe('History and paste helpers', () => {
  it("finds the caret's line", () => {
    expect(caretOnFirstLine('\nab', 0)).toBe(true)
    expect(caretOnFirstLine('a\nb', 1)).toBe(true)
    expect(caretOnFirstLine('a\nb', 2)).toBe(false)
    expect(caretOnLastLine('a\nb', 1)).toBe(false)
    expect(caretOnLastLine('a\nb', 2)).toBe(true)
  })

  it('appends, caps and searches', () => {
    expect(appendHistory([{ text: 'a' }], { text: '  ' }, 5)).toEqual([{ text: 'a' }])
    expect(appendHistory([{ text: 'a' }], { text: 'a' }, 5)).toEqual([{ text: 'a' }])
    expect(appendHistory([{ text: 'a' }], { text: 'a', prefixMode: 'shell' }, 5)).toHaveLength(2)
    expect(appendHistory([{ text: 'a' }, { text: 'b' }], { text: 'c' }, 2)).toEqual([{ text: 'b' }, { text: 'c' }])
    expect(capHistory([{ text: 'a' }], 0)).toEqual([])
    expect(searchHistory([{ text: 'Alpha' }, { text: 'beta' }], 'ALP')).toEqual([{ text: 'Alpha' }])
  })

  it('resolves the paste rules', () => {
    expect(resolvePasteCollapse(undefined)).toBeNull()
    expect(resolvePasteCollapse(false)).toBeNull()
    expect(resolvePasteCollapse(true)).toMatchObject({ minLines: DEFAULT_COLLAPSE_MIN_LINES, minChars: DEFAULT_COLLAPSE_MIN_CHARS })
    expect(defaultPasteLabel({ index: 3, lines: 7, chars: 40 })).toBe('[Pasted text #3 +7 lines]')
    expect(countLines('a\r\nb\nc')).toBe(3)
    expect(shouldCollapsePaste('a\nb', null)).toBe(false)
  })

  it('expands tokens and ranges', () => {
    const tokens = [
      { triggerId: 'paste', symbol: '', id: 'p', label: '[P]', display: '[P]', expandsTo: 'XYZ', start: 2, end: 5 },
      { triggerId: 'mention', symbol: '@', id: 'u', label: 'Al', display: '@Al', start: 0, end: 2 - 0 - 0 },
    ]
    expect(expandTokens('@A[P]!', [tokens[0]!]).text).toBe('@AXYZ!')
    expect(expandRange('ab[P]cd', [{ ...tokens[0]!, start: 2, end: 5 }], 1, 6)).toBe('bXYZc')
    expect(expandRange('ab[P]cd', [{ ...tokens[0]!, start: 2, end: 5 }], 3, 6)).toBe('P]c')
  })
})
