import { Mascot } from '@refraction-ui/react-mascot'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-end gap-3'

const examples: Examples = {
  moods: () => (
    <div className={row}>
      <Mascot mood="happy" animate={false} />
      <Mascot mood="wave" animate={false} />
      <Mascot mood="think" animate={false} />
    </div>
  ),
  sizes: () => (
    <div className={row}>
      <Mascot size="sm" animate={false} />
      <Mascot size="md" animate={false} />
      <Mascot size="lg" animate={false} />
      <Mascot size="xl" animate={false} />
    </div>
  ),
  named: () => (
    <div className={row}>
      <Mascot size="md" mood="think" animate={false} />
      <Mascot size="md" mood="wave" animate={false} />
    </div>
  ),
  plain: () => <Mascot />,
  rtl: () => <div dir="rtl" className={`${row} w-[340px]`}><Mascot mood="wave" animate={false} /></div>,
}
export default examples
