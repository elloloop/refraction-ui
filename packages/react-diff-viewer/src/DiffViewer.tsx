import * as React from 'react'
import type { Monaco } from '@monaco-editor/react'
import {
  createDiffViewer,
  diffFileStatusLabels,
  diffFileStatusPaths,
  diffViewerVariants,
  sidebarVariants,
  sidebarHeadingStyles,
  sidebarItemVariants,
  sidebarItemFolderStyles,
  tabBarVariants,
  tabVariants,
  statusBarVariants,
  fileStatusVariants,
  addedCountStyles,
  deletedCountStyles,
  editorLoadingStyles,
  type DiffFile,
  type DiffFileStatus,
  type DiffViewerTheme,
  type DiffViewMode,
} from '@refraction-ui/diff-viewer'
import { cn } from '@refraction-ui/shared'
import { defineEditorTheme, useEditorLook } from './editor-look.js'

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export interface DiffViewerProps {
  /** Files in this diff */
  files?: DiffFile[]
  /** The text before the change. Without it, the active file's own. */
  original?: string
  /** The text after the change. Without it, the active file's own. */
  modified?: string
  /** Language for syntax highlighting (auto-detected from file if omitted) */
  language?: string
  /** Name of a Monaco theme for the code. Without it the code takes the colours of the viewer. */
  monacoTheme?: string
  /**
   * `light`, the default, draws in the palette of the page, light or dark; `dark` always in the dark palette of the theme.
   * Monaco has one theme for all the editors of a page, so viewers that are shown together need the same one.
   */
  theme?: DiffViewerTheme
  /** Two columns, or one; the key `v` changes it. Where the code has less than 560px it is one. */
  viewMode?: DiffViewMode
  /** Whether to show the file sidebar */
  showSidebar?: boolean
  /** Whether to show the tab bar */
  showTabs?: boolean
  /** Whether to show the status bar. It is left out while there is nothing to say in it. */
  showStatusBar?: boolean
  /** Sidebar width in pixels */
  sidebarWidth?: number
  /** Active file index */
  activeFileIndex?: number
  /** Called when the active file changes */
  onFileSelect?: (index: number) => void
  /** Called when view mode changes */
  onViewModeChange?: (mode: DiffViewMode) => void
  /** Title shown in the status bar */
  statusBarTitle?: string
  /** Status text shown in the status bar */
  statusBarStatus?: string
  /** Additional class name */
  className?: string
  /** Monaco DiffEditor options override */
  editorOptions?: Record<string, unknown>
}

// ---------------------------------------------------------------------------
// Lazy Monaco import
// ---------------------------------------------------------------------------

const MonacoDiffEditor = React.lazy(() =>
  import('@monaco-editor/react').then((m) => ({ default: m.DiffEditor })),
)

// ---------------------------------------------------------------------------
// Parts
// ---------------------------------------------------------------------------

function FileStatus({ status }: { status: DiffFileStatus }) {
  return (
    <svg
      viewBox="0 0 16 16"
      role="img"
      aria-label={diffFileStatusLabels[status]}
      className={fileStatusVariants({ status })}
      fill="none"
      stroke="currentColor"
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d={diffFileStatusPaths[status]} />
    </svg>
  )
}

const NO_FILES: DiffFile[] = []

const editorLoading = (
  <div role="status" className={editorLoadingStyles}>
    Loading editor...
  </div>
)

// ---------------------------------------------------------------------------
// Component
// ---------------------------------------------------------------------------

export const DiffViewer = React.forwardRef<HTMLDivElement, DiffViewerProps>(
  function DiffViewer(
    {
      files = NO_FILES,
      original,
      modified,
      language,
      monacoTheme,
      theme = 'light',
      viewMode: controlledViewMode = 'side-by-side',
      showSidebar = true,
      showTabs = true,
      showStatusBar = true,
      sidebarWidth = 220,
      activeFileIndex: controlledIndex = 0,
      onFileSelect,
      onViewModeChange,
      statusBarTitle,
      statusBarStatus,
      className,
      editorOptions,
    },
    ref,
  ) {
    const [activeIdx, setActiveIdx] = React.useState(controlledIndex)
    const [sidebarOpen, setSidebarOpen] = React.useState(showSidebar)
    const [viewMode, setViewMode] = React.useState<DiffViewMode>(controlledViewMode)

    // Sync controlled props
    React.useEffect(() => setActiveIdx(controlledIndex), [controlledIndex])
    React.useEffect(() => setSidebarOpen(showSidebar), [showSidebar])
    React.useEffect(() => setViewMode(controlledViewMode), [controlledViewMode])

    const rootRef = React.useRef<HTMLDivElement>(null)
    React.useImperativeHandle(ref, () => rootRef.current as HTMLDivElement)

    const monacoRef = React.useRef<Monaco | null>(null)
    const look = useEditorLook(rootRef)
    const editorTheme = `refraction-diff-viewer-${theme}`
    React.useEffect(() => {
      if (look && monacoRef.current) defineEditorTheme(monacoRef.current, editorTheme, look)
    }, [look, editorTheme])

    const api = React.useMemo(
      () =>
        createDiffViewer({
          files,
          activeFileIndex: activeIdx,
          viewMode,
          theme,
          language,
          sidebarOpen,
          onFileSelect: (i: number) => {
            setActiveIdx(i)
            onFileSelect?.(i)
          },
          onViewModeChange: (m: DiffViewMode) => {
            setViewMode(m)
            onViewModeChange?.(m)
          },
          onSidebarToggle: () => setSidebarOpen((s) => !s),
        }),
      [files, activeIdx, viewMode, theme, language, sidebarOpen, onFileSelect, onViewModeChange],
    )

    const activeFile = files[activeIdx]
    const detectedLang = language || (activeFile ? api.getLanguageForFile(activeFile.path) : 'plaintext')

    // Keyboard navigation
    React.useEffect(() => {
      function onKey(e: KeyboardEvent) {
        // With a modifier these are the browser's or the page's shortcuts.
        if (e.metaKey || e.ctrlKey || e.altKey) return
        const target = e.target
        if (target instanceof HTMLElement && (target.isContentEditable || target.matches('input, textarea, select'))) return
        if (e.key === 'j') api.nextFile()
        else if (e.key === 'k') api.prevFile()
        else if (e.key === 'b') api.toggleSidebar()
        else if (e.key === 'v') api.toggleViewMode()
      }
      window.addEventListener('keydown', onKey)
      return () => window.removeEventListener('keydown', onKey)
    }, [api])

    return (
      <div
        ref={rootRef}
        className={cn(diffViewerVariants({ theme, fullscreen: 'true' }), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
      >
        {/* Main area: sidebar + editor */}
        <div className="flex min-h-0 flex-1">
          {/* File sidebar */}
          {sidebarOpen && files.length > 0 && (
            <div className={sidebarVariants({ theme })} style={{ width: sidebarWidth }}>
              <div className={sidebarHeadingStyles}>{`Files (${files.length})`}</div>
              {files.map((f, i) => {
                const active = i === activeIdx
                const fname = f.path.split('/').pop() || f.path
                const dir = f.path.split('/').slice(0, -1).join('/')
                return (
                  <button
                    key={f.path}
                    type="button"
                    aria-current={active || undefined}
                    onClick={() => api.selectFile(i)}
                    className={sidebarItemVariants({ active: active ? 'true' : 'false', theme })}
                  >
                    <span className="flex items-center gap-1.5">
                      <FileStatus status={f.status} />
                      <span className="min-w-0 flex-1 truncate">{fname}</span>
                      <span className="flex shrink-0 gap-1.5 tabular-nums">
                        {(f.additions > 0 || f.deletions === 0) && <span className={addedCountStyles}>{`+${f.additions}`}</span>}
                        {f.deletions > 0 && <span className={deletedCountStyles}>{`-${f.deletions}`}</span>}
                      </span>
                    </span>
                    {dir && <span className={sidebarItemFolderStyles}>{dir}</span>}
                  </button>
                )
              })}
            </div>
          )}

          {/* Editor area */}
          <div className="flex min-w-0 flex-1 flex-col">
            {/* Tab bar */}
            {showTabs && activeFile && (
              <div className={tabBarVariants({ theme })}>
                {files.map((f, i) => {
                  const active = i === activeIdx
                  const fname = f.path.split('/').pop() || f.path
                  return (
                    <button
                      key={f.path}
                      type="button"
                      aria-current={active || undefined}
                      onClick={() => api.selectFile(i)}
                      className={tabVariants({ active: active ? 'true' : 'false', theme })}
                    >
                      <FileStatus status={f.status} />
                      {fname}
                    </button>
                  )
                })}
              </div>
            )}

            {/* Monaco DiffEditor; code runs from left to right on every page */}
            <div dir="ltr" className="min-h-0 flex-1">
              {/* The editor waits for its colours. They are known in the browser only, so a server draws the wait. */}
              {look ? (
                <React.Suspense fallback={editorLoading}>
                  <MonacoDiffEditor
                    original={original ?? activeFile?.original ?? ''}
                    modified={modified ?? activeFile?.modified ?? ''}
                    language={detectedLang}
                    theme={monacoTheme ?? editorTheme}
                    loading={editorLoading}
                    // The library disposes the texts before the editor, which
                    // logs an error. They are disposed after it instead.
                    keepCurrentOriginalModel
                    keepCurrentModifiedModel
                    onMount={(editor) => {
                      const models = editor.getModel()
                      editor.onDidDispose(() => {
                        models?.original.dispose()
                        models?.modified.dispose()
                      })
                    }}
                    beforeMount={(monaco) => {
                      monacoRef.current = monaco
                      defineEditorTheme(monaco, editorTheme, look)
                    }}
                    options={{
                      readOnly: true,
                      renderSideBySide: viewMode === 'side-by-side',
                      // Monaco turns to one column below 900px, which a viewer with a sidebar rarely has.
                      renderSideBySideInlineBreakpoint: 560,
                      lineNumbersMinChars: 3,
                      minimap: { enabled: true, scale: 1, showSlider: 'mouseover' },
                      fontSize: look.fontSize ?? 13,
                      lineHeight: look.lineHeight ?? 20,
                      fontFamily: look.fontFamily,
                      fontLigatures: true,
                      renderLineHighlight: 'none',
                      scrollBeyondLastLine: false,
                      renderOverviewRuler: true,
                      scrollbar: { verticalScrollbarSize: 10, horizontalScrollbarSize: 10 },
                      padding: { top: 8, bottom: 8 },
                      renderWhitespace: 'selection',
                      bracketPairColorization: { enabled: true },
                      guides: { indentation: true },
                      smoothScrolling: !look.still,
                      cursorBlinking: look.still ? 'solid' : 'smooth',
                      ...editorOptions,
                    }}
                  />
                </React.Suspense>
              ) : (
                editorLoading
              )}
            </div>
          </div>
        </div>

        {/* Status bar */}
        {showStatusBar && (files.length > 0 || statusBarTitle || statusBarStatus) && (
          <div className={statusBarVariants({ theme })}>
            {statusBarTitle && <span>{statusBarTitle}</span>}
            {activeFile && <span className="min-w-0 truncate">{activeFile.path}</span>}
            <span className="ms-auto">{`+${api.totalAdditions()} -${api.totalDeletions()}`}</span>
            {statusBarStatus && <span>{statusBarStatus}</span>}
            <span>
              {`${files.length} ${files.length === 1 ? 'file' : 'files'}`}
            </span>
          </div>
        )}
      </div>
    )
  },
)
