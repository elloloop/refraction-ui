export interface Box {
  x: number
  y: number
  width: number
  height: number
}

/** One thing on the page as assistive technology sees it. */
export interface LayoutNode {
  role: string
  name?: string
  value?: string
  /** Such as `disabled` or `expanded=false`. */
  states?: string[]
  box?: Box
  children?: LayoutNode[]
}

interface AXValue {
  value?: unknown
}

export interface AXNode {
  nodeId: string
  parentId?: string
  ignored: boolean
  role?: AXValue
  name?: AXValue
  value?: AXValue
  properties?: { name: string; value: AXValue }[]
  childIds?: string[]
  backendDOMNodeId?: number
}

export interface TreeOptions {
  /** Keep the containers that only hold other things. */
  full?: boolean
}

const INTERACTIVE = new Set(['button', 'checkbox', 'combobox', 'gridcell', 'link', 'listbox', 'menuitem', 'menuitemcheckbox', 'menuitemradio', 'option', 'radio', 'searchbox', 'slider', 'spinbutton', 'switch', 'tab', 'textbox', 'treeitem'])
/** Pieces of a line of text, which repeat the text itself. */
const FRAGMENTS = new Set(['InlineTextBox', 'LineBreak', 'ListMarker'])
const CONTAINERS = new Set(['generic', 'none', 'presentation', 'LayoutTable', 'LayoutTableRow', 'LayoutTableCell'])
const STATES = ['disabled', 'checked', 'pressed', 'expanded', 'selected', 'focused', 'invalid', 'required', 'readonly', 'modal', 'busy', 'level']
const TEXT = 'StaticText'

export function isInteractive({ role }: LayoutNode): boolean {
  return INTERACTIVE.has(role)
}

/** Turns the browser's accessibility nodes into a tree without the parts that say nothing. */
export function buildTree(nodes: AXNode[], boxes: Map<number, Box>, options: TreeOptions = {}): LayoutNode[] {
  const byId = new Map(nodes.map((node) => [node.nodeId, node]))
  const build = (node: AXNode): LayoutNode[] => {
    const role = String(node.role?.value ?? '')
    if (FRAGMENTS.has(role)) return []
    const children = (node.childIds ?? []).flatMap((id) => {
      const child = byId.get(id)
      return child ? build(child) : []
    })
    const name = String(node.name?.value ?? '').trim()
    if (node.ignored || (!options.full && CONTAINERS.has(role) && !name)) return children
    const box = node.backendDOMNodeId === undefined ? undefined : boxes.get(node.backendDOMNodeId)
    const value = node.value?.value
    const states = statesOf(node)
    // A button called "Save" holds the text "Save"; saying it once is enough.
    const kept = children.filter((child) => options.full || !(child.role === TEXT && name.includes(child.name ?? '')))
    return [{ role, ...(name ? { name } : {}), ...(value === undefined || value === '' ? {} : { value: String(value) }), ...(states.length ? { states } : {}), ...(box ? { box } : {}), ...(kept.length ? { children: kept } : {}) }]
  }
  return nodes.filter((node) => !node.parentId || !byId.has(node.parentId)).flatMap(build)
}

function statesOf(node: AXNode): string[] {
  return STATES.flatMap((state) => {
    const value = node.properties?.find((property) => property.name === state)?.value.value
    if (value === undefined || ((value === false || value === 'false') && state !== 'expanded' && state !== 'checked')) return []
    return [value === true || value === 'true' ? state : `${state}=${String(value)}`]
  })
}

export function flatten(nodes: LayoutNode[]): LayoutNode[] {
  return nodes.flatMap(({ children, ...node }) => [node, ...flatten(children ?? [])])
}

export function printTree(nodes: LayoutNode[], depth = 0): string {
  return nodes.map((node) => [`${'  '.repeat(depth)}${printNode(node)}`, ...(node.children ? [printTree(node.children, depth + 1)] : [])].join('\n')).join('\n')
}

export function printNode({ role, name, value, states, box }: LayoutNode): string {
  return [
    role === TEXT ? 'text' : role,
    name === undefined ? '' : JSON.stringify(name),
    value === undefined ? '' : `value=${JSON.stringify(value)}`,
    states ? `[${states.join(' ')}]` : '',
    box ? `@${box.x},${box.y} ${box.width}x${box.height}` : '',
  ]
    .filter(Boolean)
    .join(' ')
}

/** Finds what `name` means to a person: the exact name first, then part of one. */
export function findByName(nodes: LayoutNode[], name: string): LayoutNode | undefined {
  const targets = flatten(nodes).filter((node) => node.box && isInteractive(node))
  const wanted = name.toLowerCase()
  return targets.find((node) => node.name?.toLowerCase() === wanted) ?? targets.find((node) => node.name?.toLowerCase().includes(wanted))
}
