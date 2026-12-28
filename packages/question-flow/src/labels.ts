/** Every word the flow says, for translation. `{limit}`, `{current}`, `{total}` and `{name}` are filled in. */
export interface QuestionFlowLabels {
  start: string
  continue: string
  submit: string
  back: string
  close: string
  retry: string
  yes: string
  no: string
  other: string
  otherPlaceholder: string
  optional: string
  progress: string
  search: string
  loading: string
  noOptions: string
  optionsFailed: string
  loadingFlow: string
  flowFailed: string
  submitting: string
  submitFailed: string
  saveFailed: string
  checkFailed: string
  uploading: string
  uploadFailed: string
  file: string
  done: string
  hintEnter: string
  required: string
  invalid: string
  email: string
  number: string
  date: string
  min: string
  max: string
  minChoices: string
  maxChoices: string
  minDate: string
  maxDate: string
  minLength: string
  maxLength: string
  pattern: string
  option: string
  maxFiles: string
}

export const DEFAULT_QUESTION_FLOW_LABELS: QuestionFlowLabels = {
  start: 'Start',
  continue: 'Continue',
  submit: 'Submit',
  back: 'Back',
  close: 'Close',
  retry: 'Try again',
  yes: 'Yes',
  no: 'No',
  other: 'Other',
  otherPlaceholder: 'Write your answer',
  optional: 'Optional',
  progress: 'Question {current} of {total}',
  search: 'Search',
  loading: 'Loading the choices',
  noOptions: 'Nothing found.',
  optionsFailed: 'The choices could not be loaded.',
  loadingFlow: 'Loading the questions',
  flowFailed: 'The questions could not be loaded.',
  submitting: 'Sending',
  submitFailed: 'Your answers could not be sent. They are all still here.',
  saveFailed: 'Your progress is not saved yet.',
  checkFailed: 'The answer could not be checked. Try again.',
  uploading: 'Wait for the upload to finish.',
  uploadFailed: 'The upload failed.',
  file: 'File {current}',
  done: 'Thank you. Your answers are sent.',
  hintEnter: 'Press Enter to continue',
  required: 'Answer this question to continue.',
  invalid: 'This answer is not valid.',
  email: 'Enter an email address, such as name@example.com.',
  number: 'Enter a number.',
  date: 'Enter a date.',
  min: 'Enter {limit} or more.',
  max: 'Enter {limit} or less.',
  minChoices: 'Choose at least {limit}.',
  maxChoices: 'Choose {limit} at most.',
  minDate: 'Enter {limit} or later.',
  maxDate: 'Enter {limit} or earlier.',
  minLength: 'Write at least {limit} characters.',
  maxLength: 'Write {limit} characters at most.',
  pattern: 'This is not in the right form.',
  option: 'Choose one of the choices.',
  maxFiles: 'Add {limit} files at most.',
}

/** A label with its `{words}` filled in. */
export function fillLabel(label: string, words: Record<string, string | number>): string {
  return label.replace(/\{(\w+)\}/g, (all, name: string) => (name in words ? String(words[name]) : all))
}
