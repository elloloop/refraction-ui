import * as React from 'react'
import { RefractionComposer } from '@refraction-ui/react-composer'
import type { ComposerAPI, ComposerTrigger } from '@refraction-ui/react-composer'
import type { Examples } from '../main'

const people = [
  { id: 'ada', display: 'Ada Lovelace', subtitle: 'ada' },
  { id: 'grace', display: 'Grace Hopper', subtitle: 'grace' },
  { id: 'alan', display: 'Alan Turing', subtitle: 'alan' },
]
const commands = [
  { id: 'summarise', display: 'summarise', subtitle: 'Say it in short' },
  { id: 'fix', display: 'fix', subtitle: 'Correct the words' },
]
const find = <T extends { display: string }>(list: T[], query: string) =>
  list.filter((item) => item.display.toLowerCase().includes(query.toLowerCase()))

const triggers: ComposerTrigger[] = [
  { id: 'mention', symbol: '@', resolve: (query) => find(people, query) },
  { id: 'slash', symbol: '/', scope: 'startOfMessage', resolve: (query) => find(commands, query) },
]

const log = Array.from({ length: 12 }, (_, i) => `line ${i + 1}`).join('\n')
const agent = {
  prefixModes: [{ id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command' }],
  history: [
    { text: 'Explain the failing test' },
    { text: 'git status', prefixMode: 'shell' },
    { text: 'Fix the login page' },
  ],
  collapsePastes: true,
  placeholder: 'Ask for a change',
}

function Column({ children }: { children: React.ReactNode }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div>
}

function WithApi({ run, ...props }: { run: (api: ComposerAPI) => void } & React.ComponentProps<typeof RefractionComposer>) {
  const api = React.useRef<ComposerAPI>(null)
  React.useEffect(() => {
    if (api.current) run(api.current)
  }, [])
  return <RefractionComposer apiRef={api} {...props} />
}

const examples: Examples = {
  states: () => (
    <Column>
      <RefractionComposer placeholder="Write a message" />
      <RefractionComposer defaultValue="The draft is ready." />
      <RefractionComposer disabled placeholder="Write a message" disabledPlaceholder="You cannot write here" />
      <RefractionComposer readOnly defaultValue="This one can only be read." />
    </Column>
  ),
  surfaces: () => (
    <Column>
      <RefractionComposer surface="outlined" placeholder="Outlined" />
      <RefractionComposer surface="filled" placeholder="Filled" />
    </Column>
  ),
  long: () => (
    <Column>
      <RefractionComposer defaultValue={'One\nTwo\nThree\nFour\nFive\nSix\nSeven\nEight'} />
      <RefractionComposer maxLength={60} defaultValue="This message is close to the limit of sixty." />
      <RefractionComposer maxLength={24} defaultValue="Exactly at the limit now" />
    </Column>
  ),
  attachments: () => (
    <RefractionComposer
      defaultValue="Here are the files."
      initialAttachments={[
        { kind: 'file', name: 'figures.pdf', status: 'ready' },
        { kind: 'image', name: 'a-very-long-name-of-a-picture-of-the-engine.png', status: 'uploading', progress: 0.4 },
        { kind: 'audio', name: 'notes.m4a', status: 'error', errorMessage: 'Too large' },
        { kind: 'video', name: 'demo.mp4' },
      ]}
    />
  ),
  banners: () => (
    <Column>
      <WithApi run={(api) => api.beginEdit({ value: 'The old words.', messageId: 'm1' })} />
      <WithApi run={(api) => api.setError('The message was not sent.')} onRetry={() => {}} defaultValue="Hello" />
      <RefractionComposer busy placeholder="Answering" />
    </Column>
  ),
  menu: () => (
    <div style={{ paddingTop: 280 }}>
      <RefractionComposer triggers={triggers} placeholder="Type @ or /" />
    </div>
  ),
  panel: () => (
    <RefractionComposer
      defaultAccessoryPanelOpen
      accessoryPanel={<div style={{ height: 80, padding: 16 }}>Emoji go here</div>}
    />
  ),
  agent: () => (
    <div style={{ paddingTop: 280 }}>
      <Column>
        <WithApi {...agent} run={(api) => api.openHistorySearch()} />
        <WithApi {...agent} defaultValue="npm test" run={(api) => api.setPrefixMode('shell')} />
        <WithApi {...agent} run={(api) => api.pasteText(log)} />
      </Column>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <Column>
        <RefractionComposer dir="rtl" placeholder="اكتب رسالة" />
        <RefractionComposer dir="rtl" defaultValue="المسودة جاهزة." />
      </Column>
    </div>
  ),
}

export default examples
