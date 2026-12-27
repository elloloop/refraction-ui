import type { QuestionFlowDefinition } from '@refraction-ui/react-question-flow'

/** A sign-up survey that branches on the role. It is plain JSON. */
export const SURVEY: QuestionFlowDefinition = {
  version: 1,
  id: 'sign-up-survey',
  revision: '1',
  welcome: {
    title: 'Tell us how you work',
    description: 'A few short questions. It takes about a minute.',
    buttonLabel: 'Start',
  },
  questions: [
    { id: 'name', type: 'short-text', title: 'What should we call you?', required: true, placeholder: 'Your name' },
    {
      id: 'role',
      type: 'single-choice',
      title: 'What do you do, {{name|friend}}?',
      required: true,
      options: [
        { value: 'build', label: 'I build software' },
        { value: 'design', label: 'I design it' },
        { value: 'run', label: 'I run a team' },
      ],
    },
    {
      id: 'tools',
      type: 'multiple-choice',
      title: 'Which tools do you use every day?',
      description: 'Choose all that fit.',
      showWhen: { question: 'role', is: 'equals', value: 'build' },
      allowOther: true,
      options: [
        { value: 'editor', label: 'A code editor' },
        { value: 'terminal', label: 'A terminal' },
        { value: 'tracker', label: 'An issue tracker' },
      ],
    },
    {
      id: 'team',
      type: 'number',
      title: 'How many people are on your team?',
      showWhen: { question: 'role', is: 'equals', value: 'run' },
      min: 1,
    },
    { id: 'news', type: 'yes-no', title: 'May we write to you when something changes?', required: true },
    {
      id: 'email',
      type: 'email',
      title: 'Where should we write?',
      required: true,
      showWhen: { question: 'news', is: 'equals', value: true },
      placeholder: 'name@example.com',
    },
    { id: 'score', type: 'rating', title: 'How easy was signing up?', minLabel: 'Hard', maxLabel: 'Easy' },
    { id: 'notes', type: 'long-text', title: 'Anything we should know?' },
  ],
  endings: [
    {
      id: 'team',
      title: 'Thank you, {{name}}',
      description: 'We will send notes on setting up a team.',
      when: { question: 'role', is: 'equals', value: 'run' },
    },
    { id: 'done', title: 'Thank you, {{name}}', description: 'Your answers are sent.' },
  ],
}

/** One question of each kind that asks the app for something. */
export const APPLICATION: QuestionFlowDefinition = {
  version: 1,
  id: 'application',
  revision: '4',
  questions: [
    {
      id: 'handle',
      type: 'short-text',
      title: 'Choose a handle',
      description: 'The handle “admin” is taken.',
      required: true,
      checkKey: 'handle',
      pattern: '[a-z0-9-]+',
      patternMessage: 'Use small letters, digits and hyphens.',
    },
    { id: 'city', type: 'single-choice', title: 'Where do you live?', optionsKey: 'cities', required: true },
    { id: 'start', type: 'date', title: 'When can you start?' },
    { id: 'cv', type: 'file', title: 'Add your CV', accept: '.pdf,.txt', maxSizeBytes: 2000000 },
  ],
}
