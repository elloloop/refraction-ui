import {
  tableCellVariants,
  tableHeadVariants,
  type TableAlign,
  type TableDensity,
  type TableHeadTone,
} from '@refraction-ui/table'

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

/**
 * Astro draws a cell without telling it what is around it. So the table gives
 * its density and the tone of its header to each finished cell that names none
 * of its own.
 */
export function dressCells(html: string, density: TableDensity, tone: TableHeadTone): string {
  if (density === 'default' && tone === 'default') return html
  let dressed = html
  for (const align of ['start', 'center', 'end'] as TableAlign[]) {
    const change = (start: string, from: string, to: string) => {
      dressed = dressed.replaceAll(start + attribute(from), () => start + attribute(to))
    }
    change(`<th data-rfr-table-part="${align}" class="`, tableHeadVariants({ align }), tableHeadVariants({ align, density, tone }))
    for (const numeric of ['true', 'false'] as const)
      change(`<td data-rfr-table-part="${align} ${numeric}" class="`, tableCellVariants({ align, numeric }), tableCellVariants({ align, density, numeric }))
  }
  return dressed
}
