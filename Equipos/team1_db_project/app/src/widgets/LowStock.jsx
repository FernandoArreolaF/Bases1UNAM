import { useEffect, useState } from 'react'
import { Badge } from '../components/Badge'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeaderCell,
  TableRoot,
  TableRow,
} from '../components/Table'
import { getLowStock } from '../api'

export default function LowStock() {
  const [products, setProducts] = useState([])

  useEffect(() => {
    getLowStock().then(setProducts)
  }, [])

  return (
    <TableRoot>
      <Table>
        <TableHead>
          <TableRow>
            <TableHeaderCell>Product</TableHeaderCell>
            <TableHeaderCell className="text-right">Stock</TableHeaderCell>
          </TableRow>
        </TableHead>
        <TableBody>
          {products.map((p) => (
            <TableRow key={p.producto}>
              <TableCell>{p.producto}</TableCell>
              <TableCell className="text-right">
                {p.stock === 0 ? (
                  <Badge variant="error">Out of stock</Badge>
                ) : (
                  <Badge variant="warning">{p.stock} left</Badge>
                )}
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </TableRoot>
  )
}
