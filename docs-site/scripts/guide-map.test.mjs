// @vitest-environment node
import { cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import path from 'node:path'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { places, readGuides, splitGuide, statesOf, writeGuideMap } from './guide-map.mjs'

const headings = {
  layout: ['Use it when', 'Use something else when', 'Arrangement', 'Actions', 'States', 'Small screens', 'Mistakes'],
  rule: ['The rule', 'How to decide', 'Examples', 'Check'],
}

const guide = ({ sections, ...fields }) => {
  const all = { title: 'A title', kind: 'layout', summary: 'What it is.', synonyms: '[other]', components: '[button]', related: '[]', ...fields }
  const front = Object.entries(all).filter(([, value]) => value !== undefined).map(([name, value]) => `${name}: ${value}`)
  const text = (sections ?? headings[all.kind] ?? []).map((heading) => `## ${heading}\n\nText.\n`)
  return `---\n${front.join('\n')}\n---\n\n${text.join('\n')}`
}

const screen = `export default function Screen({ state = 'ready' }: { state?: 'ready' | 'empty' }) { return null }\n`

let root
let from

const write = (file, text) => {
  mkdirSync(path.dirname(path.join(root, file)), { recursive: true })
  writeFileSync(path.join(root, file), text)
}

const order = (layouts, rules) =>
  write('layouts/families.json', JSON.stringify({ families: [{ id: 'one', layouts: layouts.map((id) => ({ id })) }], rules }))

beforeEach(() => {
  root = mkdtempSync(path.join(tmpdir(), 'guide-map-'))
  from = Object.fromEntries(['guides', 'packages', 'layouts', 'flutter'].map((name) => [name, path.join(root, name)]))
  mkdirSync(path.join(root, 'packages/react-button'), { recursive: true })
  write('guides/data-list/guide.md', guide({ id: 'data-list', related: '[words]' }))
  write('guides/words/guide.md', guide({ id: 'words', kind: 'rule' }))
  write('layouts/data-list/screen.tsx', screen)
  write('flutter/data_list.dart', 'class DataListLayout {}\n')
  order(['data-list'], ['words'])
})

afterEach(() => rmSync(root, { recursive: true, force: true }))

describe('readGuides', () => {
  it('reads each guide and the states of its screen', () => {
    expect(readGuides(from)).toEqual([
      {
        id: 'data-list',
        title: 'A title',
        kind: 'layout',
        summary: 'What it is.',
        synonyms: ['other'],
        components: ['button'],
        related: ['words'],
        states: ['ready', 'empty'],
      },
      { id: 'words', title: 'A title', kind: 'rule', summary: 'What it is.', synonyms: ['other'], components: ['button'], related: [] },
    ])
  })

  it.each([
    ['a guide without its file', () => mkdirSync(path.join(root, 'guides/board')), 'board has no guide.md'],
    ['a guide without fields', () => write('guides/words/guide.md', '## The rule\n'), 'words does not start with its fields'],
    ['a field that is not there', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule', summary: undefined })), 'words has no summary'],
    ['a field that is no list', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule', synonyms: 'text' })), 'words needs a list of synonyms'],
    ['a kind nobody knows', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'tip' })), 'words has the kind tip'],
    ['an id that is not the folder', () => write('guides/words/guide.md', guide({ id: 'word', kind: 'rule' })), 'words has the id word'],
    ['a relation to nothing', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule', related: '[board]' })), 'words is related to board'],
    ['a component that is none', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule', components: '[butter]' })), 'words names butter'],
    ['headings in another order', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule', sections: ['Check', 'The rule'] })), 'words has the headings Check, The rule'],
    ['a heading with nothing under it', () => write('guides/words/guide.md', guide({ id: 'words', kind: 'rule' }).replace(/Text\.\n$/, '')), 'words has nothing under Check'],
    ['a layout without a screen', () => rmSync(path.join(root, 'layouts/data-list'), { recursive: true }), 'data-list has no screen: '],
    ['a layout without a screen for Flutter', () => rmSync(path.join(root, 'flutter/data_list.dart')), 'data-list has no screen for Flutter: data_list.dart'],
    ['a screen that exports nothing', () => write('layouts/data-list/screen.tsx', 'const a = 1\n'), 'data-list has a screen.tsx without a default export'],
    ['a screen without a guide', () => write('layouts/board/screen.tsx', screen), 'board has a screen and no guide'],
    ['a guide that has no place', () => order(['data-list'], []), 'words has a guide and is not in families.json'],
    ['a place without a guide', () => order(['data-list', 'board'], ['words']), 'board is in families.json and has no guide'],
    ['a rule in the place of a layout', () => order(['data-list', 'words'], []), 'words is in families.json as a layout'],
    ['two places for one guide', () => order(['data-list'], ['words', 'words']), 'words is in families.json twice'],
  ])('stops at %s', (_what, change, problem) => {
    change()
    expect(() => readGuides(from)).toThrow(problem)
  })

  it('tells every problem at once', () => {
    write('guides/words/guide.md', guide({ id: 'word', kind: 'rule', title: undefined }))
    expect(() => readGuides(from)).toThrow(/words has no title[\s\S]*words has the id word/)
  })

  it('does not take a comment in code for a heading', () => {
    const text = guide({ id: 'words', kind: 'rule' }).replace('Text.', '```sh\n## not a heading\n```')
    write('guides/words/guide.md', text)
    expect(readGuides(from)).toHaveLength(2)
  })

  it('finds every guide of the library complete', () => {
    expect(() => readGuides(places)).not.toThrow()
  })
})

describe('writeGuideMap', () => {
  it('writes the guides and the screens, and leaves a file that is right alone', () => {
    writeGuideMap(from)
    const file = path.join(root, 'layouts/screens.generated.ts')
    expect(readFileSync(file, 'utf8')).toContain(`'data-list': () => import('./data-list/screen'),`)
    expect(readFileSync(path.join(root, 'layouts/guides.generated.ts'), 'utf8')).toContain('"id": "words"')

    const { mtimeNs } = statSync(file, { bigint: true })
    writeGuideMap(from)
    expect(statSync(file, { bigint: true }).mtimeNs).toBe(mtimeNs)
  })

  it('writes nothing when a guide is wrong', () => {
    cpSync(path.join(root, 'guides/words'), path.join(root, 'guides/more'), { recursive: true })
    expect(() => writeGuideMap(from)).toThrow('The layouts are not complete')
    expect(() => readFileSync(path.join(root, 'layouts/guides.generated.ts'))).toThrow()
  })
})

describe('statesOf', () => {
  it.each([
    ['the type of the prop', `({ state = 'ready' }: { state?: 'ready' | 'error' | 'loading' })`, ['ready', 'loading', 'error']],
    ['a named type', `export type State =\n  | 'ready'\n  | 'empty'\n\nexport default function A({ state }: { state?: State }) {}`, ['ready', 'empty']],
    ['no such prop', 'export default function A() {}', ['ready']],
    ['another state in the file', `interface Row { state?: 'open' | 'closed' }\nfunction A({ state }: { state?: 'ready' | 'read-only' }) {}`, ['ready', 'read-only']],
  ])('reads %s', (_what, source, states) => expect(statesOf(source)).toEqual(states))

  it('stops at a state the site has no name for', () => {
    expect(() => statesOf(`{ state?: 'ready' | 'broken' }`)).toThrow('has a state broken')
  })
})

it('splits a guide into its fields and its text', () => {
  expect(splitGuide('---\r\nid: words\r\n---\r\n\r\n## The rule\r\n')).toEqual({ fields: { id: 'words' }, text: '## The rule' })
})
