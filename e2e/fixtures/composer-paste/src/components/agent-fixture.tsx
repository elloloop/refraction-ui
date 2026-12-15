import * as React from 'react'
import { createRoot } from 'react-dom/client'
import { RefractionComposer, type ComposerSubmission, type ComposerTrigger } from '../../../../../packages/react-composer/src/index.js'

// A coding agent's prompt box, transport-free: Send only records the submission.
const commands = [
  { id: 'review', display: 'review', subtitle: 'Review a pull request', hint: '<pull request>' },
  { id: 'compact', display: 'compact', subtitle: 'Summarize the conversation so far', hint: '[instructions]' },
]
const files = ['src/app.tsx', 'src/app.test.tsx', 'package.json']
const triggers: ComposerTrigger[] = [
  { id: 'command', symbol: '/', scope: 'startOfMessage', resolve: q => commands.filter(c => c.display.startsWith(q)) },
  { id: 'file', symbol: '@', maxQueryLength: 200, resolve: q => files.filter(f => f.includes(q)).map(f => ({ id: f, display: f })) },
]

export function mountAgentFixture() {
  const sent: ComposerSubmission[] = []
  const show = () => { document.getElementById('results')!.textContent = JSON.stringify(sent.map(s => ({ text: s.plainText, mode: s.prefixMode ?? null })), null, 2) }
  createRoot(document.getElementById('agent-root')!).render(
    <RefractionComposer
      placeholder="Ask Claude to do something in this folder"
      triggers={triggers}
      prefixModes={[{ id: 'shell', symbol: '!', label: 'Shell command', placeholder: 'Run a command in this folder' }]}
      history={[{ text: 'Run the tests and fix what fails' }, { text: 'git status', prefixMode: 'shell' }]}
      collapsePastes
      minLines={2}
      onSubmit={submission => { sent.push(submission); show() }}
    />,
  )
}
