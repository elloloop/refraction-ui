'use client'

import {
  Avatar,
  AvatarFallback,
  Badge,
  Button,
  Callout,
  CalloutDescription,
  Card,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogOverlay,
  DialogTitle,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
  EmptyState,
  Field,
  IconButton,
  Input,
  ListItem,
  ListItemGroup,
  NativeSelect,
  PageHeader,
  Skeleton,
  Switch,
} from '@refraction-ui/react'
import { type FormEvent, type ReactNode, type Ref, useEffect, useId, useRef, useState } from 'react'

/** Where the way out of the settings leads. */
const APP_HOME = '#'
const REQUEST_TIME = 300

/** Stands in for your request. Like one, it fails without a connection. */
async function send() {
  await new Promise((resolve) => setTimeout(resolve, REQUEST_TIME))
  if (!navigator.onLine) throw new Error('No connection')
}

// The sections: what belongs to one person first, then what everybody shares.

type SectionId = 'profile' | 'preferences' | 'notifications' | 'general' | 'members' | 'permissions'
type Scope = 'Personal' | 'Workspace'

interface Section {
  id: SectionId
  scope: Scope
  title: string
  description: string
  icon: IconName
}

const SECTIONS: Section[] = [
  { id: 'profile', scope: 'Personal', title: 'Profile', description: 'How other people see you.', icon: 'person' },
  { id: 'preferences', scope: 'Personal', title: 'Preferences', description: 'How the app looks and starts for you. Changes are saved at once.', icon: 'sliders' },
  { id: 'notifications', scope: 'Personal', title: 'Notifications', description: 'What we tell you about, and where. Changes are saved at once.', icon: 'bell' },
  { id: 'general', scope: 'Workspace', title: 'General', description: 'The name and address that everybody sees.', icon: 'building' },
  { id: 'members', scope: 'Workspace', title: 'Members', description: 'Everybody who can open this workspace.', icon: 'people' },
  { id: 'permissions', scope: 'Workspace', title: 'Permissions', description: 'What members can do. Changes are saved at once, for everybody.', icon: 'shield' },
]

const SCOPES: { scope: Scope; explanation: string }[] = [
  { scope: 'Personal', explanation: 'Only for you' },
  { scope: 'Workspace', explanation: 'For everybody in it' },
]

// Settings that are saved as soon as they change: a switch, or a choice when there are options.

const DEFAULTS = {
  language: 'English',
  timeZone: 'Lisbon (GMT+0)',
  weekStart: 'Monday',
  startPage: 'My tasks',
  compactLists: false,
  mentions: true,
  assignments: true,
  weeklySummary: false,
  securityAlerts: true,
  phone: true,
  quietHours: '20:00 to 08:00',
  createProjects: 'Everybody',
  invitePeople: 'Owner and admins',
  exportData: 'Owner and admins',
  shareOutside: true,
  twoStep: false,
}

type SettingKey = keyof typeof DEFAULTS
type Values = Record<SettingKey, string | boolean>

interface Setting {
  key: SettingKey
  label: string
  hint?: string
  options?: string[]
  /** It cannot be changed, and the hint says why. */
  locked?: boolean
}

const WHO = ['Owner and admins', 'Everybody']

const SETTING_GROUPS: Partial<Record<SectionId, { title: string; settings: Setting[] }[]>> = {
  preferences: [
    {
      title: 'Language and time',
      settings: [
        { key: 'language', label: 'Language', options: ['English', 'Français', 'Português', 'Svenska'] },
        { key: 'timeZone', label: 'Time zone', hint: 'Due dates and reminders use it.', options: ['Lisbon (GMT+0)', 'Paris (GMT+1)', 'Helsinki (GMT+2)', 'New York (GMT-5)'] },
        { key: 'weekStart', label: 'First day of the week', options: ['Monday', 'Saturday', 'Sunday'] },
      ],
    },
    {
      title: 'Screens',
      settings: [
        { key: 'startPage', label: 'Start page', hint: 'What you see after signing in.', options: ['My tasks', 'All projects', 'Calendar'] },
        { key: 'compactLists', label: 'Compact lists', hint: 'About 6 more rows fit on a laptop screen.' },
      ],
    },
  ],
  notifications: [
    {
      title: 'Email me when',
      settings: [
        { key: 'mentions', label: 'Somebody mentions me' },
        { key: 'assignments', label: 'A task is assigned to me' },
        { key: 'weeklySummary', label: 'The week is over', hint: 'One email on Friday with what was finished and what is late.' },
        { key: 'securityAlerts', label: 'My account is used on a new device', hint: 'Always on, so that you hear about it if it was not you.', locked: true },
      ],
    },
    {
      title: 'On my phone',
      settings: [
        { key: 'phone', label: 'Send the same notifications to my phone' },
        { key: 'quietHours', label: 'Quiet hours', hint: 'Nothing makes a sound between these times.', options: ['Off', '20:00 to 08:00', '22:00 to 07:00'] },
      ],
    },
  ],
  permissions: [
    {
      title: 'Who can',
      settings: [
        { key: 'createProjects', label: 'Create projects', options: WHO },
        { key: 'invitePeople', label: 'Invite people', hint: 'Each person adds a seat to the bill.', options: WHO },
        { key: 'exportData', label: 'Export data', hint: 'Every task and file, as one archive.', options: WHO },
      ],
    },
    {
      title: 'Security',
      settings: [
        { key: 'shareOutside', label: 'Projects can be shared by link', hint: 'Anybody with the link can read the project without signing in.' },
        { key: 'twoStep', label: 'Everybody needs two-step sign-in', hint: 'A code from their phone, besides the password.' },
      ],
    },
  ],
}

// Settings that are typed, so they need a Save button.

const PERSONAL_TEXTS = { name: 'Ines Moreau', jobTitle: 'Studio lead' }
const WORKSPACE_TEXTS = { workspaceName: 'Larkfield Studio', address: 'larkfield' }
const TEXTS = { ...PERSONAL_TEXTS, ...WORKSPACE_TEXTS }

type TextKey = keyof typeof TEXTS
type Texts = Record<TextKey, string>

interface TextSetting {
  key: TextKey
  label: string
  hint?: string
  autoComplete?: string
  /** Says what is wrong with the text, if anything is. */
  check?: (text: string) => string | undefined
}

const ADDRESS = /^[a-z0-9-]{3,30}$/

const PROFILE: TextSetting[] = [
  { key: 'name', label: 'Name', autoComplete: 'name', check: (text) => (text ? undefined : 'Enter your name.') },
  { key: 'jobTitle', label: 'Job title', hint: 'Shown beside your name in the list of members.', autoComplete: 'organization-title' },
]
const WORKSPACE: TextSetting[] = [
  { key: 'workspaceName', label: 'Name', check: (text) => (text ? undefined : 'Enter a name for the workspace.') },
  {
    key: 'address',
    label: 'Address',
    hint: 'The part before .larkfield.example. Links with the old address stop working.',
    check: (text) => (ADDRESS.test(text) ? undefined : 'Use 3 to 30 small letters, numbers or hyphens.'),
  },
]

type Role = 'Owner' | 'Admin' | 'Member'

interface Person {
  name: string
  email: string
  role: Role
  invited?: boolean
  /** Has no two-step sign-in yet. */
  passwordOnly?: boolean
}

const NAMES = new Intl.ListFormat('en')
const YOUR_EMAIL = 'ines@larkfield.example'
const GIVEN_ROLES: Role[] = ['Admin', 'Member']
const COLLEAGUES: Person[] = [
  { name: 'Tomas Lind', email: 'tomas@larkfield.example', role: 'Admin' },
  { name: 'Priya Raman', email: 'priya@larkfield.example', role: 'Member' },
  { name: 'Owen Hart', email: 'owen@larkfield.example', role: 'Member', passwordOnly: true },
  { name: 'Mei Tanaka', email: 'mei@larkfield.example', role: 'Member', passwordOnly: true },
  { name: 'sofia@larkfield.example', email: 'sofia@larkfield.example', role: 'Member', invited: true },
]

function peopleFor(yourRole: Role): Person[] {
  const you: Person = { name: TEXTS.name, email: YOUR_EMAIL, role: yourRole }
  // There is always one owner. When it is not you, it is the first colleague.
  const colleagues = yourRole === 'Owner' ? COLLEAGUES : COLLEAGUES.map((person, index) => (index === 0 ? { ...person, role: 'Owner' as const } : person))
  return [you, ...colleagues]
}

/** A question to answer before something happens. */
interface Question {
  title: string
  text: string
  action: string
  cancel?: string
  destructive?: boolean
  /** What to type before it happens: for what cannot be undone and touches other people. */
  confirmWith?: string
  /** One of these has to be chosen. */
  options?: { value: string; label: string }[]
  /** Nothing is sent, so nothing can fail. */
  local?: boolean
  onConfirm: (chosen: string) => void
}

export interface SettingsProps {
  state?: 'ready' | 'loading' | 'empty' | 'error'
  /** What you are in the workspace. It decides which settings are here at all. */
  yourRole?: Role
}

export default function Settings({ state = 'ready', yourRole = 'Owner' }: SettingsProps) {
  // A new key starts over, so another state never keeps what was typed in the last one.
  return <SettingsScreen key={`${state} ${yourRole}`} state={state} yourRole={yourRole} />
}

function SettingsScreen({ state, yourRole }: Required<SettingsProps>) {
  const [status, setStatus] = useState(state === 'empty' ? 'ready' : state)
  // With a router, each section is an address: /settings/members. Then Back and links work.
  const [sectionId, setSectionId] = useState<SectionId>(state === 'empty' ? 'members' : 'profile')
  /** On a phone the list and the section are two screens. */
  const [listOpen, setListOpen] = useState(state === 'ready')
  const [values, setValues] = useState<Values>(DEFAULTS)
  const [failed, setFailed] = useState<SettingKey>()
  const [saved, setSaved] = useState<Texts>(TEXTS)
  const [texts, setTexts] = useState<Texts>(TEXTS)
  const [people, setPeople] = useState(() => (state === 'empty' ? peopleFor(yourRole).slice(0, 1) : peopleFor(yourRole)))
  const [question, setQuestion] = useState<Question>()
  const [inviting, setInviting] = useState(false)
  const [ended, setEnded] = useState<{ title: string; description: string; next: string }>()

  const headingRef = useRef<HTMLElement>(null)
  const navRef = useRef<HTMLElement>(null)
  const moveFocus = useRef<'heading' | 'list'>(undefined)

  const role = people.find((person) => person.email === YOUR_EMAIL)?.role ?? yourRole
  const sections = SECTIONS.filter((section) => section.scope === 'Personal' || role !== 'Member')
  const section = sections.find(({ id }) => id === sectionId) ?? sections[0]
  const unsaved = Object.keys(TEXTS).some((key) => texts[key as TextKey] !== saved[key as TextKey])
  const workspace = saved.workspaceName

  // When the control that had the focus is gone, what took its place gets it.
  useEffect(() => {
    const target = moveFocus.current
    moveFocus.current = undefined
    if (!target || isShown(document.activeElement)) return
    if (target === 'heading') headingRef.current?.focus()
    else navRef.current?.querySelector<HTMLElement>('[aria-current]')?.focus()
  })

  useEffect(() => {
    if (!unsaved) return
    const warn = (event: BeforeUnloadEvent) => event.preventDefault()
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [unsaved])

  /** Goes somewhere else, and asks first when something typed would be lost. */
  function leave(go: () => void) {
    if (!unsaved) return go()
    setQuestion({
      title: 'Leave without saving?',
      text: `What you changed in ${section.title} is not saved yet.`,
      action: 'Discard changes',
      cancel: 'Keep editing',
      destructive: true,
      local: true,
      onConfirm: () => {
        setTexts(saved)
        go()
      },
    })
  }

  function openSection(id: SectionId) {
    if (id === section.id && !listOpen) return
    leave(() => {
      moveFocus.current = 'heading'
      setSectionId(id)
      setListOpen(false)
      setFailed(undefined)
    })
  }

  function backToList() {
    leave(() => {
      moveFocus.current = 'list'
      setListOpen(true)
    })
  }

  async function load() {
    setStatus('loading')
    setStatus(await send().then(() => 'ready' as const, () => 'error' as const))
  }

  async function save(key: SettingKey, value: string | boolean) {
    const before = values[key]
    setValues((now) => ({ ...now, [key]: value }))
    setFailed(undefined)
    try {
      await send()
    } catch {
      setValues((now) => ({ ...now, [key]: before }))
      setFailed(key)
    }
  }

  function change(key: SettingKey, value: string | boolean) {
    const shutOut = people.filter((person) => person.passwordOnly).map(({ name }) => name)
    if (key !== 'twoStep' || !value || !shutOut.length) return save(key, value)
    // The one switch here that stops other people's work, so it asks.
    setQuestion({
      title: 'Require two-step sign-in?',
      text: `${NAMES.format(shutOut)} have not set it up. They are signed out now, and set it up the next time they sign in.`,
      action: 'Require two-step sign-in',
      local: true,
      onConfirm: () => void save(key, value),
    })
  }

  function setRole(email: string, next: Role) {
    setPeople((now) => now.map((person) => (person.email === email ? { ...person, role: next } : person)))
  }

  function askToRemove(person: Person) {
    setQuestion({
      title: person.invited ? `Cancel the invitation for ${person.email}?` : `Remove ${person.name}?`,
      text: person.invited
        ? 'The link in the email stops working.'
        : `${person.name} is signed out of ${workspace} at once. Their tasks and files stay.`,
      action: person.invited ? 'Cancel invitation' : 'Remove person',
      cancel: person.invited ? 'Keep it' : undefined,
      destructive: true,
      onConfirm: () => {
        moveFocus.current = 'heading'
        setPeople((now) => now.filter(({ email }) => email !== person.email))
      },
    })
  }

  function askToTransfer() {
    setQuestion({
      title: `Transfer ${workspace}?`,
      text: 'The new owner decides about billing and about deleting the workspace. You become an admin, and only they can make you the owner again.',
      action: 'Transfer workspace',
      destructive: true,
      options: people.filter((person) => person.email !== YOUR_EMAIL && !person.invited).map(({ name, email }) => ({ value: email, label: name })),
      onConfirm: (email) => {
        moveFocus.current = 'heading'
        setRole(email, 'Owner')
        setRole(YOUR_EMAIL, 'Admin')
      },
    })
  }

  function askToDeleteWorkspace() {
    setQuestion({
      title: `Delete ${workspace}?`,
      text: `Its 14 projects and 1,208 files are deleted${people.length > 1 ? ` for all ${people.length} people` : ''}. Nobody can bring them back, and neither can we.`,
      action: 'Delete workspace',
      destructive: true,
      confirmWith: workspace,
      onConfirm: () => end(`${workspace} is deleted`, 'We sent an email to everybody who was in it.', 'Go to your workspaces'),
    })
  }

  function askToDeleteAccount() {
    setQuestion({
      title: 'Delete your account?',
      text: `You leave ${workspace}, and your profile and settings are deleted. The tasks and files you made stay there.`,
      action: 'Delete account',
      destructive: true,
      confirmWith: YOUR_EMAIL,
      onConfirm: () => end('Your account is deleted', 'You are signed out on every device.', 'Go to the start page'),
    })
  }

  function end(title: string, description: string, next: string) {
    moveFocus.current = 'heading'
    setTexts(saved)
    setEnded({ title, description, next })
  }

  function saveTexts(typed: Partial<Texts>) {
    setSaved((now) => ({ ...now, ...typed }))
    setTexts((now) => ({ ...now, ...typed }))
  }

  if (ended) {
    return (
      <main className="flex min-h-dvh items-center justify-center bg-background p-6 text-foreground">
        <PageHeader
          ref={headingRef}
          tabIndex={-1}
          className="outline-none"
          title={ended.title}
          description={ended.description}
          actions={<Button asChild><a href={APP_HOME}>{ended.next}</a></Button>}
        />
      </main>
    )
  }

  /** What a section is set to, so that a phone's list answers many questions without opening one. */
  const summaries: Record<SectionId, string> = {
    profile: saved.name,
    preferences: `${values.language}, ${values.startPage} first`,
    notifications: values.phone ? 'Email and phone' : 'Email only',
    general: workspace,
    members: people.length === 1 ? 'Only you' : `${people.length} people`,
    permissions: values.twoStep ? 'Two-step sign-in needed' : 'Two-step sign-in not needed',
  }

  const textSettings = { texts, onChange: (key: TextKey, text: string) => setTexts((now) => ({ ...now, [key]: text })), onSave: saveTexts }
  const groups = SETTING_GROUPS[section.id]?.map(({ title, settings }) => (
    <Group key={title} title={title}>
      {settings.map((setting) => (
        <SettingRow
          key={setting.key}
          setting={setting}
          value={values[setting.key]}
          error={failed === setting.key ? 'Not saved: you are offline. Try again when you are back.' : undefined}
          onChange={(value) => change(setting.key, value)}
        />
      ))}
    </Group>
  ))

  const contents: Record<SectionId, ReactNode> = {
    profile: (
      <>
        <TextGroup title="About you" settings={PROFILE} {...textSettings}>
          <Row label="Email" hint="You sign in with it." labelled={false}>
            {() => <p className="break-words text-sm sm:text-end">{YOUR_EMAIL}</p>}
          </Row>
        </TextGroup>
        <Group title="Delete your account" danger>
          <ActionRow
            label="Account"
            hint={role === 'Owner' ? `You own ${workspace}. Transfer it to somebody or delete it first, under General.` : 'Deletes your profile and your settings.'}
            action="Delete account"
            disabled={role === 'Owner'}
            onAction={askToDeleteAccount}
          />
        </Group>
      </>
    ),
    preferences: groups,
    notifications: groups,
    general: (
      <>
        <TextGroup title="Workspace" settings={WORKSPACE} {...textSettings} />
        {role === 'Owner' && (
          <Group title="Transfer or delete" danger>
            <ActionRow label="Transfer the workspace" hint={people.length === 1 ? 'Invite somebody first, so that there is a person to give it to.' : 'Somebody else becomes the owner. You stay as an admin.'} action="Transfer workspace" disabled={people.length === 1} onAction={askToTransfer} />
            <ActionRow label="Delete the workspace" hint="Deletes every project and file, for everybody. It cannot be undone." action="Delete workspace" onAction={askToDeleteWorkspace} />
          </Group>
        )}
      </>
    ),
    members: (
      <Members people={people} onRole={setRole} onRemove={askToRemove} onInvite={() => setInviting(true)} />
    ),
    permissions: groups,
  }

  return (
    <main className="flex h-dvh flex-col bg-background text-foreground md:flex-row">
      <div className={`flex flex-col border-border md:w-64 md:shrink-0 md:border-e ${listOpen ? 'max-md:min-h-0 max-md:flex-1' : ''}`}>
        <div className={`flex flex-col items-start gap-1 px-4 pb-2 pt-4 ${listOpen ? '' : 'max-md:sr-only'}`}>
          <a href={APP_HOME} className={`-ms-1 inline-flex min-h-11 items-center gap-1 text-sm text-muted-foreground hover:text-foreground ${listOpen ? '' : 'max-md:hidden'}`}>
            <Icon name="back" />
            {workspace}
          </a>
          <h1 className="text-xl font-semibold tracking-tight">Settings</h1>
        </div>
        <nav ref={navRef} aria-label="Settings" className={`min-h-0 flex-1 overflow-y-auto px-2 pb-6 ${listOpen ? '' : 'max-md:hidden'}`}>
          {SCOPES.filter(({ scope }) => sections.some((each) => each.scope === scope)).map(({ scope, explanation }) => (
            <div key={scope} className="pt-4">
              <p id={`settings-${scope}`} className="px-3 pb-2 text-xs text-muted-foreground">
                <span className="font-semibold text-foreground">{scope}</span> · {explanation}
              </p>
              <ListItemGroup
                context="navigation"
                aria-labelledby={`settings-${scope}`}
                className="md:[--rfr-list-item-height:2.5rem] md:[--rfr-list-item-padding-y:0.25rem]"
              >
                {sections.filter((each) => each.scope === scope).map(({ id, title, icon }) => (
                  <ListItem
                    key={id}
                    // On a phone the list is a screen of its own, where no section is open.
                    className="max-md:[--rfr-list-item-bar-bg:transparent] max-md:[--rfr-list-item-bg-selected:transparent] max-md:[--rfr-list-item-fg-selected:hsl(var(--foreground))]"
                    leading={<Icon name={icon} />}
                    title={title}
                    subtitle={status === 'ready' ? <span className="text-muted-foreground md:hidden">{summaries[id]}</span> : undefined}
                    trailing={<Icon name="next" className="md:hidden" />}
                    selected={id === section.id}
                    onTap={() => openSection(id)}
                  />
                ))}
              </ListItemGroup>
            </div>
          ))}
        </nav>
      </div>

      <section key={section.id} aria-label={section.title} aria-busy={status === 'loading'} className={`min-h-0 min-w-0 flex-1 overflow-y-auto ${listOpen ? 'max-md:hidden' : ''}`}>
        <div className="sticky top-0 z-10 border-b border-border bg-background px-2 py-1 md:hidden">
          <Button variant="ghost" size="lg" className="[--rfr-button-padding-x-lg:0.5rem]" onClick={backToList}>
            <Icon name="back" />
            Settings
          </Button>
        </div>
        <div className="mx-auto flex max-w-[45rem] flex-col gap-8 px-4 py-6 md:px-8 md:py-10">
          <PageHeader
            ref={headingRef}
            tabIndex={-1}
            className="outline-none"
            as="h2"
            kicker={section.scope === 'Personal' ? 'Personal' : workspace}
            title={section.title}
            description={section.description}
            actions={section.id === 'members' && status === 'ready' && people.length > 1 ? <Button touchTarget onClick={() => setInviting(true)}>Invite people</Button> : undefined}
          />
          {status === 'loading' && <LoadingRows />}
          {status === 'error' && (
            <EmptyState
              bordered
              tone="danger"
              icon={<Icon name="warning" />}
              title="Your settings did not load"
              description="Nothing was changed. Check your connection, then try again."
              actions={<Button touchTarget onClick={load}>Try again</Button>}
            />
          )}
          {status === 'ready' && contents[section.id]}
        </div>
      </section>

      {question && <QuestionDialog key={question.title} question={question} onClose={() => setQuestion(undefined)} />}
      {inviting && (
        <InviteDialog
          workspace={workspace}
          taken={people.map(({ email }) => email)}
          onClose={() => setInviting(false)}
          onInvited={(invited) => {
            moveFocus.current = 'heading'
            setPeople((now) => [...now, ...invited])
          }}
        />
      )}
    </main>
  )
}

function isShown(element: Element | null) {
  return element !== null && element !== document.body && element.getClientRects().length > 0
}

/** Rows that belong together, in one card under their title. */
function Group({ title, danger, footer, children }: { title: string; danger?: boolean; footer?: ReactNode; children: ReactNode }) {
  const id = useId()
  return (
    <div role="group" aria-labelledby={id} className={danger ? 'mt-4' : undefined}>
      <h3 id={id} className="mb-3 text-base font-semibold">{title}</h3>
      <Card className={`divide-y divide-border ${danger ? '[--rfr-card-border:hsl(var(--destructive)/0.5)]' : ''}`}>
        {children}
        {footer && <div className="flex flex-wrap items-center gap-3 p-4">{footer}</div>}
      </Card>
    </div>
  )
}

interface ControlProps {
  id: string
  'aria-describedby'?: string
  'aria-invalid'?: true
}

interface RowProps {
  label: string
  hint?: string
  error?: string
  /** The control is small enough to stay at the end of the row on a phone. */
  small?: boolean
  /** The control has a name of its own, or is only text. */
  labelled?: boolean
  children: (control: ControlProps) => ReactNode
}

/** One setting: its name and what it does at the start, its control at the end. */
function Row({ label, hint, error, small, labelled = true, children }: RowProps) {
  const id = useId()
  const described = [hint && `${id}-hint`, error && `${id}-error`].filter(Boolean).join(' ') || undefined
  return (
    <div className={`flex justify-between gap-x-8 gap-y-3 p-4 ${small ? 'relative items-center' : 'flex-col sm:flex-row sm:items-center'}`}>
      <div className="min-w-0">
        {/* A switch is small, so its label covers the whole row and answers to a finger. */}
        {labelled ? <label htmlFor={id} className={`text-sm font-medium ${small ? 'before:absolute before:inset-0' : ''}`}>{label}</label> : <p className="text-sm font-medium">{label}</p>}
        {hint && <p id={`${id}-hint`} className="mt-0.5 text-sm text-muted-foreground">{hint}</p>}
        {/* Always here, so that a screen reader says the message when it comes. */}
        <p id={`${id}-error`} role="status" className="text-sm text-destructive-text">{error}</p>
      </div>
      <div className={small ? 'relative shrink-0' : 'sm:w-64 sm:shrink-0'}>
        {children({ id, 'aria-describedby': described, 'aria-invalid': error ? true : undefined })}
      </div>
    </div>
  )
}

function SettingRow({ setting, value, error, onChange }: { setting: Setting; value: string | boolean; error?: string; onChange: (value: string | boolean) => void }) {
  const { label, hint, options, locked } = setting
  return (
    <Row label={label} hint={hint} error={error} small={!options}>
      {(control) =>
        options ? (
          <NativeSelect {...control} containerClassName="w-full" value={String(value)} disabled={locked} onChange={(event) => onChange(event.target.value)}>
            {options.map((option) => <option key={option}>{option}</option>)}
          </NativeSelect>
        ) : (
          <Switch {...control} checked={value === true} disabled={locked} onCheckedChange={onChange} />
        )
      }
    </Row>
  )
}

/** A row whose button opens a question. The button is quiet here: only the one that does it is red. */
function ActionRow({ label, hint, action, disabled, onAction }: { label: string; hint: string; action: string; disabled?: boolean; onAction: () => void }) {
  return (
    <Row label={label} hint={hint} labelled={false}>
      {(control) => (
        <div className="flex sm:justify-end">
          <Button {...control} variant="outline" touchTarget disabled={disabled} onClick={onAction}>{action}</Button>
        </div>
      )}
    </Row>
  )
}

interface TextGroupProps {
  title: string
  settings: TextSetting[]
  texts: Texts
  onChange: (key: TextKey, text: string) => void
  onSave: (typed: Partial<Texts>) => void
  children?: ReactNode
}

/** Texts that are saved together, by the button at the foot of their card. */
function TextGroup({ title, settings, texts, onChange, onSave, children }: TextGroupProps) {
  const [errors, setErrors] = useState<Partial<Texts>>({})
  const [progress, setProgress] = useState<'typing' | 'saving' | 'saved' | 'failed'>('typing')

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = event.currentTarget
    const typed: Partial<Texts> = {}
    const wrong: Partial<Texts> = {}
    for (const { key, check } of settings) {
      typed[key] = texts[key].trim()
      const problem = check?.(typed[key])
      if (problem) wrong[key] = problem
    }
    setErrors(wrong)
    const first = settings.find(({ key }) => wrong[key])
    if (first) return form.querySelector<HTMLInputElement>(`[name="${first.key}"]`)?.focus()
    setProgress('saving')
    try {
      await send()
      onSave(typed)
      setProgress('saved')
    } catch {
      setProgress('failed')
    }
  }

  return (
    <form noValidate onSubmit={submit}>
      <Group
        title={title}
        footer={
          <>
            <Button type="submit" touchTarget loading={progress === 'saving'}>Save changes</Button>
            <p role="status" className="text-sm">
              {progress === 'saved' && <span className="inline-flex items-center gap-1 text-success-text"><Icon name="check" />Saved</span>}
              {progress === 'failed' && <span className="text-destructive-text">Not saved: you are offline. Your text is still here.</span>}
            </p>
          </>
        }
      >
        {settings.map(({ key, label, hint, autoComplete }) => (
          <Row key={key} label={label} hint={hint} error={errors[key]}>
            {(control) => (
              <Input
                {...control}
                name={key}
                autoComplete={autoComplete ?? 'off'}
                value={texts[key]}
                readOnly={progress === 'saving'}
                onChange={(event) => {
                  onChange(key, event.target.value)
                  setErrors((now) => ({ ...now, [key]: undefined }))
                  setProgress('typing')
                }}
              />
            )}
          </Row>
        ))}
        {children}
      </Group>
    </form>
  )
}

interface MembersProps {
  people: Person[]
  onRole: (email: string, role: Role) => void
  onRemove: (person: Person) => void
  onInvite: () => void
}

function Members({ people, onRole, onRemove, onInvite }: MembersProps) {
  const [resent, setResent] = useState<string>()
  return (
    <>
      <Card asChild className="divide-y divide-border">
        <ul>
          {people.map((person) => {
            const you = person.email === YOUR_EMAIL
            const fixed = you || person.role === 'Owner'
            return (
              <li key={person.email} className="flex flex-wrap items-center gap-x-3 gap-y-2 p-4">
                <Avatar size="md"><AvatarFallback aria-hidden>{initials(person.name)}</AvatarFallback></Avatar>
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-2 text-sm font-medium">
                    <span className="truncate">{person.name}</span>
                    {you && <Badge variant="outline" size="sm">You</Badge>}
                    {person.invited && <Badge variant="secondary" size="sm">Invited</Badge>}
                  </div>
                  <p role="status" className="truncate text-sm text-muted-foreground">
                    {resent === person.email ? 'Invitation sent again' : person.invited ? 'Has not answered yet' : person.email}
                  </p>
                </div>
                {/* Under the name on a phone, in line with it. */}
                <div className="order-last w-full ps-13 sm:order-none sm:w-32 sm:ps-0">
                  {fixed ? (
                    <p className="text-sm text-muted-foreground sm:px-3">{person.role}</p>
                  ) : (
                    <NativeSelect
                      aria-label={`Role of ${person.name}`}
                      containerClassName="w-full"
                      value={person.role}
                      onChange={(event) => onRole(person.email, event.target.value as Role)}
                    >
                      {GIVEN_ROLES.map((role) => <option key={role}>{role}</option>)}
                    </NativeSelect>
                  )}
                </div>
                {fixed ? (
                  <span aria-hidden className="w-10" />
                ) : (
                  <DropdownMenu>
                    <DropdownMenuTrigger asChild>
                      <IconButton icon={<Icon name="more" />} label={`More actions for ${person.name}`} />
                    </DropdownMenuTrigger>
                    <DropdownMenuContent align="end">
                      {person.invited && (
                        <>
                          <DropdownMenuItem onSelect={() => setResent(person.email)}>Send invitation again</DropdownMenuItem>
                          <DropdownMenuSeparator />
                        </>
                      )}
                      <DropdownMenuItem onSelect={() => onRemove(person)}>{person.invited ? 'Cancel invitation' : 'Remove person'}</DropdownMenuItem>
                    </DropdownMenuContent>
                  </DropdownMenu>
                )}
              </li>
            )
          })}
        </ul>
      </Card>
      {people.length === 1 && (
        <EmptyState
          bordered
          icon={<Icon name="people" />}
          title="Nobody else is here yet"
          description="People you invite can see every project that is not private. You can change what they may do under Permissions."
          actions={<Button touchTarget onClick={onInvite}>Invite people</Button>}
        />
      )}
    </>
  )
}

function initials(name: string) {
  return name.split(' ').map((word) => word[0].toUpperCase()).slice(0, 2).join('')
}

const EMAIL = /^[^@\s]+@[^@\s]+\.[^@\s]+$/

function InviteDialog({ workspace, taken, onClose, onInvited }: { workspace: string; taken: string[]; onClose: () => void; onInvited: (people: Person[]) => void }) {
  const [typed, setTyped] = useState('')
  const [role, setRole] = useState<Role>('Member')
  const [problem, setProblem] = useState<string>()
  const { sending, failed, run } = useRequest()
  const input = useRef<HTMLInputElement>(null)

  function submit(event: FormEvent) {
    event.preventDefault()
    const emails = [...new Set(typed.toLowerCase().split(/[\s,;]+/).filter(Boolean))]
    const wrong = emails.find((email) => !EMAIL.test(email))
    const known = emails.find((email) => taken.includes(email))
    const found = !emails.length ? 'Enter at least one email address.' : wrong ? `${wrong} is not an email address.` : known ? `${known} is already here.` : undefined
    setProblem(found)
    if (found) return input.current?.focus()
    run(() => {
      onInvited(emails.map((email) => ({ name: email, email, role, invited: true })))
      onClose()
    })
  }

  return (
    <Dialog open onOpenChange={sending ? undefined : onClose}>
      <DialogOverlay />
      <DialogContent>
        <form noValidate onSubmit={submit} className="grid gap-5">
          <DialogHeader>
            <DialogTitle>Invite people to {workspace}</DialogTitle>
            <DialogDescription>They get an email with a link that works for 7 days.</DialogDescription>
          </DialogHeader>
          <Field label="Email addresses" hint="Put a comma between two addresses." error={problem}>
            <Input ref={input} type="text" inputMode="email" autoComplete="off" value={typed} onChange={(event) => setTyped(event.target.value)} />
          </Field>
          <Field label="Role" hint={role === 'Admin' ? 'Can change settings and members.' : 'Can work in projects, but not change settings.'}>
            <NativeSelect value={role} onChange={(event) => setRole(event.target.value as Role)}>
              {GIVEN_ROLES.map((each) => <option key={each}>{each}</option>)}
            </NativeSelect>
          </Field>
          {failed && <Offline>The invitations were not sent: you are offline.</Offline>}
          <DialogFooter>
            <Button variant="outline" touchTarget disabled={sending} onClick={onClose}>Cancel</Button>
            <Button type="submit" touchTarget loading={sending}>Invite people</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}

function QuestionDialog({ question, onClose }: { question: Question; onClose: () => void }) {
  const { title, text, action, cancel = 'Cancel', destructive, confirmWith, options, local, onConfirm } = question
  const [typed, setTyped] = useState('')
  const [chosen, setChosen] = useState('')
  const [incomplete, setIncomplete] = useState(false)
  const { sending, failed, run } = useRequest()
  const field = useRef<HTMLElement>(null)

  function submit(event: FormEvent) {
    event.preventDefault()
    const missing = (confirmWith && typed.trim() !== confirmWith) || (options && !chosen)
    setIncomplete(Boolean(missing))
    if (missing) return field.current?.focus()
    const confirm = () => {
      onConfirm(chosen)
      onClose()
    }
    if (local) confirm()
    else run(confirm)
  }

  return (
    <Dialog open onOpenChange={sending ? undefined : onClose}>
      <DialogOverlay />
      <DialogContent role="alertdialog">
        <form noValidate onSubmit={submit} className="grid gap-5">
          <DialogHeader>
            <DialogTitle>{title}</DialogTitle>
            <DialogDescription>{text}</DialogDescription>
          </DialogHeader>
          {options && (
            <Field label="New owner" error={incomplete && 'Choose who becomes the owner.'}>
              <NativeSelect ref={field as Ref<HTMLSelectElement>} value={chosen} onChange={(event) => setChosen(event.target.value)}>
                <option value="" disabled>Choose a person</option>
                {options.map(({ value, label }) => <option key={value} value={value}>{label}</option>)}
              </NativeSelect>
            </Field>
          )}
          {confirmWith && (
            <Field label={<>Type <strong className="select-all break-words">{confirmWith}</strong> to confirm</>} error={incomplete && `This has to be exactly ${confirmWith}.`}>
              <Input ref={field as Ref<HTMLInputElement>} autoComplete="off" autoCapitalize="off" spellCheck={false} value={typed} onChange={(event) => setTyped(event.target.value)} />
            </Field>
          )}
          {failed && <Offline>Nothing was changed: you are offline.</Offline>}
          <DialogFooter>
            <Button variant="outline" touchTarget disabled={sending} onClick={onClose}>{cancel}</Button>
            <Button type="submit" touchTarget variant={destructive ? 'destructive' : 'default'} loading={sending}>{action}</Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}

/** Sends, then does what follows. A failure stays in the dialog, with what was typed. */
function useRequest() {
  const [progress, setProgress] = useState<'idle' | 'sending' | 'failed'>('idle')
  async function run(then: () => void) {
    setProgress('sending')
    try {
      await send()
    } catch {
      return setProgress('failed')
    }
    then()
  }
  return { sending: progress === 'sending', failed: progress === 'failed', run }
}

function Offline({ children }: { children: ReactNode }) {
  return (
    <Callout variant="destructive" role="alert">
      <CalloutDescription>{children} Try again when you are back.</CalloutDescription>
    </Callout>
  )
}

const LOADING_ROWS = [0, 1, 2, 3]

function LoadingRows() {
  return (
    <div>
      <p role="status" className="sr-only">Loading your settings</p>
      <Skeleton width="8rem" height="1.25rem" className="mb-3" />
      <Card className="divide-y divide-border">
        {LOADING_ROWS.map((row) => (
          <div key={row} className="flex items-center justify-between gap-8 p-4">
            <div className="grid flex-1 gap-2">
              <Skeleton width="40%" height="0.875rem" />
              <Skeleton width="75%" height="0.875rem" />
            </div>
            <Skeleton width="6rem" height="2.25rem" />
          </div>
        ))}
      </Card>
    </div>
  )
}

const ICONS = {
  back: 'm15 18-6-6 6-6',
  next: 'm9 18 6-6-6-6',
  check: 'M20 6 9 17l-5-5',
  more: 'M5 12h.01M12 12h.01M19 12h.01',
  warning: 'M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z',
  person: 'M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z',
  people: 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75',
  sliders: 'M4 6h10M18 6h2M4 12h2M10 12h10M4 18h8M16 18h4M16 4v4M8 10v4M14 16v4',
  bell: 'M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.94 1.94 0 0 0 3.4 0',
  building: 'M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18ZM10 22v-4h4v4M10 6h.01M14 6h.01M10 10h.01M14 10h.01M10 14h.01M14 14h.01',
  shield: 'M20 13c0 5-3.5 7.5-8 9-4.5-1.5-8-4-8-9V5l8-3 8 3ZM9 12l2 2 4-4',
}

type IconName = keyof typeof ICONS

/** Arrows turn round where the text runs from right to left. */
const TURNS: IconName[] = ['back', 'next']

function Icon({ name, className = '' }: { name: IconName; className?: string }) {
  return (
    <svg
      aria-hidden
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={name === 'more' ? 3 : 2}
      strokeLinecap="round"
      strokeLinejoin="round"
      className={`size-4 shrink-0 ${TURNS.includes(name) ? 'rtl:rotate-180' : ''} ${className}`}
    >
      <path d={ICONS[name]} />
    </svg>
  )
}
