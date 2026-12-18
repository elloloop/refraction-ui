import { SnackbarExamples } from './examples'

const meta = { title: 'Feedback/Snackbar' }
export default meta

export const WithAnAction = { render: () => <SnackbarExamples section="action" /> }
export const MessageOnly = { render: () => <SnackbarExamples section="plain" /> }
