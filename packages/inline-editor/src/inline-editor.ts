export interface InlineEditorProps {
  /** Current value */
  value: string
  /** Callback when saving */
  onSave?: (value: string) => void
  /** Callback when cancelling */
  onCancel?: () => void
  /** The words, in English unless told otherwise. */
  labels?: Partial<InlineEditorLabels>
}

/** The words of an inline editor. */
export interface InlineEditorLabels {
  /** What a press on the text does, for a screen reader. */
  edit: string
  /** The name of the toolbar. */
  toolbar: string
  /** The buttons of the toolbar, also as their tooltips. */
  bold: string
  heading: string
  list: string
  link: string
  /** The name of the field. */
  text: string
  /** The name of the preview. */
  preview: string
  cancel: string
  save: string
}

/** The words in English. */
export const INLINE_EDITOR_DEFAULT_LABELS: InlineEditorLabels = {
  edit: 'Click to edit',
  toolbar: 'Formatting toolbar',
  bold: 'bold',
  heading: 'heading',
  list: 'list',
  link: 'link',
  text: 'Editor content',
  preview: 'Preview',
  cancel: 'Cancel',
  save: 'Save',
}

export interface ToolbarAction {
  name: string
  syntax: string
  /** What the button is called. */
  label: string
}

export interface InlineEditorState {
  isEditing: boolean
  value: string
  preview: string
}

export interface InlineEditorAPI {
  /** Current editor state */
  state: InlineEditorState
  /** Enter editing mode */
  startEditing(): void
  /** Cancel editing, revert to original value */
  cancel(): void
  /** Save the current value */
  save(): void
  /** Update the editing value */
  updateValue(value: string): void
  /** Insert syntax at cursor position */
  insertAtCursor(syntax: string): void
  /** The words of the editor, those left out in English. */
  labels: InlineEditorLabels
  /** Available toolbar actions */
  toolbarActions: ToolbarAction[]
}

export function createInlineEditor(props: InlineEditorProps): InlineEditorAPI {
  const { value: initialValue, onSave, onCancel } = props
  const labels = { ...INLINE_EDITOR_DEFAULT_LABELS, ...props.labels }

  let isEditing = false
  let currentValue = initialValue

  const toolbarActions: ToolbarAction[] = [
    { name: 'bold', syntax: '**', label: labels.bold },
    { name: 'heading', syntax: '# ', label: labels.heading },
    { name: 'list', syntax: '- ', label: labels.list },
    { name: 'link', syntax: '[text](url)', label: labels.link },
  ]

  function startEditing(): void {
    isEditing = true
    currentValue = initialValue
  }

  function cancel(): void {
    isEditing = false
    currentValue = initialValue
    onCancel?.()
  }

  function save(): void {
    isEditing = false
    onSave?.(currentValue)
  }

  function updateValue(value: string): void {
    currentValue = value
  }

  function insertAtCursor(syntax: string): void {
    currentValue = currentValue + syntax
  }

  return {
    get state(): InlineEditorState {
      return {
        get isEditing() {
          return isEditing
        },
        get value() {
          return currentValue
        },
        get preview() {
          return currentValue
        },
      }
    },
    startEditing,
    cancel,
    save,
    updateValue,
    insertAtCursor,
    labels,
    toolbarActions,
  }
}
