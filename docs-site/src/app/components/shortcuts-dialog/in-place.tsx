import type * as React from 'react'
import {
  Dialog,
  DialogClose,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  dialogContentVariants,
} from '@refraction-ui/react-dialog'
import { Keycap } from '@refraction-ui/react-keycap'
import {
  createShortcutsDialog,
  shortcutsDialogAlternativeClass,
  shortcutsDialogCloseVariants,
  shortcutsDialogComboClass,
  shortcutsDialogCombosClass,
  shortcutsDialogContentClass,
  shortcutsDialogDescriptionClass,
  shortcutsDialogEmptyClass,
  shortcutsDialogGroupHeadingClass,
  shortcutsDialogHeaderClass,
  shortcutsDialogListClass,
  shortcutsDialogRowClass,
  shortcutsDialogRowsClass,
  shortcutsDialogSearchClass,
  shortcutsDialogSectionClass,
  type ShortcutsDialogShortcut,
} from '@refraction-ui/react-shortcuts-dialog'

interface ShortcutsInPlaceProps {
  shortcuts: ShortcutsDialogShortcut[]
  query?: string
  title?: string
  description?: string
  className?: string
  style?: React.CSSProperties
}

/**
 * The parts of an open ShortcutsDialog, laid out in the page. The dialog
 * itself opens over the page and takes the focus, so it cannot stand beside
 * other things.
 */
export function ShortcutsInPlace({
  shortcuts,
  query = '',
  title = 'Keyboard shortcuts',
  description,
  className = '',
  style,
}: ShortcutsInPlaceProps) {
  const { sections, isEmpty } = createShortcutsDialog({ shortcuts, platform: 'mac', query })
  return (
    <Dialog open modal={false}>
      <div
        className={dialogContentVariants({
          className: `${shortcutsDialogContentClass} relative! z-auto! left-auto! translate-none! [--rfr-shortcuts-dialog-top:0px] ${className}`,
        })}
        style={style}
      >
        <DialogHeader className={shortcutsDialogHeaderClass}>
          <DialogTitle>{title}</DialogTitle>
          {description && <DialogDescription>{description}</DialogDescription>}
        </DialogHeader>
        <input
          type="search"
          className={shortcutsDialogSearchClass}
          aria-label="Search shortcuts"
          placeholder="Search by action or key…"
          defaultValue={query}
        />
        <div className={shortcutsDialogListClass}>
          {isEmpty && <p className={shortcutsDialogEmptyClass}>No shortcuts match your search.</p>}
          {sections.map((section) => (
            <section key={section.group} className={shortcutsDialogSectionClass}>
              <h3 className={shortcutsDialogGroupHeadingClass}>{section.group}</h3>
              <ul role="list" className={shortcutsDialogRowsClass}>
                {section.rows.map((row) => (
                  <li key={row.id} className={shortcutsDialogRowClass}>
                    <span className={shortcutsDialogDescriptionClass}>{row.description}</span>
                    <span className={shortcutsDialogCombosClass}>
                      {row.combos.map((combo, index) => (
                        <span key={combo.id} className={shortcutsDialogCombosClass}>
                          {index > 0 && <span className={shortcutsDialogAlternativeClass}>or</span>}
                          <span className={shortcutsDialogComboClass}>
                            {combo.parts.map((part) => (
                              <Keycap key={part.key} legend={part.key} platform="mac" size="sm" />
                            ))}
                          </span>
                        </span>
                      ))}
                    </span>
                  </li>
                ))}
              </ul>
            </section>
          ))}
        </div>
        <DialogClose className={shortcutsDialogCloseVariants()} aria-label="Close">
          <svg
            aria-hidden="true"
            width={20}
            height={20}
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth={2}
            strokeLinecap="round"
            strokeLinejoin="round"
          >
            <path d="M18 6 6 18M6 6l12 12" />
          </svg>
        </DialogClose>
      </div>
    </Dialog>
  )
}
