import { describe, it, expect, vi } from 'vitest'
import { fileTreeIndent, fileTreeItemVariants } from '../src/file-tree.styles.js'
import { createFileTree, type FileTreeNode } from '../src/index.js'

const NODES: FileTreeNode[] = [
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

const ids = (items: { node: FileTreeNode }[]) => items.map((i) => i.node.id)

describe('createFileTree (visibility)', () => {
  it('lists only roots when fully collapsed', () => {
    const api = createFileTree({ nodes: NODES })
    expect(ids(api.getVisibleItems())).toEqual(['src', 'package.json', 'README.md'])
  })

  it('expands/collapses parents, revealing children in DFS order', () => {
    const api = createFileTree({ nodes: NODES, defaultExpandedIds: ['src'] })
    expect(ids(api.getVisibleItems())).toEqual([
      'src',
      'src/index.ts',
      'src/components',
      'package.json',
      'README.md',
    ])

    api.expand('src/components')
    expect(ids(api.getVisibleItems())).toEqual([
      'src',
      'src/index.ts',
      'src/components',
      'src/components/button.tsx',
      'src/components/input.tsx',
      'package.json',
      'README.md',
    ])

    api.collapse('src')
    expect(ids(api.getVisibleItems())).toEqual(['src', 'package.json', 'README.md'])
  })

  it('tracks depth and parent ids', () => {
    const api = createFileTree({ nodes: NODES, defaultExpandedIds: ['src', 'src/components'] })
    const button = api.getVisibleItems().find((i) => i.node.id === 'src/components/button.tsx')!
    expect(button.depth).toBe(3)
    expect(button.parentId).toBe('src/components')
    expect(button.hasChildren).toBe(false)
  })

  it('toggle no-ops on leaves and unknown ids', () => {
    const onExpandedChange = vi.fn()
    const api = createFileTree({ nodes: NODES, onExpandedChange })
    api.toggle('package.json')
    api.toggle('nope')
    expect(api.getState().expandedIds).toEqual([])
    expect(onExpandedChange).not.toHaveBeenCalled()
  })

  it('reports expansion changes and supports a controlled expanded set', () => {
    const onExpandedChange = vi.fn()
    const api = createFileTree({ nodes: NODES, expandedIds: [], onExpandedChange })
    api.expand('src')
    // Controlled: state does not change until the consumer syncs it.
    expect(api.getState().expandedIds).toEqual([])
    expect(onExpandedChange).toHaveBeenCalledWith(['src'])
    api.setExpandedIds(['src'])
    expect(api.isExpanded('src')).toBe(true)
  })
})

describe('createFileTree (selection)', () => {
  it('selects and clears nodes', () => {
    const api = createFileTree({ nodes: NODES })
    api.select('package.json')
    expect(api.getState().selectedId).toBe('package.json')
    api.select(null)
    expect(api.getState().selectedId).toBeNull()
  })

  it('rejects unknown and disabled nodes', () => {
    const api = createFileTree({
      nodes: [{ id: 'locked', label: 'locked', disabled: true }],
    })
    api.select('locked')
    api.select('nope')
    expect(api.getState().selectedId).toBeNull()
  })

  it('supports controlled selection', () => {
    const onSelectionChange = vi.fn()
    const api = createFileTree({ nodes: NODES, selectedId: null, onSelectionChange })
    api.select('README.md')
    expect(api.getState().selectedId).toBeNull()
    expect(onSelectionChange).toHaveBeenCalledWith('README.md')
    api.setSelectedId('README.md')
    expect(api.getState().selectedId).toBe('README.md')
  })
})

describe('createFileTree (keyboard)', () => {
  it('moves focus with arrows and Home/End over visible rows', () => {
    const api = createFileTree({ nodes: NODES, defaultExpandedIds: ['src'] })
    api.handleKey('ArrowDown')
    expect(api.getState().focusedId).toBe('src')
    api.handleKey('ArrowDown')
    expect(api.getState().focusedId).toBe('src/index.ts')
    api.handleKey('ArrowUp')
    expect(api.getState().focusedId).toBe('src')
    api.handleKey('End')
    expect(api.getState().focusedId).toBe('README.md')
    api.handleKey('Home')
    expect(api.getState().focusedId).toBe('src')
  })

  it('ArrowRight expands a closed parent, then descends to the first child', () => {
    const api = createFileTree({ nodes: NODES })
    api.focus('src')
    api.handleKey('ArrowRight')
    expect(api.isExpanded('src')).toBe(true)
    expect(api.getState().focusedId).toBe('src')
    api.handleKey('ArrowRight')
    expect(api.getState().focusedId).toBe('src/index.ts')
    // Leaf: no-op.
    api.handleKey('ArrowRight')
    expect(api.getState().focusedId).toBe('src/index.ts')
  })

  it('ArrowLeft collapses an open parent, then ascends to the parent', () => {
    const api = createFileTree({ nodes: NODES, defaultExpandedIds: ['src'] })
    api.focus('src')
    api.handleKey('ArrowLeft')
    expect(api.isExpanded('src')).toBe(false)

    // On a closed (or leaf) child, ArrowLeft ascends to its parent.
    api.expand('src')
    api.focus('src/components')
    api.handleKey('ArrowLeft')
    expect(api.getState().focusedId).toBe('src')
  })

  it('Enter and Space select the focused node', () => {
    const api = createFileTree({ nodes: NODES })
    api.focus('package.json')
    api.handleKey('Enter')
    expect(api.getState().selectedId).toBe('package.json')
    api.focus('README.md')
    api.handleKey(' ')
    expect(api.getState().selectedId).toBe('README.md')
  })

  it('does with Enter and Space on a folder what a press does', () => {
    const api = createFileTree({ nodes: NODES })
    api.focus('src')
    api.handleKey('Enter')
    expect(api.getState()).toMatchObject({ selectedId: 'src', expandedIds: ['src'] })
    api.handleKey(' ')
    expect(api.getState()).toMatchObject({ selectedId: 'src', expandedIds: [] })
  })

  it('opens with the left arrow key and closes with the right one from right to left', () => {
    const api = createFileTree({ nodes: NODES })
    api.focus('src')
    api.handleKey('ArrowLeft', { rtl: true })
    expect(api.isExpanded('src')).toBe(true)
    api.handleKey('ArrowLeft', { rtl: true })
    expect(api.getState().focusedId).toBe('src/index.ts')
    api.handleKey('ArrowRight', { rtl: true })
    expect(api.getState().focusedId).toBe('src')
    api.handleKey('ArrowRight', { rtl: true })
    expect(api.isExpanded('src')).toBe(false)
    api.handleKey('ArrowDown', { rtl: true })
    expect(api.getState().focusedId).toBe('package.json')
  })

  it('leaves a disabled folder as it is', () => {
    const api = createFileTree({
      nodes: [{ id: 'gen', label: 'generated', disabled: true, children: [{ id: 'a', label: 'a.ts' }] }],
      defaultExpandedIds: ['gen'],
    })
    api.focus('gen')
    for (const key of ['ArrowLeft', 'Enter', ' ']) api.handleKey(key)
    expect(api.getState()).toMatchObject({ selectedId: null, expandedIds: ['gen'] })
  })

  it('Tab stops at the row left last, else at the selected one, else at the first', () => {
    const api = createFileTree({ nodes: NODES })
    expect(createFileTree().getTabStopId()).toBeUndefined()
    expect(api.getTabStopId()).toBe('src')
    api.select('README.md')
    expect(api.getTabStopId()).toBe('README.md')
    api.focus('package.json')
    expect(api.getTabStopId()).toBe('package.json')
    api.setNodes([NODES[0]!])
    expect(api.getTabStopId()).toBe('src')
  })

  it('ignores unhandled keys', () => {
    const api = createFileTree({ nodes: NODES })
    api.focus('src')
    api.handleKey('Tab')
    expect(api.getState().focusedId).toBe('src')
  })
})

describe('createFileTree (an empty folder)', () => {
  it('opens and closes, so that its content can be fetched, and has no child to go to', () => {
    const onExpandedChange = vi.fn()
    const api = createFileTree({
      nodes: [{ id: 'empty', label: 'empty', children: [] }, { id: 'next', label: 'next.ts' }],
      onExpandedChange,
    })
    expect(api.getItemAria(api.getVisibleItems()[0]!)['aria-expanded']).toBe(false)
    api.focus('empty')
    api.handleKey('ArrowRight')
    expect(onExpandedChange).toHaveBeenLastCalledWith(['empty'])
    api.handleKey('ArrowRight')
    expect(api.getState().focusedId).toBe('empty')
    api.handleKey('ArrowLeft')
    expect(onExpandedChange).toHaveBeenLastCalledWith([])
  })
})

describe('createFileTree (aria)', () => {
  it('exposes tree/treeitem ARIA', () => {
    const api = createFileTree({ nodes: NODES, defaultExpandedIds: ['src'] })
    expect(api.getTreeAria().role).toBe('tree')
    expect(api.getTreeAria()['aria-label']).toBe('File tree')

    const [root, child] = api.getVisibleItems()
    expect(api.getItemAria(root!)).toMatchObject({
      role: 'treeitem',
      'aria-level': 1,
      'aria-expanded': true,
      'aria-selected': false,
    })
    // Leaves carry no aria-expanded.
    expect(api.getItemAria(child!)['aria-expanded']).toBeUndefined()
    expect(api.getItemAria(child!)['aria-level']).toBe(2)
  })

  it('marks disabled nodes with aria-disabled', () => {
    const api = createFileTree({ nodes: [{ id: 'a', label: 'a', disabled: true }] })
    const [item] = api.getVisibleItems()
    expect(api.getItemAria(item!)['aria-disabled']).toBe(true)
  })
})

describe('createFileTree (subscription)', () => {
  it('notifies on changes and stops after unsubscribe', () => {
    const listener = vi.fn()
    const api = createFileTree({ nodes: NODES })
    const unsubscribe = api.subscribe(listener)
    api.expand('src')
    expect(listener).toHaveBeenCalledTimes(1)
    unsubscribe()
    api.collapse('src')
    expect(listener).toHaveBeenCalledTimes(1)
  })

  it('setNodes replaces the model and reindexes', () => {
    const api = createFileTree({ nodes: [] })
    expect(api.getVisibleItems()).toEqual([])
    api.setNodes(NODES)
    expect(ids(api.getVisibleItems())).toEqual(['src', 'package.json', 'README.md'])
    api.select('README.md')
    expect(api.getState().selectedId).toBe('README.md')
  })
})

describe('styles', () => {
  it('indents a row by the padding and one step for each level above it', () => {
    expect(fileTreeIndent(1)).toBe('calc(var(--rfr-file-tree-padding-x, 0.5rem) + 0 * var(--rfr-file-tree-indent, 1rem))')
    expect(fileTreeIndent(3)).toContain('2 * var(--rfr-file-tree-indent, 1rem)')
  })

  it('makes a row large enough for a finger', () => {
    expect(fileTreeItemVariants()).toContain(
      '[@media(pointer:coarse)]:min-h-[max(2.75rem,var(--rfr-file-tree-height,1.75rem))]',
    )
  })

  it('gives the selected row its own colours and no hover fill', () => {
    const selected = fileTreeItemVariants({ selected: 'true' })
    expect(selected).toContain('--rfr-file-tree-bg-selected')
    expect(selected).not.toContain('hover:')
    expect(fileTreeItemVariants()).toContain('hover:bg-[var(--rfr-file-tree-bg-hover,hsl(var(--muted)))]')
  })
})
