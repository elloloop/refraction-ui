import { Pagination } from '@refraction-ui/react-pagination'

export const long = <Pagination page={10} totalPages={20} siblingCount={2} boundaryCount={2} />

export const numbersOnly = <Pagination page={2} totalPages={5} showControls={false} />

export const arrowsOnly = <Pagination page={2} totalPages={5} previousLabel={null} nextLabel={null} />

/** Words and arrows of the page, which are what a screen reader says too. */
export const own = (
  <Pagination
    defaultPage={10}
    totalPages={20}
    previousLabel="Zurück"
    nextLabel="Weiter"
    previousIcon={<span aria-hidden="true">←</span>}
    nextIcon={<span aria-hidden="true">→</span>}
    ellipsisIcon={<span>·</span>}
  />
)

export const none = <Pagination totalPages={0} />

export const children = (
  <Pagination totalPages={5}>
    <button type="button">Load more</button>
  </Pagination>
)
