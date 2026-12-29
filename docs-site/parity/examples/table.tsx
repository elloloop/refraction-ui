import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  type TableProps,
} from '@refraction-ui/react-table'
import type { Examples } from '../main'

const people = [
  ['Ada Lovelace', 'Active', '1,240.00'],
  ['Grace Hopper', 'Invited', '86.50'],
  ['Alan Turing', 'Active', '12,004.75'],
  ['Katherine Johnson', 'Paused', '0.00'],
] as const

const People = ({ rows = people, caption, ...table }: TableProps & { rows?: typeof people | readonly []; caption?: string }) => (
  <Table {...table}>
    {caption ? <TableCaption>{caption}</TableCaption> : null}
    <TableHeader>
      <TableRow>
        <TableHead>Name</TableHead>
        <TableHead align="center">Status</TableHead>
        <TableHead align="end">Balance</TableHead>
      </TableRow>
    </TableHeader>
    <TableBody>
      {rows.map(([name, status, balance]) => (
        <TableRow key={name} selected={name === 'Alan Turing'}>
          <TableCell>{name}</TableCell>
          <TableCell align="center">{status}</TableCell>
          <TableCell align="end" numeric>{balance}</TableCell>
        </TableRow>
      ))}
    </TableBody>
  </Table>
)

const columns = ['Name', 'Email address', 'Team', 'Location', 'Started', 'Last seen']

const examples: Examples = {
  basic: () => <People caption="Balances at the end of March" />,
  compact: () => <People density="compact" headTone="eyebrow" />,
  wide: () => (
    <Table>
      <TableHeader>
        <TableRow>
          {columns.map((name) => (
            <TableHead key={name}>{name}</TableHead>
          ))}
        </TableRow>
      </TableHeader>
      <TableBody>
        <TableRow>
          <TableCell>Ada Lovelace</TableCell>
          <TableCell>ada.lovelace@example.com</TableCell>
          <TableCell>Analytical engines</TableCell>
          <TableCell>London</TableCell>
          <TableCell>4 January 2024</TableCell>
          <TableCell>Yesterday</TableCell>
        </TableRow>
      </TableBody>
    </Table>
  ),
  fixed: () => (
    <Table fixed>
      <TableHeader>
        <TableRow>
          <TableHead>Title</TableHead>
          <TableHead>Summary</TableHead>
        </TableRow>
      </TableHeader>
      <TableBody>
        <TableRow>
          <TableCell>Notes on the analytical engine and what it might one day compose</TableCell>
          <TableCell>A long summary that has to wrap over several lines because each column takes half of the width.</TableCell>
        </TableRow>
        <TableRow>
          <TableCell>Compilers</TableCell>
          <TableCell>Short.</TableCell>
        </TableRow>
      </TableBody>
    </Table>
  ),
  empty: () => <People rows={[]} caption="No balances yet" />,
  rtl: () => (
    <div dir="rtl">
      <People caption="Balances at the end of March" />
    </div>
  ),
}
export default examples
