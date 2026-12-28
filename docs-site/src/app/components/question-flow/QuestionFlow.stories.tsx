import type * as React from 'react'
import { QuestionFlow } from '@refraction-ui/react-question-flow'
import { QuestionFlowExamples } from './examples'
import { APPLICATION, SURVEY } from './definitions'

const meta = { title: 'Forms/QuestionFlow' }
export default meta

export const OneAtATime = { render: () => <QuestionFlowExamples section="one-at-a-time" /> }
export const Page = { render: () => <QuestionFlowExamples section="page" /> }
export const FullScreen = {
  render: () => <QuestionFlow fullScreen definition={SURVEY} logo={<strong>Survey</strong>} onClose={() => {}} />,
}
export const MockedBackend = { render: () => <QuestionFlowExamples section="backend" /> }

const answers = { name: 'Sam', role: 'build', tools: ['editor', 'terminal'], news: true, score: 4 }
const at = (id: string, extra?: Partial<React.ComponentProps<typeof QuestionFlow>>) => (
  <QuestionFlow definition={SURVEY} defaultAnswers={answers} defaultCurrentId={id} {...extra} />
)

/** Every kind of question as the current one, the welcome, both alignments and a narrow place. */
export const Everything = {
  render: () => (
    <div className="space-y-12">
      <QuestionFlow definition={SURVEY} />
      {['name', 'role', 'tools', 'news', 'email', 'score', 'notes'].map((id) => (
        <div key={id}>{at(id)}</div>
      ))}
      {at('role', { align: 'center', progress: 'count' })}
      <div className="max-w-64">{at('tools')}</div>
      <QuestionFlow definition={APPLICATION} mode="page" />
      <QuestionFlow loadError onRetryLoad={() => {}} />
    </div>
  ),
}
