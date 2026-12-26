import { initPanels } from '@refraction-ui/astro-dialog/dialog-client'
import { dragToClose, type SheetSide } from '@refraction-ui/sheet'

export const initSheets = () =>
  initPanels('sheet', {
    initialFocus: (content) => content.querySelector<HTMLElement>('[autofocus]') ?? content,
    onPanel: (content, close) => {
      const handle = content.querySelector<HTMLElement>(':scope > [data-rfr-sheet-handle]')
      if (handle) dragToClose(handle, content, content.dataset.side as SheetSide, close)
    },
  })
