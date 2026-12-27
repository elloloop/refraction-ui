'use client'

import * as React from 'react'
import {
  AvatarGroup,
  Badge,
  Button,
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  DialogTrigger,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
  EmptyState,
  Field,
  IconButton,
  InfiniteCanvas,
  Input,
  ListItem,
  ListItemGroup,
  LiveCursors,
  NativeSelect,
  PaneHeader,
  ResizableDivider,
  ResizableLayout,
  ResizablePane,
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
  ShortcutsDialog,
  Skeleton,
  Snackbar,
  Switch,
  Textarea,
  cn,
  flowNodeVariants,
  isShortcutsDialogTypingTarget,
  type CanvasTransform,
} from '@refraction-ui/react'

/* ---------------------------------------------------------------- data --- */

type Kind = 'start' | 'step' | 'decision' | 'end'
interface Step { id: string; x: number; y: number; kind: Kind; name: string; by: string; takes: string; notes: string }
interface Line { id: string; from: string; to: string; label?: string }
interface Diagram { name: string; about: string; steps: Step[]; lines: Line[] }
interface Remark { id: string; step: string; who: string; when: string; text: string }

const KINDS: Record<Kind, string> = { start: 'Start', step: 'Step', decision: 'Decision', end: 'End' }
const TEAMS = ['Customer', 'Support', 'Warehouse', 'Payments']
const STEP_WIDTH = 232
/** Room for a name of two lines and the line under it. */
const STEP_HEIGHT = 76

const step = (id: string, x: number, y: number, kind: Kind, name: string, by: string, takes: string, notes = ''): Step =>
  ({ id, x, y, kind, name, by, takes, notes })
const line = (from: string, to: string, label?: string): Line => ({ id: `${from}-${to}`, from, to, label })

const RETURNS: Diagram = {
  name: 'Returns process',
  about: 'What happens from the moment a customer sends something back until they have their money.',
  steps: [
    step('ask', 128, 0, 'start', 'Customer asks for a return', 'Customer', '5 minutes'),
    step('window', 128, 112, 'decision', 'Bought within 30 days?', 'Support', '10 minutes', 'Count from the day the parcel arrived, not from the day of the order.'),
    step('label', 0, 240, 'step', 'Send a prepaid label', 'Support', '1 day'),
    step('credit', 256, 240, 'step', 'Offer store credit', 'Support', '1 day', 'Up to 90 days after the purchase. After that, say no and explain why.'),
    step('check', 0, 352, 'step', 'Unpack and check the item', 'Warehouse', '2 days'),
    step('credited', 256, 352, 'end', 'Store credit added', 'Payments', 'Same day'),
    step('match', 0, 464, 'decision', 'Item as described?', 'Warehouse', '10 minutes'),
    step('refund', -112, 592, 'end', 'Refund to the card', 'Payments', '3 days'),
    step('write', 144, 592, 'step', 'Write to the customer', 'Support', '1 day', 'Attach the photo from the warehouse.'),
  ],
  lines: [
    line('ask', 'window'), line('window', 'label', 'Yes'), line('window', 'credit', 'No'), line('label', 'check'),
    line('credit', 'credited'), line('check', 'match'), line('match', 'refund', 'Yes'), line('match', 'write', 'No'),
  ],
}
const NEW_DIAGRAM: Diagram = { name: 'Untitled diagram', about: '', steps: [], lines: [] }

const without = (diagram: Diagram, ids: string[]): Diagram => ({
  ...diagram,
  steps: diagram.steps.filter((item) => !ids.includes(item.id)),
  lines: diagram.lines.filter((item) => !ids.includes(item.from) && !ids.includes(item.to)),
})
const VERSIONS = [
  { id: 'v2', when: 'Today, 09:12', who: 'Bea Lindqvist', what: 'Added the store credit path', diagram: RETURNS },
  { id: 'v1', when: 'Monday, 15:40', who: 'Tomas Adeyemi', what: 'Added the check in the warehouse', diagram: without(RETURNS, ['credit', 'credited']) },
]
const REMARKS: Remark[] = [
  { id: 'c1', step: 'match', who: 'Bea Lindqvist', when: 'Today, 09:40', text: 'Can we ask for a photo each time the answer is no?' },
  { id: 'c2', step: 'label', who: 'Tomas Adeyemi', when: 'Yesterday', text: 'The label now goes out by email and text message.' },
]
const HERE = [{ id: 'bea', name: 'Bea Lindqvist' }, { id: 'tomas', name: 'Tomas Adeyemi' }]
/** Where the others point, in the diagram's own coordinates. */
const POINTERS = [{ id: 'bea', name: 'Bea', x: 236, y: 512 }, { id: 'tomas', name: 'Tomas', x: 488, y: 296 }]

const SHORTCUTS = [
  { keys: ['V'], description: 'Select and move', group: 'Tools' },
  { keys: ['S'], description: 'Add a step', group: 'Tools' },
  { keys: ['C'], description: 'Connect two steps', group: 'Tools' },
  { keys: ['Mod', 'Z'], description: 'Undo', group: 'Edit' },
  { keys: ['Mod', 'Shift', 'Z'], description: 'Redo', group: 'Edit' },
  { keys: ['Delete'], description: 'Delete the selected step', group: 'Edit' },
  { keys: ['Escape'], description: 'Put the tool down, then clear the selection', group: 'Edit' },
  { keys: ['+'], description: 'Zoom in', group: 'View' },
  { keys: ['-'], description: 'Zoom out', group: 'View' },
  { keys: ['0'], description: 'Zoom to 100%', group: 'View' },
  { keys: ['1'], description: 'Fit the whole diagram', group: 'View' },
  { keys: ['Mod', '\\'], description: 'Show or hide both panels', group: 'View' },
]

/* --------------------------------------------------------------- icons --- */

const ICONS = {
  back: 'M15 5l-7 7 7 7',
  left: 'M4 5h16v14H4zM9.5 5v14',
  right: 'M4 5h16v14H4zM14.5 5v14',
  history: 'M4.5 12a7.5 7.5 0 1 0 2.4-5.5L4.5 8.8M4.5 4.5v4.3h4.3M12 8v4.3l2.8 1.7',
  more: 'M5 12h.01M12 12h.01M19 12h.01',
  select: 'M6 4l5.5 15 2.2-6.3L20 10.500z',
  add: 'M3.5 6.500h10v8h-10zM17.5 13v7M14 16.500h7',
  connect: 'M8.5 6a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0zM20.5 18a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0zM8 7.800l8 8.4',
  undo: 'M8.5 14L4 9.5 8.5 5M4 9.500h10a5.5 5.5 0 0 1 0 11h-3',
  redo: 'M15.5 14L20 9.5 15.5 5M20 9.500H10a5.5 5.5 0 0 0 0 11h3',
  minus: 'M5.5 12h13',
  plus: 'M12 5.500v13M5.5 12h13',
  fit: 'M4 9V5.500A1.5 1.5 0 0 1 5.5 4H9M15 4h3.500A1.5 1.5 0 0 1 20 5.500V9M20 15v3.500a1.5 1.5 0 0 1-1.5 1.500H15M9 20H5.500A1.5 1.5 0 0 1 4 18.500V15',
  close: 'M6 6l12 12M18 6L6 18',
  comment: 'M4.5 5h15v11H11l-4.5 3.500V16h-2z',
  alert: 'M12 8v5M12 16.500h.01M12 3.500l9 16H3z',
  start: 'M8 5.500l10 6.5-10 6.500z',
  step: 'M4.5 7h15v10h-15z',
  decision: 'M12 3.500l8.5 8.5-8.5 8.500L3.5 12z',
  end: 'M6 20.500V4.500h12l-2.5 4 2.5 4H6',
}

function Icon({ name, className = 'h-full w-full' }: { name: keyof typeof ICONS; className?: string }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={1.75} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className={className}>
      <path d={ICONS[name]} />
    </svg>
  )
}

/* --------------------------------------------------------------- hooks --- */

/** One media query. The server draws the wide screen. */
function useMedia(query: string, onServer: boolean): boolean {
  const subscribe = React.useCallback(
    (notify: () => void) => {
      const media = window.matchMedia?.(query)
      media?.addEventListener('change', notify)
      return () => media?.removeEventListener('change', notify)
    },
    [query],
  )
  return React.useSyncExternalStore(subscribe, () => window.matchMedia?.(query).matches ?? onServer, () => onServer)
}

/** Every version since the screen opened. Changes with the same `gesture` (one drag, one visit to a field) undo together. */
function useUndo<T>(start: T) {
  const [{ past, now, next }, set] = React.useState({ past: [] as T[], now: start, next: [] as T[] })
  const running = React.useRef('')
  return {
    now,
    canUndo: past.length > 0,
    canRedo: next.length > 0,
    change(edit: (value: T) => T, gesture = '') {
      const joins = gesture !== '' && gesture === running.current
      running.current = gesture
      set((all) => ({ past: joins ? all.past : [...all.past, all.now], now: edit(all.now), next: [] }))
    },
    settle() {
      running.current = ''
    },
    undo() {
      running.current = ''
      set((all) => (all.past.length ? { past: all.past.slice(0, -1), now: all.past[all.past.length - 1], next: [all.now, ...all.next] } : all))
    },
    redo() {
      running.current = ''
      set((all) => (all.next.length ? { past: [...all.past, all.now], now: all.next[0], next: all.next.slice(1) } : all))
    },
  }
}

/* ------------------------------------------------------------ geometry --- */

const MIN_ZOOM = 0.25
const MAX_ZOOM = 3
/** Below this the text of a step cannot be read, so a diagram never opens smaller. */
const OPENING_ZOOM = 0.75
const clamp = (value: number, min: number, max: number) => Math.min(max, Math.max(min, value))

interface Point { x: number; y: number }

function zoomAround(view: CanvasTransform, wanted: number, at: Point): CanvasTransform {
  const zoom = clamp(wanted, MIN_ZOOM, MAX_ZOOM)
  return { zoom, x: at.x - ((at.x - view.x) * zoom) / view.zoom, y: at.y - ((at.y - view.y) * zoom) / view.zoom }
}

/** The view that shows every step, clear of the tools at the bottom. */
function fitView(steps: Step[], width: number, height: number, smallest = MIN_ZOOM): CanvasTransform {
  if (!steps.length || !width || !height) return { zoom: 1, x: width / 2, y: height / 2 }
  const left = Math.min(...steps.map((item) => item.x))
  const top = Math.min(...steps.map((item) => item.y))
  const across = Math.max(...steps.map((item) => item.x)) + STEP_WIDTH - left
  const down = Math.max(...steps.map((item) => item.y)) + STEP_HEIGHT - top
  const zoom = clamp(Math.min((width - 32) / across, (height - 112) / down), smallest, 1)
  return { zoom, x: (width - across * zoom) / 2 - left * zoom, y: Math.max(32, (height - 64 - down * zoom) / 2) - top * zoom }
}

/** From the foot of one step to the head of the next, with an arrow at the end. */
function linePath(from: Step, to: Step): string {
  const [x1, y1, x2, y2] = [from.x + STEP_WIDTH / 2, from.y + STEP_HEIGHT, to.x + STEP_WIDTH / 2, to.y - 2]
  const bend = Math.max(Math.abs(y2 - y1) / 2, 28)
  return `M${x1} ${y1}C${x1} ${y1 + bend} ${x2} ${y2 - bend} ${x2} ${y2}M${x2 - 4} ${y2 - 6}L${x2} ${y2}L${x2 + 4} ${y2 - 6}`
}

/* -------------------------------------------------------------- pieces --- */

const SCREEN = 'flex h-dvh min-h-0 w-full flex-col overflow-hidden bg-background text-foreground'
const BAR = 'flex h-14 shrink-0 items-center gap-1 border-b border-border bg-background px-1 md:h-12 md:px-2'

function BackLink() {
  return (
    <Button asChild variant="ghost" size="icon" touchTarget>
      <a href="#all-diagrams" aria-label="All diagrams"><Icon name="back" className="h-4 w-4" /></a>
    </Button>
  )
}

function Fact({ term, children }: { term: string; children: React.ReactNode }) {
  return (
    <div className="flex gap-3 text-sm">
      <dt className="w-20 shrink-0 text-muted-foreground">{term}</dt>
      <dd className="min-w-0 break-words">{children}</dd>
    </div>
  )
}

/** The name of the diagram: the screen's one h1, renamed where it stands. */
function DiagramName({ name, onRename }: { name: string; onRename?: (name: string) => void }) {
  const [draft, setDraft] = React.useState<string | null>(null)
  if (!onRename) return <h1 className="truncate px-2 text-sm font-semibold">{name}</h1>
  if (draft === null) {
    return (
      <h1 className="min-w-0 text-sm font-semibold">
        <Button variant="ghost" size="sm" className="max-w-full text-sm font-semibold" title="Rename" onClick={() => setDraft(name)}>
          <span className="truncate">{name}</span>
        </Button>
      </h1>
    )
  }
  const done = (keep: boolean) => {
    if (keep && draft.trim() && draft.trim() !== name) onRename(draft.trim())
    setDraft(null)
  }
  return (
    <>
      <h1 className="sr-only">{name}</h1>
      <Input
        size="sm"
        autoFocus
        aria-label="Name of the diagram"
        className="w-56"
        value={draft}
        onFocus={(event) => event.currentTarget.select()}
        onChange={(event) => setDraft(event.target.value)}
        onBlur={() => done(true)}
        onKeyDown={(event) => {
          if (event.key === 'Enter') done(true)
          if (event.key === 'Escape') done(false)
        }}
      />
    </>
  )
}

function ShareDialog({ name, open, onOpenChange }: { name: string; open: boolean; onOpenChange: (open: boolean) => void }) {
  const [people, setPeople] = React.useState([
    { who: 'You', access: 'Owner' },
    { who: 'Bea Lindqvist', access: 'Can edit' },
    { who: 'Tomas Adeyemi', access: 'Can edit' },
  ])
  const [email, setEmail] = React.useState('')
  const [access, setAccess] = React.useState('Can view')
  const [problem, setProblem] = React.useState('')
  const [copied, setCopied] = React.useState('Copy link')

  const invite = (event: React.FormEvent) => {
    event.preventDefault()
    if (!/^\S+@\S+\.\S+$/.test(email)) return setProblem('Write a full email address, like sam@example.com.')
    setPeople((all) => [...all, { who: email, access }])
    setEmail('')
    setProblem('')
  }
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(window.location.href)
      setCopied('Link copied')
    } catch {
      setCopied('Not copied. Try again')
    }
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button>Share</Button>
      </DialogTrigger>
      <DialogOverlay />
      <DialogContent className="flex flex-col gap-5">
        <DialogHeader>
          <DialogTitle>Share “{name}”</DialogTitle>
          <DialogDescription>People you invite get an email with a link.</DialogDescription>
        </DialogHeader>
        <form onSubmit={invite} noValidate className="flex flex-wrap items-start gap-2">
          <Field label="Email" hint={problem || undefined} className="min-w-48 flex-1">
            <Input type="email" autoComplete="email" validationState={problem ? 'invalid' : undefined} value={email} onChange={(event) => setEmail(event.target.value)} />
          </Field>
          <Field label="Access">
            <NativeSelect value={access} onChange={(event) => setAccess(event.target.value)}>
              <option>Can view</option>
              <option>Can comment</option>
              <option>Can edit</option>
            </NativeSelect>
          </Field>
          <Button type="submit" className="w-full">Invite</Button>
        </form>
        <ul aria-label="People with access" className="flex flex-col gap-2">
          {people.map((person) => (
            <li key={person.who} className="flex justify-between gap-3 text-sm">
              <span className="min-w-0 truncate">{person.who}</span>
              <span className="shrink-0 text-muted-foreground">{person.access}</span>
            </li>
          ))}
        </ul>
        <DialogFooter>
          <Button variant="outline" onClick={copy}><span role="status">{copied}</span></Button>
          <Button asChild variant="ghost"><DialogClose>Done</DialogClose></Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

function CommentBox({ onSend }: { onSend: (text: string) => void }) {
  const [text, setText] = React.useState('')
  const send = (event: React.FormEvent) => {
    event.preventDefault()
    if (!text.trim()) return
    onSend(text.trim())
    setText('')
  }
  return (
    <form onSubmit={send} className="flex gap-2">
      <Input aria-label="Add a comment" placeholder="Add a comment" value={text} onChange={(event) => setText(event.target.value)} />
      <Button type="submit" variant="outline">Send</Button>
    </form>
  )
}

/** A panel that has left the window: it slides in over the canvas with the same content. */
function PanelSheet({ side, title, description, floating = false, onClose, children }: {
  side: 'left' | 'right' | 'bottom'
  title: string
  description: string
  /** Without a scrim, so that the diagram beside it can still be used. */
  floating?: boolean
  onClose: () => void
  children: React.ReactNode
}) {
  return (
    <Sheet open onOpenChange={(open) => !open && onClose()} side={side} modal={!floating}>
      <SheetContent
        withOverlay={!floating}
        className={cn('flex h-auto flex-col gap-0 p-0', side === 'bottom' && 'max-h-[60dvh]', side === 'right' && floating && 'max-w-80')}
        style={side === 'right' && floating ? { top: 48 } : undefined}
      >
        <SheetHeader className="flex-row items-center justify-between gap-2 border-b border-border py-2 pe-2 ps-4 text-start">
          <div className="min-w-0">
            <SheetTitle className="truncate text-sm">{title}</SheetTitle>
            <SheetDescription className="truncate text-xs">{description}</SheetDescription>
          </div>
          <IconButton label="Close" icon={<Icon name="close" />} size="sm" onClick={onClose} />
        </SheetHeader>
        <div className="min-h-0 flex-1 overflow-y-auto">{children}</div>
      </SheetContent>
    </Sheet>
  )
}

/* -------------------------------------------------------------- editor --- */

type Tool = 'select' | 'step' | 'connect'

function Editor({ start, viewer }: { start: Diagram; viewer: boolean }) {
  const phone = useMedia('(max-width: 767px)', false)
  const wide = useMedia('(min-width: 1024px)', true)
  /** Somebody who may edit can look at it the way a viewer sees it. */
  const [previewing, setPreviewing] = React.useState(false)
  const readOnly = viewer || previewing
  const canEdit = !readOnly && !phone

  const history = useUndo(start)
  const diagram = history.now
  const [saved, setSaved] = React.useState(diagram)
  const [remarks, setRemarks] = React.useState(start.steps.length ? REMARKS : [])
  const [selectedId, setSelectedId] = React.useState<string | null>(null)
  const [chosenTool, setTool] = React.useState<Tool>('select')
  const [from, setFrom] = React.useState<string | null>(null)
  const [panels, setPanels] = React.useState({ steps: true, details: true })
  const [sheet, setSheet] = React.useState<'steps' | 'details' | 'history' | null>(null)
  const [sharing, setSharing] = React.useState(false)
  const [keysOpen, setKeysOpen] = React.useState(false)
  const [grid, setGrid] = React.useState(true)
  const [asked, setAsked] = React.useState(false)
  const [notice, setNotice] = React.useState('')
  const announce = React.useRef('')
  const [view, place] = React.useState<CanvasTransform>({ zoom: 1, x: 0, y: 0 })

  const canvas = React.useRef<HTMLDivElement>(null)
  const fingers = React.useRef(new Map<number, Point>())
  const panned = React.useRef(false)
  const drag = React.useRef<{ id: string; at: Point; from: Point; gesture: string; dragged: boolean } | null>(null)
  const added = React.useRef(0)
  const [fresh, setFresh] = React.useState('')

  const tool = canEdit ? chosenTool : 'select'
  const selected = diagram.steps.find((item) => item.id === selectedId)
  const find = (id: string) => diagram.steps.find((item) => item.id === id)

  React.useEffect(() => {
    if (saved === diagram) return
    const timer = setTimeout(() => setSaved(diagram), 900)
    return () => clearTimeout(timer)
  }, [saved, diagram])

  // "Undo" in the snackbar means the change it names, so any other change closes it.
  React.useEffect(() => {
    setNotice(announce.current)
    announce.current = ''
  }, [diagram])

  const box = () => ({ width: canvas.current?.clientWidth ?? 0, height: canvas.current?.clientHeight ?? 0 })
  const middle = (): Point => ({ x: box().width / 2, y: box().height / 2 })
  // The diagram stays fitted while the window or a panel changes size, until somebody moves the view.
  const moved = React.useRef(false)
  const setView = (next: React.SetStateAction<CanvasTransform>) => {
    moved.current = true
    place(next)
  }
  React.useLayoutEffect(() => {
    const open = () => moved.current || place(fitView(start.steps, box().width, box().height, OPENING_ZOOM))
    open()
    if (!canvas.current || typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(open)
    observer.observe(canvas.current)
    return () => observer.disconnect()
  }, [start])

  /* --- what can be done --- */

  const zoomBy = (factor: number) => setView((now) => zoomAround(now, now.zoom * factor, middle()))
  const zoomTo = (zoom: number) => setView((now) => zoomAround(now, zoom, middle()))
  const fit = () => setView(fitView(diagram.steps, box().width, box().height))
  const edit = (id: string, patch: Partial<Step>, gesture = '') =>
    history.change((all) => ({ ...all, steps: all.steps.map((item) => (item.id === id ? { ...item, ...patch } : item)) }), gesture)

  const pickTool = (next: Tool) => {
    setTool(next)
    setFrom(null)
  }
  const addStep = (at: Point) => {
    moved.current = true
    const id = `new-${(added.current += 1)}`
    const [x, y] = [(at.x - view.x) / view.zoom - STEP_WIDTH / 2, (at.y - view.y) / view.zoom - STEP_HEIGHT / 2]
    history.change((all) => ({ ...all, steps: [...all.steps, step(id, Math.round(x), Math.round(y), all.steps.length ? 'step' : 'start', '', 'Support', '')] }))
    pickTool('select')
    setSelectedId(id)
    setFresh(id)
    if (wide) setPanels((now) => ({ ...now, details: true }))
    else setSheet('details')
  }
  const connect = (source: string, target: string) => {
    pickTool('select')
    setSelectedId(source)
    if (diagram.lines.some((item) => item.from === source && item.to === target)) return
    const leaving = diagram.lines.filter((item) => item.from === source).length
    const label = find(source)?.kind === 'decision' ? ['Yes', 'No'][leaving] : undefined
    history.change((all) => ({ ...all, lines: [...all.lines, line(source, target, label)] }))
  }
  const press = (id: string) => {
    if (tool === 'connect') {
      if (!from) setFrom(id)
      else if (from !== id) connect(from, id)
      return
    }
    const item = find(id)
    if (phone && item) showStep(item)
    else setSelectedId(id)
    if (!wide) setSheet('details')
  }
  const closeSheet = () => {
    setSheet(null)
    canvas.current?.focus()
  }
  /** Selects a step and brings it into view: above the sheet on a phone. */
  const showStep = (item: Step) => {
    setSelectedId(item.id)
    setView((now) => ({
      ...now,
      x: box().width / 2 - (item.x + STEP_WIDTH / 2) * now.zoom,
      y: box().height * (phone ? 0.2 : 0.5) - (item.y + STEP_HEIGHT / 2) * now.zoom,
    }))
    if (!wide) setSheet('details')
  }
  const remove = (item: Step) => {
    announce.current = `“${item.name || 'Untitled step'}” deleted`
    history.change((all) => without(all, [item.id]))
    setSelectedId(null)
  }
  const duplicate = (item: Step) => {
    const id = `new-${(added.current += 1)}`
    history.change((all) => ({ ...all, steps: [...all.steps, { ...item, id, x: item.x + 24, y: item.y + 24 }] }))
    setSelectedId(id)
  }
  const toggle = (panel: 'steps' | 'details') => {
    if (wide) setPanels((now) => ({ ...now, [panel]: !now[panel] }))
    else setSheet((now) => (now === panel ? null : panel))
  }

  /* --- keys --- */

  const covered = sharing || keysOpen || sheet === 'history' || sheet === 'steps'
  const onKey = (event: KeyboardEvent) => {
    if (event.defaultPrevented || covered || event.altKey || isShortcutsDialogTypingTarget(event.target)) return
    const plain: Record<string, (() => void) | undefined> = {
      '+': () => zoomBy(1.25), '=': () => zoomBy(1.25), '-': () => zoomBy(0.8), '0': () => zoomTo(1), '1': fit,
      escape: tool === 'select' ? () => setSelectedId(null) : () => pickTool('select'),
    }
    const editing: typeof plain = {
      v: () => pickTool('select'), s: () => pickTool('step'), c: () => pickTool('connect'),
      delete: selected && (() => remove(selected)), backspace: selected && (() => remove(selected)),
    }
    const command: typeof plain = {
      z: canEdit ? (event.shiftKey ? history.redo : history.undo) : undefined,
      '\\': () => setPanels((now) => (now.steps || now.details ? { steps: false, details: false } : { steps: true, details: true })),
    }
    const run = (event.metaKey || event.ctrlKey ? command : canEdit ? { ...plain, ...editing } : plain)[event.key.toLowerCase()]
    if (!run) return
    event.preventDefault()
    run()
  }
  const latestKey = React.useRef(onKey)
  latestKey.current = onKey
  React.useEffect(() => {
    const listen = (event: KeyboardEvent) => latestKey.current(event)
    document.addEventListener('keydown', listen)
    return () => document.removeEventListener('keydown', listen)
  }, [])

  /* --- moving the canvas: one finger or the mouse drags it, two fingers also zoom --- */

  const canvasMove = (event: React.PointerEvent<HTMLDivElement>) => {
    const was = fingers.current.get(event.pointerId)
    if (!was) return
    const now = { x: event.clientX, y: event.clientY }
    if (!panned.current && Math.hypot(now.x - was.x, now.y - was.y) < 4) return
    panned.current = true
    event.currentTarget.setPointerCapture(event.pointerId)
    const other = [...fingers.current].find(([id]) => id !== event.pointerId)?.[1]
    fingers.current.set(event.pointerId, now)
    if (!other) return setView((all) => ({ ...all, x: all.x + now.x - was.x, y: all.y + now.y - was.y }))
    const edge = event.currentTarget.getBoundingClientRect()
    const between = (point: Point) => ({ x: (point.x + other.x) / 2 - edge.left, y: (point.y + other.y) / 2 - edge.top })
    const apart = (point: Point) => Math.max(1, Math.hypot(point.x - other.x, point.y - other.y))
    const [a, b] = [between(was), between(now)]
    setView((all) => {
      const next = zoomAround(all, (all.zoom * apart(now)) / apart(was), a)
      return { ...next, x: next.x + b.x - a.x, y: next.y + b.y - a.y }
    })
  }
  const canvasLift = (event: React.PointerEvent) => void fingers.current.delete(event.pointerId)

  const stepDown = (event: React.PointerEvent, item: Step) => {
    if (!canEdit || tool !== 'select' || event.button) return
    event.stopPropagation()
    drag.current = { id: item.id, at: { x: event.clientX, y: event.clientY }, from: item, gesture: `move ${event.timeStamp}`, dragged: false }
  }
  const stepMove = (event: React.PointerEvent<HTMLElement>) => {
    const now = drag.current
    if (!now || !event.buttons) return
    const [dx, dy] = [event.clientX - now.at.x, event.clientY - now.at.y]
    if (!now.dragged && Math.hypot(dx, dy) < 4) return
    now.dragged = true
    event.currentTarget.setPointerCapture(event.pointerId)
    const snap = (value: number) => Math.round(value / 8) * 8
    edit(now.id, { x: snap(now.from.x + dx / view.zoom), y: snap(now.from.y + dy / view.zoom) }, now.gesture)
  }
  const stepClick = (event: React.MouseEvent, item: Step) => {
    event.stopPropagation()
    const dragged = drag.current?.dragged
    drag.current = null
    if (dragged) setSelectedId(item.id)
    else press(item.id)
  }

  /* --- the two panels --- */

  const stepsPanel = diagram.steps.length ? (
    <section aria-label="Steps" className="p-2">
      <ListItemGroup context="navigation">
        {diagram.steps.map((item) => (
          <ListItem
            key={item.id}
            density="compact"
            // A step is found by its name, so it wraps and is not cut.
            title={<span className="line-clamp-2 whitespace-normal">{item.name || 'Untitled step'}</span>}
            leading={<Icon name={item.kind} className="h-4 w-4 text-muted-foreground" />}
            selected={item.id === selectedId}
            onTap={() => showStep(item)}
          />
        ))}
      </ListItemGroup>
    </section>
  ) : (
    <p className="p-4 text-sm text-muted-foreground">Steps you add are listed here, so that you can find them in a large diagram.</p>
  )

  const leaving = selected ? diagram.lines.filter((item) => item.from === selected.id) : []
  const said = selected ? remarks.filter((item) => item.step === selected.id) : []
  const text = (id: string, key: 'name' | 'takes' | 'notes') => ({
    value: selected?.[key] ?? '',
    onChange: (event: { target: { value: string } }) => edit(id, { [key]: event.target.value } as Partial<Step>, `${key} ${id}`),
    onBlur: history.settle,
  })

  const detailsTitle = selected ? KINDS[selected.kind] : 'Diagram'
  const detailsSubtitle = selected ? selected.name || 'Untitled step' : 'Nothing selected'
  const detailsPanel = selected ? (
    <div key={selected.id} className="flex flex-col gap-4 p-4">
      {canEdit ? (
        <>
          <Field label="Name"><Input autoFocus={fresh === selected.id} placeholder="Untitled step" {...text(selected.id, 'name')} /></Field>
          <Field label="Kind">
            <NativeSelect value={selected.kind} onChange={(event) => edit(selected.id, { kind: event.target.value as Kind })}>
              {Object.entries(KINDS).map(([value, label]) => <option key={value} value={value}>{label}</option>)}
            </NativeSelect>
          </Field>
          <Field label="Done by">
            <NativeSelect value={selected.by} onChange={(event) => edit(selected.id, { by: event.target.value })}>
              {TEAMS.map((team) => <option key={team}>{team}</option>)}
            </NativeSelect>
          </Field>
          <Field label="Takes"><Input placeholder="1 day" {...text(selected.id, 'takes')} /></Field>
          <Field label="Notes"><Textarea rows={3} maxRows={8} {...text(selected.id, 'notes')} /></Field>
        </>
      ) : (
        <dl className="flex flex-col gap-2">
          <Fact term="Done by">{selected.by}</Fact>
          <Fact term="Takes">{selected.takes || 'Not filled in'}</Fact>
          {selected.notes && <Fact term="Notes">{selected.notes}</Fact>}
        </dl>
      )}
      {leaving.length > 0 && (
        <section aria-label="Leads to" className="border-t border-border pt-4">
          <h3 className="text-sm font-medium">Leads to</h3>
          <ul className="mt-1 flex flex-col">
            {leaving.map((item) => {
              const target = find(item.to)?.name || 'Untitled step'
              return (
                <li key={item.id} className="flex min-h-9 items-center justify-between gap-2 text-sm">
                  <span className="min-w-0 truncate">{item.label && <span className="text-muted-foreground">{item.label}: </span>}{target}</span>
                  {canEdit && (
                    <IconButton label={`Remove the line to ${target}`} icon={<Icon name="close" />} size="xs" onClick={() => history.change((all) => ({ ...all, lines: all.lines.filter((other) => other.id !== item.id) }))} />
                  )}
                </li>
              )
            })}
          </ul>
        </section>
      )}
      <section aria-label="Comments" className="flex flex-col gap-3 border-t border-border pt-4">
        <h3 className="text-sm font-medium">Comments</h3>
        {said.map((item) => (
          <div key={item.id} className="text-sm">
            <p><span className="font-medium">{item.who}</span> <span className="text-xs text-muted-foreground">{item.when}</span></p>
            <p className="break-words">{item.text}</p>
          </div>
        ))}
        {!said.length && readOnly && <p className="text-sm text-muted-foreground">No comments on this step.</p>}
        {!readOnly && (
          <CommentBox onSend={(text) => setRemarks((all) => [...all, { id: `said-${all.length}`, step: selected.id, who: 'You', when: 'Just now', text }])} />
        )}
      </section>
      {canEdit && (
        <div className="flex gap-2 border-t border-border pt-4">
          <Button variant="outline" size="sm" onClick={() => duplicate(selected)}>Duplicate</Button>
          <Button variant="outline" size="sm" onClick={() => remove(selected)}>Delete</Button>
        </div>
      )}
      {phone && !readOnly && <p className="text-xs text-muted-foreground">To change this step, open the diagram in a wider window.</p>}
    </div>
  ) : (
    <div className="flex flex-col gap-4 p-4">
      {canEdit ? (
        <Field label="What it shows">
          <Textarea rows={3} maxRows={8} placeholder="Who is this for, and where does it start and end?" value={diagram.about} onChange={(event) => history.change((all) => ({ ...all, about: event.target.value }), 'about')} onBlur={history.settle} />
        </Field>
      ) : (
        <p className="text-sm">{diagram.about}</p>
      )}
      <dl className="flex flex-col gap-2">
        <Fact term="Steps">{diagram.steps.length}</Fact>
        <Fact term="Lines">{diagram.lines.length}</Fact>
        <Fact term="Owner">You</Fact>
      </dl>
      <Field layout="inline" label="Show the grid"><Switch checked={grid} onCheckedChange={setGrid} /></Field>
      <p className="text-xs text-muted-foreground">Select a step to see {canEdit ? 'and change ' : ''}its details here.</p>
    </div>
  )

  const hint =
    tool === 'step' ? 'Click where the step goes. Esc puts the tool down.'
    : tool === 'connect' ? (from ? 'Now click the step it leads to.' : 'Click the step the line starts from.')
    : ''
  const percent = `${Math.round(view.zoom * 100)}%`
  const count = `${diagram.steps.length} ${diagram.steps.length === 1 ? 'step' : 'steps'}`

  return (
    <div className={SCREEN}>
      <header className={BAR}>
        <BackLink />
        {!phone && <IconButton label={wide && panels.steps ? 'Hide steps' : 'Show steps'} icon={<Icon name="left" />} pressed={wide ? panels.steps : sheet === 'steps'} onClick={() => toggle('steps')} />}
        <div className="flex min-w-0 flex-1 flex-col md:flex-row md:items-center md:gap-2">
          <DiagramName name={diagram.name} onRename={canEdit ? (name) => history.change((all) => ({ ...all, name })) : undefined} />
          {readOnly ? (
            <Badge variant="secondary" size="sm" className="ms-2 shrink-0 self-start md:ms-0 md:self-auto">View only</Badge>
          ) : (
            <span role="status" className="shrink-0 px-2 text-xs text-muted-foreground md:px-0">
              {phone ? 'View and comment' : saved === diagram ? 'Saved' : 'Saving…'}
            </span>
          )}
        </div>
        <div role="group" aria-label="Also here" className="me-1 shrink-0"><AvatarGroup users={HERE} max={phone ? 1 : 3} size="xs" /></div>
        {!phone && <IconButton label="Version history" icon={<Icon name="history" />} onClick={() => setSheet('history')} />}
        {!phone && <IconButton label={wide && panels.details ? 'Hide details' : 'Show details'} icon={<Icon name="right" />} pressed={wide ? panels.details : sheet === 'details'} onClick={() => toggle('details')} />}
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <Button variant="ghost" size="icon" touchTarget aria-label="More actions"><Icon name="more" className="h-4 w-4" /></Button>
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            {phone && <DropdownMenuItem onSelect={() => setSheet('steps')}>List of steps</DropdownMenuItem>}
            {phone && <DropdownMenuItem onSelect={() => setSheet('history')}>Version history</DropdownMenuItem>}
            <DropdownMenuItem onSelect={() => setGrid(!grid)}>{grid ? 'Hide the grid' : 'Show the grid'}</DropdownMenuItem>
            {!viewer && <DropdownMenuItem onSelect={() => setPreviewing(!previewing)}>{previewing ? 'Back to editing' : 'See it as a viewer'}</DropdownMenuItem>}
            {!phone && <DropdownMenuItem onSelect={() => setKeysOpen(true)}>Keyboard shortcuts<span className="ms-auto ps-6 text-muted-foreground">?</span></DropdownMenuItem>}
          </DropdownMenuContent>
        </DropdownMenu>
        {viewer ? <Button size="sm" touchTarget disabled={asked} onClick={() => setAsked(true)}>{asked ? 'Asked to edit' : 'Ask to edit'}</Button>
          : previewing ? <Button size="sm" touchTarget onClick={() => setPreviewing(false)}>Back to editing</Button>
          : <ShareDialog name={diagram.name} open={sharing} onOpenChange={setSharing} />}
      </header>

      <ResizableLayout defaultSizes={[18, 62, 20]} minSizes={[14, 40, 16]} maxSizes={[30, 70, 32]} className="min-h-0 flex-1">
        <ResizablePane index={0} className="flex-col border-border" style={{ display: wide && panels.steps ? 'flex' : 'none', minWidth: 208, maxWidth: 400 }}>
          <PaneHeader title="Steps" subtitle={count} height="3.5rem" />
          <div className="min-h-0 flex-1 overflow-y-auto">{stepsPanel}</div>
        </ResizablePane>
        <ResizableDivider index={0} aria-label="Width of the steps panel" style={{ display: wide && panels.steps ? undefined : 'none' }} />

        <ResizablePane index={1} style={{ flexGrow: 1, overflow: 'hidden' }}>
          <main className="relative h-full">
            <InfiniteCanvas
              ref={canvas}
              {...view}
              minZoom={MIN_ZOOM}
              maxZoom={MAX_ZOOM}
              showGrid={grid}
              onTransformChange={setView}
              tabIndex={0}
              aria-label={`${diagram.name}, ${count}. Arrow keys move the view.`}
              className={cn('h-full w-full touch-none select-none', tool === 'select' ? 'cursor-grab active:cursor-grabbing' : 'cursor-crosshair')}
              onPointerDown={(event) => {
                if (event.button > 1) return
                if (!fingers.current.size) panned.current = false
                fingers.current.set(event.pointerId, { x: event.clientX, y: event.clientY })
              }}
              onPointerMove={canvasMove}
              onPointerUp={canvasLift}
              onPointerCancel={canvasLift}
              onClick={(event) => {
                if (panned.current) return
                const edge = event.currentTarget.getBoundingClientRect()
                if (tool === 'step') return addStep({ x: event.clientX - edge.left, y: event.clientY - edge.top })
                setSelectedId(null)
                if (sheet === 'details') setSheet(null)
              }}
              onKeyDown={(event) => {
                if (event.target !== event.currentTarget) return
                const way = ARROWS[event.key]
                if (way) setView((now) => ({ ...now, x: now.x - way.x * 40, y: now.y - way.y * 40 }))
                else if (event.key === 'Enter' && tool === 'step') addStep(middle())
                else return
                event.preventDefault()
              }}
            >
              <svg aria-hidden="true" width="1" height="1" className="pointer-events-none absolute left-0 top-0 overflow-visible">
                {diagram.lines.map((item) => {
                  const [a, b] = [find(item.from), find(item.to)]
                  if (!a || !b) return null
                  return (
                    <g key={item.id}>
                      <path d={linePath(a, b)} strokeWidth={1.5} className="fill-none stroke-muted-foreground opacity-70" />
                      {item.label && (
                        <text x={(a.x + b.x + STEP_WIDTH) / 2} y={(a.y + STEP_HEIGHT + b.y) / 2} textAnchor="middle" dominantBaseline="central" strokeWidth={6} className="fill-foreground stroke-background text-xs font-medium [paint-order:stroke]">{item.label}</text>
                      )}
                    </g>
                  )
                })}
              </svg>
              {diagram.steps.map((item) => {
                const talk = remarks.filter((other) => other.step === item.id).length
                return (
                  <button
                    key={item.id}
                    type="button"
                    aria-pressed={item.id === selectedId || item.id === from}
                    className={flowNodeVariants({ selected: item.id === selectedId || item.id === from ? 'true' : 'false', draggable: canEdit ? 'true' : 'false', className: 'gap-2.5 px-3 text-start' })}
                    style={{ left: item.x, top: item.y, width: STEP_WIDTH, height: STEP_HEIGHT }}
                    onPointerDown={(event) => stepDown(event, item)}
                    onPointerMove={stepMove}
                    onPointerCancel={() => { drag.current = null }}
                    onClick={(event) => stepClick(event, item)}
                    onKeyDown={(event) => {
                      const way = ARROWS[event.key]
                      if (!way || !canEdit) return
                      event.preventDefault()
                      edit(item.id, { x: item.x + way.x * 8, y: item.y + way.y * 8 }, `nudge ${item.id}`)
                    }}
                    onBlur={history.settle}
                  >
                    <Icon name={item.kind} className="h-4 w-4 shrink-0 text-primary" />
                    <span className="min-w-0 flex-1">
                      <span className="line-clamp-2 whitespace-normal">{item.name || 'Untitled step'}</span>
                      <span className="block truncate text-xs font-normal text-muted-foreground">{[item.by, item.takes].filter(Boolean).join(' · ')}</span>
                    </span>
                    {talk > 0 && (
                      <span className="flex shrink-0 items-center gap-1 text-xs font-normal text-muted-foreground">
                        <Icon name="comment" className="h-3.5 w-3.5" />{talk}<span className="sr-only">{talk === 1 ? ' comment' : ' comments'}</span>
                      </span>
                    )}
                  </button>
                )
              })}
            </InfiniteCanvas>

            {diagram.steps.length > 0 && <LiveCursors cursors={POINTERS.map((item) => ({ ...item, x: item.x * view.zoom + view.x, y: item.y * view.zoom + view.y }))} />}

            {!diagram.steps.length && tool === 'select' && (
              <div className="pointer-events-none absolute inset-0 grid place-items-center pb-16">
                <EmptyState
                  title="Start with the first thing that happens"
                  description={canEdit ? 'Add a step, name it, then draw a line to what comes next.' : 'There is nothing here yet. Add the first step in a wider window.'}
                  actions={canEdit ? <Button className="pointer-events-auto" variant="outline" onClick={() => addStep(middle())}>Add the first step</Button> : undefined}
                />
              </div>
            )}

            <p role="status" className={cn('pointer-events-none absolute left-1/2 top-3 w-max max-w-[calc(100%-1.5rem)] -translate-x-1/2 rounded-md border border-border bg-popover px-3 py-1.5 text-xs text-popover-foreground shadow-sm', !hint && 'sr-only')}>{hint}</p>

            <div role="group" aria-label="Tools" className="absolute bottom-3 left-1/2 flex w-max -translate-x-1/2 items-center gap-1 rounded-lg border border-border bg-popover p-1 text-popover-foreground shadow-md">
              {canEdit && (
                <>
                  <IconButton label="Select and move" icon={<Icon name="select" />} pressed={tool === 'select'} aria-keyshortcuts="V" onClick={() => pickTool('select')} />
                  <IconButton label="Add a step" icon={<Icon name="add" />} pressed={tool === 'step'} aria-keyshortcuts="S" onClick={() => pickTool('step')} />
                  <IconButton label="Connect two steps" icon={<Icon name="connect" />} pressed={tool === 'connect'} aria-keyshortcuts="C" onClick={() => pickTool('connect')} />
                  <span aria-hidden="true" className="h-5 w-px bg-border" />
                  <IconButton label="Undo" icon={<Icon name="undo" />} disabled={!history.canUndo} aria-keyshortcuts="Meta+Z Control+Z" onClick={history.undo} />
                  <IconButton label="Redo" icon={<Icon name="redo" />} disabled={!history.canRedo} aria-keyshortcuts="Meta+Shift+Z Control+Shift+Z" onClick={history.redo} />
                  <span aria-hidden="true" className="h-5 w-px bg-border" />
                </>
              )}
              <IconButton label="Zoom out" icon={<Icon name="minus" />} disabled={view.zoom <= MIN_ZOOM} onClick={() => zoomBy(0.8)} />
              <Button variant="ghost" className="w-14 px-0 tabular-nums" aria-label={`Zoom is ${percent}. Set it to 100%`} onClick={() => zoomTo(1)}>{percent}</Button>
              <IconButton label="Zoom in" icon={<Icon name="plus" />} disabled={view.zoom >= MAX_ZOOM} onClick={() => zoomBy(1.25)} />
              <IconButton label="Fit the whole diagram" icon={<Icon name="fit" />} onClick={fit} />
            </div>
          </main>
        </ResizablePane>

        <ResizableDivider index={1} aria-label="Width of the details panel" style={{ display: wide && panels.details ? undefined : 'none' }} />
        <ResizablePane index={2} className="flex-col" style={{ display: wide && panels.details ? 'flex' : 'none', minWidth: 256, maxWidth: 420 }}>
          <PaneHeader title={detailsTitle} subtitle={detailsSubtitle} height="3.5rem" />
          <div className="min-h-0 flex-1 overflow-y-auto">{wide && detailsPanel}</div>
        </ResizablePane>
      </ResizableLayout>

      {!wide && sheet === 'steps' && <PanelSheet side="left" title="Steps" description={count} onClose={closeSheet}>{stepsPanel}</PanelSheet>}
      {!wide && sheet === 'details' && <PanelSheet side={phone ? 'bottom' : 'right'} floating title={detailsTitle} description={detailsSubtitle} onClose={closeSheet}>{detailsPanel}</PanelSheet>}
      {sheet === 'history' && (
        <PanelSheet side="right" title="Version history" description="Going back keeps every later version." onClose={closeSheet}>
          <ul className="flex flex-col divide-y divide-border px-4">
            {VERSIONS.map((version) => (
              <li key={version.id} className="flex items-center justify-between gap-3 py-3 text-sm">
                <div className="min-w-0">
                  <p className="font-medium">{version.when}</p>
                  <p>{version.what}</p>
                  <p className="text-xs text-muted-foreground">{version.who}</p>
                </div>
                {canEdit && (
                  <Button variant="outline" size="sm" onClick={() => {
                    announce.current = `Went back to ${version.when}`
                    history.change(() => version.diagram)
                    setSelectedId(null)
                    setSheet(null)
                  }}>Go back to this</Button>
                )}
              </li>
            ))}
          </ul>
        </PanelSheet>
      )}

      <ShortcutsDialog open={keysOpen} onOpenChange={setKeysOpen} openShortcut={!phone} shortcuts={SHORTCUTS} groupOrder={['Tools', 'Edit', 'View']} />
      <Snackbar open={notice !== ''} message={notice} actionLabel="Undo" onAction={history.undo} onClose={() => setNotice('')} className="mb-16" />
    </div>
  )
}

const ARROWS: Record<string, Point | undefined> = {
  ArrowLeft: { x: -1, y: 0 }, ArrowRight: { x: 1, y: 0 }, ArrowUp: { x: 0, y: -1 }, ArrowDown: { x: 0, y: 1 },
}

/* -------------------------------------------------------------- screen --- */

function Opening() {
  const panel = 'hidden shrink-0 flex-col gap-4 p-4 lg:flex'
  return (
    <div className={SCREEN} aria-busy="true">
      <header className={BAR}>
        <BackLink />
        <h1 className="sr-only">Opening the diagram</h1>
        <Skeleton className="ms-2 h-4 w-40" />
        <span className="flex-1" />
        <Skeleton shape="circular" width={24} height={24} />
        <Skeleton shape="rounded" className="ms-2 h-8 w-16" />
      </header>
      <div className="flex min-h-0 flex-1">
        <div className={cn(panel, 'w-64 border-e border-border')}>
          {[72, 56, 64, 48, 68].map((width) => <Skeleton key={width} className="h-4" width={`${width}%`} />)}
        </div>
        <main className="flex min-w-0 flex-1 flex-col items-center justify-center gap-12 p-6">
          {[0, 1, 2, 3].map((item) => <Skeleton key={item} shape="rounded" className="h-16 w-full max-w-52" />)}
        </main>
        <div className={cn(panel, 'w-72 border-s border-border')}>
          {[0, 1, 2].map((item) => <Skeleton key={item} shape="rounded" className="h-10 w-full" />)}
        </div>
      </div>
    </div>
  )
}

function NotOpened({ onRetry }: { onRetry: () => void }) {
  return (
    <div className={SCREEN}>
      <header className={BAR}>
        <BackLink />
        <h1 className="truncate px-2 text-sm font-semibold">{RETURNS.name}</h1>
      </header>
      <main className="grid min-h-0 flex-1 place-items-center">
        <EmptyState
          role="alert"
          tone="danger"
          icon={<Icon name="alert" className="h-5 w-5" />}
          title="This diagram did not open"
          description="The connection dropped before it arrived. Your diagram is safe: nothing was changed."
          actions={
            <>
              <Button onClick={onRetry}>Try again</Button>
              <Button asChild variant="outline"><a href="#all-diagrams">All diagrams</a></Button>
            </>
          }
        />
      </main>
    </div>
  )
}

export type WorkspaceState = 'ready' | 'loading' | 'empty' | 'error'

/** A diagram editor whose canvas fills the window, between two panels that can be resized and hidden. */
export default function WorkspaceLayout({ state = 'ready', viewer = false }: {
  state?: WorkspaceState
  /** For somebody who may look and not change anything. */
  viewer?: boolean
}) {
  const [phase, setPhase] = React.useState(state)
  React.useEffect(() => setPhase(state), [state])
  React.useEffect(() => {
    if (phase !== 'loading' || state !== 'error') return
    // Trying again works in this example.
    const timer = setTimeout(() => setPhase('ready'), 900)
    return () => clearTimeout(timer)
  }, [phase, state])

  if (phase === 'loading') return <Opening />
  if (phase === 'error') return <NotOpened onRetry={() => setPhase('loading')} />
  return <Editor key={phase} start={phase === 'empty' ? NEW_DIAGRAM : RETURNS} viewer={viewer} />
}
