export {
  createDiffViewer,
  diffFileStatusLabels,
  diffFileStatusPaths,
  type DiffViewerProps,
  type DiffViewerAPI,
  type DiffViewerState,
  type DiffViewerTheme,
  type DiffViewMode,
  type DiffFile,
  type DiffFileStatus,
} from './diff-viewer.js'

export {
  diffViewerTokens,
  diffViewerVariants,
  sidebarVariants,
  sidebarItemVariants,
  tabBarVariants,
  tabVariants,
  statusBarVariants,
  sidebarHeadingStyles,
  sidebarItemFolderStyles,
  fileStatusVariants,
  addedCountStyles,
  deletedCountStyles,
  editorLoadingStyles,
  diffSideHeadingStyles,
  diffLineVariants,
  diffGutterVariants,
} from './diff-viewer.styles.js'

export {
  computeDiffLines,
  pairDiffLines,
  type DiffLine,
  type DiffLineType,
  type DiffRow,
} from './diff-lines.js'
