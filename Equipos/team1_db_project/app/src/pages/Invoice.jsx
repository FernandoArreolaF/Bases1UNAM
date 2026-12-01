import { useEffect, useState } from 'react'
import {
  Table,
  TableBody,
  TableCell,
  TableFoot,
  TableHead,
  TableHeaderCell,
  TableRoot,
  TableRow,
} from '../components/Table'
import { getInvoice } from '../api'
import { currency, formatDate } from '../format'

export default function Invoice({ folio }) {
  const [invoice, setInvoice] = useState([])

  useEffect(() => {
    getInvoice(folio).then(setInvoice)
  }, [folio])

  const sale = invoice[0]
  if (!sale) return null

  return (
    <>
      <div className="flex justify-between gap-6">
        <div>
          <h1 className="text-lg font-semibold text-gray-900 sm:text-xl">{sale.folio_venta}</h1>
          <p className="text-sm text-gray-500">{formatDate(sale.fecha_venta)}</p>
        </div>
        <div className="text-right text-sm text-gray-500">
          <p className="font-medium text-gray-900">{sale.nombre_cliente}</p>
          <p>{sale.rfc}</p>
          <p>{sale.domicilio_cliente}</p>
        </div>
      </div>

      <TableRoot className="mt-10">
        <Table>
          <TableHead>
            <TableRow>
              <TableHeaderCell>Product</TableHeaderCell>
              <TableHeaderCell>Quantity</TableHeaderCell>
              <TableHeaderCell>Unit price</TableHeaderCell>
              <TableHeaderCell className="text-right">Amount</TableHeaderCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {invoice.map((row) => (
              <TableRow key={row.id_producto}>
                <TableCell>{row.nombre_producto}</TableCell>
                <TableCell>{row.cantidad_articulo}</TableCell>
                <TableCell>{currency(row.precio_unitario)}</TableCell>
                <TableCell className="text-right">{currency(row.importe_articulo)}</TableCell>
              </TableRow>
            ))}
          </TableBody>
          <TableFoot>
            <TableRow>
              <TableHeaderCell colSpan={3}>Total</TableHeaderCell>
              <TableHeaderCell className="text-right">{currency(sale.total_venta)}</TableHeaderCell>
            </TableRow>
          </TableFoot>
        </Table>
      </TableRoot>
    </>
  )
}
