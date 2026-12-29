import { Breadcrumbs } from '@refraction-ui/react-breadcrumbs'
import type { Examples } from '../main'

const basic = [
  { label: 'Home', href: '#home' },
  { label: 'Projects', href: '#projects' },
  { label: 'Analytical Engine' },
]

const deep = [
  { label: 'Home', href: '#home' },
  { label: 'Library', href: '#library' },
  { label: 'Mathematics', href: '#mathematics' },
  { label: 'Numbers', href: '#numbers' },
  { label: 'Bernoulli', href: '#bernoulli' },
]

const long = [
  { label: 'Home', href: '#home' },
  { label: 'Correspondence', href: '#letters' },
  { label: 'Notes on the Analytical Engine, with the translator’s remarks on every section of the memoir' },
]

const examples: Examples = {
  basic: () => <Breadcrumbs items={basic} />,
  path: () => <Breadcrumbs pathname="/settings/team-members/ada" labels={{ ada: 'Ada Lovelace' }} />,
  shortened: () => <Breadcrumbs items={deep} maxItems={3} />,
  separator: () => <Breadcrumbs items={basic} separator="›" />,
  long: () => <Breadcrumbs items={long} />,
  rtl: () => (
    <div dir="rtl">
      <Breadcrumbs items={basic} />
    </div>
  ),
}
export default examples
