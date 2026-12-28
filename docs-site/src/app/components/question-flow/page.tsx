import Link from 'next/link'
import { QuestionFlowExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const flowProps = [
  { name: 'definition', type: 'QuestionFlowDefinition', description: 'The questions, as plain JSON. It may arrive late.' },
  { name: 'loading', type: 'boolean', description: 'Set while the definition is on its way.' },
  { name: 'loadError', type: 'boolean', description: 'Set when the definition could not be loaded.' },
  { name: 'onRetryLoad', type: '() => void', description: 'Shows a Try again button after a failed load.' },
  { name: 'mode', type: "'one-at-a-time' | 'page'", default: "'one-at-a-time'", description: 'One question per step, or every question that applies on one form page with one submit.' },
  { name: 'fullScreen', type: 'boolean', default: 'false', description: 'Fills the screen: progress at the top, the question in the middle, and the buttons always in reach, above an on-screen keyboard too.' },
  { name: 'logo', type: 'ReactNode', description: 'In full screen, at the start of the top.' },
  { name: 'onClose', type: '() => void', description: 'In full screen, shows a close button that calls this.' },
  { name: 'answers', type: 'Answers', description: 'The answers by question id, when you keep them.' },
  { name: 'defaultAnswers', type: 'Answers', description: 'The answers to start from, to resume.' },
  { name: 'onAnswersChange', type: '(answers) => void', description: 'Called on every change.' },
  { name: 'currentId', type: 'string', description: 'The question on screen, when you keep it.' },
  { name: 'defaultCurrentId', type: 'string', description: 'The question to start at. It skips the welcome.' },
  { name: 'onCurrentIdChange', type: '(id) => void', description: 'Called when the question changes.' },
  { name: 'responseId', type: 'string', description: 'The id of this response. Made once per flow when not given.' },
  { name: 'loadOptions', type: '(key, { query, answers, signal }) => Promise<QuestionOption[]>', description: 'Options of a question with `optionsKey`, with a search box. Stale results are dropped.' },
  { name: 'checkAnswer', type: '(key, value, { answers, signal }) => Promise<string | null>', description: 'Runs on Continue for a question with `checkKey`. Return null, or what is wrong.' },
  { name: 'saveProgress', type: '(draft, { signal }) => Promise<unknown>', description: 'Called a moment after a change, one call at a time. A failure shows a quiet notice.' },
  { name: 'uploadFile', type: '(file, { onProgress, signal }) => Promise<JsonValue>', description: 'What it returns is the answer. File contents are never in the answers.' },
  { name: 'onSubmit', type: '(result, { signal }) => Promise<unknown>', description: 'Awaited. When it fails, every answer stays and the button says Try again.' },
  { name: 'progress', type: "'bar' | 'count' | 'none'", default: "'bar'", description: 'How far along a person is.' },
  { name: 'motion', type: "'slide' | 'fade' | 'none'", default: "'slide'", description: 'Between steps. None when the person asks for less motion.' },
  { name: 'align', type: "'start' | 'center'", default: "'start'", description: 'Where the words and buttons stand.' },
  { name: 'autoAdvance', type: 'boolean', default: 'true', description: 'Continues when one choice, yes or no, or a rating is chosen by key or pointer. Never on arrow keys.' },
  { name: 'shortcuts', type: 'boolean', default: 'true', description: 'Letters, Y and N, digits and Alt with the arrows. Turn off where they get in the way of a screen reader.' },
  { name: 'labels', type: 'Partial<QuestionFlowLabels>', description: 'Every word the flow says, for translation.' },
  { name: 'questionTypes', type: 'Record<string, (context) => ReactNode>', description: 'Draws the types of your own that a definition names.' },
  { name: 'renderQuestion', type: '(context, field) => ReactNode', description: 'Draws around or in place of any field.' },
  { name: 'slots', type: 'QuestionFlowSlots', description: 'Your own welcome, header, footer, ending, loading and load error.' },
  { name: 'classNames', type: 'QuestionFlowClassNames', description: 'Classes for welcome, header, question, footer and ending.' },
]

const usage = `import { QuestionFlow } from '@refraction-ui/react'

<QuestionFlow
  definition={definition}
  saveProgress={(draft) => api.put('/drafts/' + draft.responseId, draft)}
  onSubmit={(result) => api.put('/responses/' + result.responseId, result)}
/>`

const fullScreen = `<QuestionFlow
  fullScreen
  definition={definition}
  logo={<Logo />}
  onClose={() => router.push('/')}
/>`

const stored = `{
  "definitionId": "sign-up-survey",
  "definitionRevision": "1",
  "responseId": "9f2c…",
  "answers": [{ "questionId": "role", "type": "single-choice", "value": "build" }],
  "endingId": "done"
}`

const server = `import { validateDefinition, validateResponse, toAnswers } from '@refraction-ui/react'

validateDefinition(json) // every problem, with its path
const { valid, problems, answers } = validateResponse(definition, toAnswers(result.answers))`

export default function QuestionFlowPage() {
  return (
    <div className="space-y-10">
      <header className="space-y-2">
        <h1 className="text-3xl font-bold">Question flow</h1>
        <p className="text-muted-foreground">
          A form described by JSON that asks one question at a time, or all of them on a page. It branches on the
          answers, works from the keyboard, and your app stores everything.
        </p>
      </header>
      <InstallCommand packageName="@refraction-ui/react" />
      <CodeBlock code={usage} language="tsx" />
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">One question at a time</h2>
        <p className="text-sm text-muted-foreground">
          A sign-up survey. The role and the answer about mail decide which questions follow.
        </p>
        <QuestionFlowExamples section="one-at-a-time" />
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">On one page</h2>
        <p className="text-sm text-muted-foreground">The same definition with <code>mode=&quot;page&quot;</code>.</p>
        <QuestionFlowExamples section="page" />
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">Over the whole screen</h2>
        <p className="text-sm text-muted-foreground">
          With <code>fullScreen</code> only the question scrolls, and the buttons stay in reach. Give it a page of its
          own. <code>--rfr-question-flow-bg</code> sets what is behind it: a colour, a gradient or a picture.
        </p>
        <CodeBlock code={fullScreen} language="tsx" />
        <Link href="/components/question-flow/full-screen" className="text-sm underline underline-offset-4">
          Open the survey over the whole screen
        </Link>
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">With a backend</h2>
        <p className="text-sm text-muted-foreground">
          The definition and the draft are loaded, a handle is checked, cities are searched, a file is uploaded and
          each change is saved. The first submit fails on purpose. Leave and come back to resume.
        </p>
        <QuestionFlowExamples section="backend" />
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">What is stored</h2>
        <p className="text-sm text-muted-foreground">
          <code>onSubmit</code> and <code>saveProgress</code> get plain JSON. The <code>responseId</code> is the same
          for every draft and retry, so store each response once under it. A draft has <code>currentId</code> in
          place of <code>endingId</code>. A server checks a response again with the same functions, with no DOM.
        </p>
        <CodeBlock code={stored} language="json" />
        <CodeBlock code={server} language="ts" />
        <p className="text-sm text-muted-foreground">
          <code>validateResponse</code> cannot know the options of a question with <code>optionsKey</code>, so your
          backend must check that value itself. A <code>pattern</code> is a regular expression that runs as written,
          and it comes from whoever writes the definition: let only people you trust write definitions.
        </p>
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">Keyboard</h2>
        <p className="text-sm text-muted-foreground">
          Enter continues; in long text it is Ctrl or ⌘ with Enter. Letters choose, Y and N answer yes or no, digits
          rate, and Alt with the up or down arrow goes back or on. No key is taken while a person types, or when
          focus is outside the flow.
        </p>
      </section>
      <section className="space-y-3">
        <h2 className="text-xl font-semibold">Props</h2>
        <PropsTable props={flowProps} />
      </section>
    </div>
  )
}
