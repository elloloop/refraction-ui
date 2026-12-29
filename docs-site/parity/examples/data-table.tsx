import { DataTable, type DataTableColumn, type DataTableProps } from '@refraction-ui/react-data-table'
import type { Examples } from '../main'

type Person = { name: string; role: string; score: number }

const people: Person[] = [
  { name: 'Grace Hopper', role: 'Admiral', score: 98 },
  { name: 'Ada Lovelace', role: 'Analyst', score: 120 },
  { name: 'Alan Turing', role: 'Researcher', score: 87 },
  { name: 'Katherine Johnson', role: 'Mathematician', score: 105 },
  { name: 'Barbara Liskov', role: 'Professor', score: 9 },
]

const columns: DataTableColumn<Person>[] = [
  { id: 'name', header: 'Name', accessor: (p) => p.name, sortable: true },
  { id: 'role', header: 'Role', accessor: (p) => p.role, sortable: true },
  { id: 'score', header: 'Score', accessor: (p) => p.score, sortable: true, numeric: true },
]

const People = (props: Partial<DataTableProps<Person>>) => (
  <DataTable<Person> columns={columns} data={people.slice(0, 4)} getRowKey={(p) => p.name} {...props} />
)

const column = 'flex flex-col gap-6'

const examples: Examples = {
  sortable: () => <People caption="Scores for this term" />,
  filterable: () => <People columns={columns.map((c) => ({ ...c, filterable: c.id !== 'score' }))} />,
  selectable: () => <People data={people} selectable pageSize={3} onRowClick={() => {}} />,
  loading: () => (
    <div className={column}>
      <People data={[]} loading loadingRows={3} />
      <People data={people.slice(0, 2)} loading />
    </div>
  ),
  empty: () => (
    <div className={column}>
      <People data={[]} />
      <People data={[]} emptyMessage="Nobody has joined yet. Invite a colleague to see their scores here." />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <People size="sm" data={people.slice(0, 2)} sortBy="score" sortDir="desc" />
      <People size="lg" data={people.slice(0, 2)} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <People selectable defaultSelectedIds={['Ada Lovelace']} sortBy="name" />
    </div>
  ),
}
export default examples
