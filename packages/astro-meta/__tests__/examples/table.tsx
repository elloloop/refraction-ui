import { Table, TableBody, TableCaption, TableCell, TableHead, TableHeader, TableRow } from '@refraction-ui/react-table'

export const dense = (
  <Table density="compact" headTone="eyebrow" fixed>
    <TableCaption>Invoices of this year</TableCaption>
    <TableHeader>
      <TableRow>
        <TableHead>Month</TableHead>
        <TableHead align="end">Amount</TableHead>
      </TableRow>
    </TableHeader>
    <TableBody>
      <TableRow>
        <TableCell className="font-medium">March</TableCell>
        <TableCell align="end" numeric>
          $420.00
        </TableCell>
      </TableRow>
    </TableBody>
  </Table>
)
