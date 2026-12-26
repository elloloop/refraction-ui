import * as React from 'react'
import {
  createEditorTabs,
  getNextTabIndex,
  editorTabsVariants,
  editorTabVariants,
  editorTabFrameClass,
  editorTabDirtyDotClass,
  editorTabCloseButtonClass,
  editorTabIconClass,
  type EditorTabData,
} from '@refraction-ui/editor-tabs'
import { cn } from '@refraction-ui/shared'

export type { EditorTabData }

/** A tab entry. In React its icon can be any element, such as an SVG. */
export type EditorTabItem = Omit<EditorTabData, 'icon'> & {
  /** Drawn before the name, in a box of 1rem unless `--rfr-editor-tabs-icon-size` says otherwise. */
  icon?: React.ReactNode
}

export interface EditorTabsProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect'> {
  /** The list of tab entries to render. */
  tabs: EditorTabItem[]
  /** The id of the currently active tab (controlled). */
  activeId: string
  /** Called when the user clicks or navigates to a tab. */
  onSelect: (id: string) => void
  /**
   * Called when the user closes a closable tab: with its close button or the
   * Delete key. Without it no tab can be closed.
   */
  onClose?: (id: string) => void
}

/**
 * EditorTabs — an IDE-style open-file tab bar.
 *
 * Renders `role="tablist"`; each tab is `role="tab"` with `aria-selected`.
 * Supports optional icons, dirty-state dots, and close buttons. Keyboard
 * navigation uses wrapping roving tabindex (ArrowLeft/Right, Home/End) via the
 * headless `@refraction-ui/editor-tabs` core helper; Delete closes a closable tab.
 */
export const EditorTabs = React.forwardRef<HTMLDivElement, EditorTabsProps>(
  function EditorTabs({ tabs, activeId, onSelect, onClose, className, ...props }, ref) {
    const tabRefs = React.useRef<(HTMLButtonElement | null)[]>([])
    const closedByKey = React.useRef(false)

    const activeIndex = tabs.findIndex((t) => t.id === activeId)
    // If nothing is active, make the first tab tabbable.
    const tabbableIndex = activeIndex === -1 ? 0 : activeIndex

    // The focused tab went away with its file: the keyboard goes on from the open one.
    React.useEffect(() => {
      if (!closedByKey.current) return
      closedByKey.current = false
      if (document.activeElement === document.body) tabRefs.current[tabbableIndex]?.focus()
    }, [tabs, tabbableIndex])

    const canClose = (tab: EditorTabItem) => Boolean(tab.closable && onClose)

    const handleKeyDown = (
      event: React.KeyboardEvent<HTMLButtonElement>,
      index: number,
    ) => {
      if (event.key === 'Delete' && canClose(tabs[index])) {
        event.preventDefault()
        closedByKey.current = true
        onClose?.(tabs[index].id)
        return
      }
      const direction = getComputedStyle(event.currentTarget).direction === 'rtl' ? 'rtl' : 'ltr'
      const next = getNextTabIndex(index, event.key, tabs.length, direction)
      if (next !== index) {
        event.preventDefault()
        onSelect(tabs[next].id)
        tabRefs.current[next]?.focus()
      }
    }

    const api = createEditorTabs({ activeId })

    return (
      <div
        ref={ref}
        className={cn(editorTabsVariants(), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {tabs.map((tab, index) => {
          const state = tab.id === activeId ? 'active' : 'inactive'
          return (
            <div
              key={tab.id}
              role="presentation"
              data-state={state}
              data-dirty={Boolean(tab.dirty)}
              data-closable={canClose(tab)}
              className={editorTabFrameClass}
            >
              <button
                ref={(node) => {
                  tabRefs.current[index] = node
                }}
                type="button"
                role="tab"
                aria-selected={state === 'active'}
                aria-controls={`tabpanel-${tab.id}`}
                aria-keyshortcuts={canClose(tab) ? 'Delete' : undefined}
                id={`tab-${tab.id}`}
                tabIndex={index === tabbableIndex ? 0 : -1}
                data-state={state}
                className={editorTabVariants({ state })}
                onClick={() => onSelect(tab.id)}
                onKeyDown={(e) => handleKeyDown(e, index)}
              >
                {tab.icon && (
                  <span className={editorTabIconClass} aria-hidden="true">
                    {tab.icon}
                  </span>
                )}
                <span>{tab.label}</span>
                {tab.dirty && (
                  <span
                    className={editorTabDirtyDotClass}
                    aria-label="unsaved changes"
                    role="img"
                  />
                )}
              </button>
              {canClose(tab) && (
                <button
                  type="button"
                  aria-label={`Close ${tab.label}`}
                  tabIndex={-1}
                  className={editorTabCloseButtonClass}
                  // The press leaves the focus where it is, in the editor or on a tab.
                  onMouseDown={(e) => e.preventDefault()}
                  onClick={() => onClose?.(tab.id)}
                >
                  <svg
                    width="14"
                    height="14"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    aria-hidden="true"
                  >
                    <path d="M6 6l12 12M18 6 6 18" />
                  </svg>
                </button>
              )}
            </div>
          )
        })}
      </div>
    )
  },
)
