import { QuestionFlow } from '@refraction-ui/react-question-flow'
import { SURVEY } from './definitions'

/** What the components page shows for QuestionFlow. */
export default function Preview() {
  return (
    <div className="w-full max-w-72 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground">
      <QuestionFlow definition={SURVEY} defaultCurrentId="role" defaultAnswers={{ name: 'Sam' }} shortcuts={false} />
    </div>
  )
}
