import * as React from 'react'
import { cn, directionOf } from '@refraction-ui/shared'
import {
  createFileTree,
  fileTreeVariants,
  fileTreeListClass,
  fileTreeItemVariants,
  fileTreeGlyphClass,
  fileTreeOwnGlyphClass,
  fileTreeChevronVariants,
  fileTreeChevronSpaceClass,
  fileTreeLabelClass,
  fileTreeIndent,
  fileTreeIconPaths,
  type FileTreeAPI,
  type FileTreeNode as FileTreeCoreNode,
  type FileTreeState,
  type VisibleTreeItem,
} from '@refraction-ui/file-tree'

/** A file or a folder of the tree. */
export interface FileTreeNode extends Omit<FileTreeCoreNode, 'children'> {
  /** What is in it. A node with a list is a folder, also when the list is empty; a file has none. */
  children?: FileTreeNode[]
  /** An icon in place of the drawn folder or file. It is as large as those, and has their colour. */
  icon?: React.ReactNode
}

const NO_NODES: FileTreeNode[] = []

export interface FileTreeProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect'> {
  /** Root-level nodes of the tree. */
  nodes?: FileTreeNode[]
  /** Controlled expanded node ids. Pair with `onExpandedChange`. */
  expandedIds?: string[]
  /** Uncontrolled initial expanded node ids. */
  defaultExpandedIds?: string[]
  /** Controlled selected node id (`null` = none). Pair with `onSelectionChange`. */
  selectedId?: string | null
  /** Uncontrolled initial selected node id. */
  defaultSelectedId?: string | null
  /** Called whenever the expanded set changes. */
  onExpandedChange?: (ids: string[]) => void
  /** Called whenever the selection changes. */
  onSelectionChange?: (id: string | null) => void
}

/** Keys the tree handles itself (WAI-ARIA treeview pattern). */
const HANDLED_KEYS = new Set([
  'ArrowDown',
  'ArrowUp',
  'ArrowLeft',
  'ArrowRight',
  'Home',
  'End',
  'Enter',
  ' ',
])

function Icon({ name, className }: { name: keyof typeof fileTreeIconPaths; className: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.75}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      {fileTreeIconPaths[name].map((d) => (
        <path key={d} d={d} />
      ))}
    </svg>
  )
}

interface TreeItemsProps {
  nodes: FileTreeNode[]
  depth: number
  api: FileTreeAPI
  state: FileTreeState
  /** The one row Tab stops at. */
  tabStopId: string | undefined
}

function TreeItems({ nodes, depth, api, state, tabStopId }: TreeItemsProps) {
  return (
    <>
      {nodes.map((node) => {
        const hasChildren = node.children !== undefined
        const isExpanded = hasChildren && state.expandedIds.includes(node.id)
        const isSelected = state.selectedId === node.id
        const item: VisibleTreeItem = {
          node,
          parentId: null, // unused by getItemAria; the core tracks real parents
          depth,
          hasChildren,
          isExpanded,
          isSelected,
          isFocused: state.focusedId === node.id,
        }

        return (
          <li key={node.id} role="none" className="list-none">
            <div
              {...api.getItemAria(item)}
              tabIndex={node.id === tabStopId ? 0 : -1}
              data-disabled={node.disabled ? 'true' : undefined}
              style={{ paddingInlineStart: fileTreeIndent(depth) }}
              className={fileTreeItemVariants({ selected: isSelected ? 'true' : 'false' })}
              onClick={() => {
                api.focus(node.id)
                api.select(node.id)
                if (hasChildren) api.toggle(node.id)
              }}
              onFocus={() => api.focus(node.id)}
            >
              {hasChildren ? (
                <Icon name="chevron" className={fileTreeChevronVariants({ expanded: isExpanded ? 'true' : 'false' })} />
              ) : (
                <span aria-hidden="true" className={fileTreeChevronSpaceClass} />
              )}
              {node.icon != null ? (
                <span aria-hidden="true" className={fileTreeOwnGlyphClass}>
                  {node.icon}
                </span>
              ) : (
                <Icon name={hasChildren ? (isExpanded ? 'folderOpen' : 'folder') : 'file'} className={fileTreeGlyphClass} />
              )}
              <span className={fileTreeLabelClass}>
                {/* Keeps the dot of `.env` in front in a page that reads right to left. */}
                <bdi>{node.label}</bdi>
              </span>
            </div>
            {isExpanded && node.children!.length > 0 && (
              <ul role="group" className={fileTreeListClass}>
                <TreeItems
                  nodes={node.children!}
                  depth={depth + 1}
                  api={api}
                  state={state}
                  tabStopId={tabStopId}
                />
              </ul>
            )}
          </li>
        )
      })}
    </>
  )
}

/**
 * FileTree — a hierarchical file/folder tree view.
 *
 * Renders `role="tree"` with nested `role="group"`/`role="treeitem"` rows,
 * expand/collapse, single selection, roving tabindex, and WAI-ARIA treeview
 * keyboard navigation. All behavior comes from the headless
 * `@refraction-ui/file-tree` core; supports controlled (`expandedIds` /
 * `selectedId`) and uncontrolled usage.
 */
export const FileTree = React.forwardRef<HTMLDivElement, FileTreeProps>(
  function FileTree(
    {
      className,
      nodes = NO_NODES,
      expandedIds: controlledExpandedIds,
      defaultExpandedIds,
      selectedId: controlledSelectedId,
      defaultSelectedId,
      onExpandedChange,
      onSelectionChange,
      'aria-label': ariaLabel,
      ...props
    },
    ref,
  ) {
    // The headless core owns expansion/selection/focus; it is created once and
    // props are synced into it below.
    const apiRef = React.useRef<FileTreeAPI | null>(null)
    if (apiRef.current === null) {
      apiRef.current = createFileTree({
        nodes,
        expandedIds: controlledExpandedIds,
        defaultExpandedIds,
        selectedId: controlledSelectedId,
        defaultSelectedId,
        onExpandedChange,
        onSelectionChange,
        'aria-label': ariaLabel,
      })
    }
    const api = apiRef.current

    const state = React.useSyncExternalStore(api.subscribe, api.getState, api.getState)

    React.useEffect(() => {
      api.setOptions({ onExpandedChange, onSelectionChange, 'aria-label': ariaLabel })
    })
    React.useEffect(() => {
      api.setNodes(nodes)
    }, [api, nodes])
    React.useEffect(() => {
      if (controlledExpandedIds !== undefined) api.setExpandedIds(controlledExpandedIds)
    }, [api, controlledExpandedIds])
    React.useEffect(() => {
      if (controlledSelectedId !== undefined) api.setSelectedId(controlledSelectedId)
    }, [api, controlledSelectedId])

    return (
      <div ref={ref} className={cn(fileTreeVariants(), className)} {...props}>
        <ul
          {...api.getTreeAria()}
          className={fileTreeListClass}
          onKeyDown={(event) => {
            if (!HANDLED_KEYS.has(event.key) || event.metaKey || event.ctrlKey || event.altKey) return
            event.preventDefault()
            const before = api.getState().focusedId
            api.handleKey(event.key, { rtl: directionOf(event.currentTarget) === 'rtl' })
            const { focusedId } = api.getState()
            if (focusedId === before) return
            // A key that moves the focus opens and closes nothing, so the rows
            // on the page are still in the core's order.
            const index = api.getVisibleItems().findIndex((item) => item.node.id === focusedId)
            event.currentTarget.querySelectorAll<HTMLElement>('[role="treeitem"]')[index]?.focus()
          }}
        >
          <TreeItems
            nodes={state.nodes}
            depth={1}
            api={api}
            state={state}
            tabStopId={api.getTabStopId()}
          />
        </ul>
      </div>
    )
  },
)
