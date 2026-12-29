import { Pagination } from '@refraction-ui/react-pagination'
import type { Examples } from '../main'

const examples: Examples = {
  basic: () => <Pagination totalPages={5} />,
  middle: () => <Pagination totalPages={24} defaultPage={10} />,
  last: () => <Pagination totalPages={1000} defaultPage={1000} />,
  disabled: () => <Pagination totalPages={24} defaultPage={2} disabled />,
  arrows: () => <Pagination totalPages={5} defaultPage={2} previousLabel={null} nextLabel={null} />,
  words: () => <Pagination totalPages={3} defaultPage={2} previousLabel="Newer" nextLabel="Older" />,
  rtl: () => (
    <div dir="rtl">
      <Pagination totalPages={24} defaultPage={10} />
    </div>
  ),
}
export default examples
