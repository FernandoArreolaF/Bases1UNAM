import { useEffect, useState } from 'react'
import { Badge } from '../components/Badge'
import { Table, TableBody, TableCell, TableHead, TableHeaderCell, TableRoot, TableRow } from '../components/Table'
import { getRestockList } from '../api'

export default function Restock() {
  const [rows, setRows] = useState([])

  useEffect(() => {
    getRestockList().then(setRows)
  }, [])

  return (
    <TableRoot>
      <Table>
        <TableHead>
          <TableRow>
            <TableHeaderCell>Product</TableHeaderCell>
            <TableHeaderCell>Supplier</TableHeaderCell>
            <TableHeaderCell>Phone</TableHeaderCell>
          </TableRow>
        </TableHead>
        <TableBody>
          {rows.map((row) => (
            <TableRow key={row.producto + row.telefono}>
              <TableCell>
                <p className="text-gray-900">{row.producto}</p>
                <Badge variant={row.stock === 0 ? 'error' : 'warning'} className="mt-1">
                  {row.stock === 0 ? 'Out of stock' : `${row.stock} left`}
                </Badge>
              </TableCell>
              <TableCell>
                <p className="text-gray-900">{row.razon_social}</p>
                <p className="text-xs">Contact: {row.nombre}</p>
              </TableCell>
              <TableCell>{row.telefono}</TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </TableRoot>
  )
}
