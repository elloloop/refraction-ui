export {
  InlineEditor,
  type InlineEditorProps,
} from './InlineEditor.js'

// Re-export headless types for convenience
export {
  type InlineEditorProps as CoreInlineEditorProps,
  type InlineEditorAPI,
  type InlineEditorLabels,
  type InlineEditorState,
  type ToolbarAction,
  INLINE_EDITOR_DEFAULT_LABELS,
  inlineEditorTokens,
  editorVariants,
  toolbarVariants,
  previewVariants,
  editorButtonVariants,
} from '@refraction-ui/inline-editor'
