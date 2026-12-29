import { QuestionFlow } from '@refraction-ui/react-question-flow'
import type { QuestionFlowDefinition } from '@refraction-ui/question-flow'
import type { Examples } from '../main'

const welcome: QuestionFlowDefinition = {
  version: 1,
  id: 'welcome',
  welcome: { title: 'Tell us about your garden', description: 'Three short questions, about a minute.' },
  questions: [{ id: 'name', type: 'short-text', title: 'What is your name?' }],
}

const text: QuestionFlowDefinition = {
  version: 1,
  id: 'text',
  questions: [
    { id: 'name', type: 'short-text', title: 'What is your name?', description: 'As you want us to say it.', required: true, placeholder: 'Ada Lovelace' },
    { id: 'more', type: 'long-text', title: 'What do you want to grow?' },
  ],
}

const choice: QuestionFlowDefinition = {
  version: 1,
  id: 'choice',
  questions: [
    { id: 'intro', type: 'statement', title: 'Before we start', description: 'Nothing is kept until you send it.' },
    {
      id: 'light',
      type: 'single-choice',
      title: 'How much sun does the spot get over a long summer day?',
      required: true,
      options: [
        { value: 'full', label: 'Full sun', description: 'Six hours or more' },
        { value: 'part', label: 'Part sun' },
        { value: 'shade', label: 'Shade' },
      ],
    },
    { id: 'end', type: 'short-text', title: 'Anything else?' },
  ],
}

const many: QuestionFlowDefinition = {
  version: 1,
  id: 'many',
  questions: [
    {
      id: 'grow',
      type: 'multiple-choice',
      title: 'What will you grow?',
      description: 'Choose any.',
      allowOther: true,
      options: [
        { value: 'herbs', label: 'Herbs' },
        { value: 'fruit', label: 'Fruit' },
      ],
    },
  ],
}

const yesNo: QuestionFlowDefinition = {
  version: 1,
  id: 'yes-no',
  questions: [{ id: 'water', type: 'yes-no', title: 'Is there a tap nearby?' }],
}

const rating: QuestionFlowDefinition = {
  version: 1,
  id: 'rating',
  questions: [{ id: 'sure', type: 'rating', title: 'How sure are you?', minLabel: 'Not at all', maxLabel: 'Very' }],
}

const page: QuestionFlowDefinition = {
  version: 1,
  id: 'page',
  questions: [
    { id: 'email', type: 'email', title: 'Your email', required: true, placeholder: 'name@example.com' },
    { id: 'plants', type: 'number', title: 'How many plants?' },
    { id: 'soil', type: 'single-choice', title: 'Soil', settings: { display: 'dropdown' }, placeholder: 'Choose one', options: [{ value: 'clay', label: 'Clay' }, { value: 'sand', label: 'Sand' }] },
    { id: 'from', type: 'date', title: 'Start date', placeholder: 'YYYY-MM-DD' },
  ],
}

const file: QuestionFlowDefinition = {
  version: 1,
  id: 'file',
  questions: [{ id: 'photo', type: 'file', title: 'Add a photo of the spot', accept: 'image/*', maxSizeBytes: 2000000 }],
}

const box = (flow: React.ReactNode) => <div style={{ width: '100%' }}>{flow}</div>

const examples: Examples = {
  welcome: () => box(<QuestionFlow definition={welcome} />),
  text: () => box(<QuestionFlow definition={text} />),
  choice: () => box(<QuestionFlow definition={choice} defaultCurrentId="light" autoAdvance={false} />),
  many: () => box(<QuestionFlow definition={many} />),
  'yes-no': () => box(<QuestionFlow definition={yesNo} />),
  rating: () => box(<QuestionFlow definition={rating} progress="count" />),
  page: () => box(<QuestionFlow definition={page} mode="page" />),
  file: () => box(<QuestionFlow definition={file} uploadFile={async () => 'x'} />),
  loading: () => box(<QuestionFlow loading />),
  failed: () => box(<QuestionFlow loadError onRetryLoad={() => {}} />),
  full: () => <QuestionFlow definition={choice} defaultCurrentId="light" autoAdvance={false} fullScreen onClose={() => {}} />,
  rtl: () => (
    <div dir="rtl" style={{ width: '100%' }}>
      <QuestionFlow definition={choice} defaultCurrentId="light" autoAdvance={false} />
    </div>
  ),
}

export default examples
