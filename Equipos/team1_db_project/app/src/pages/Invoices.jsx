import { useEffect, useState } from 'react'
import { Button } from '../components/Button'
import { Label } from '../components/Label'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '../components/Select'
import { getSales } from '../api'
import { formatDate } from '../format'
import Invoice from './Invoice'

export default function Invoices() {
  const [sales, setSales] = useState([])
  const [folio, setFolio] = useState(null)

  useEffect(() => {
    getSales().then((list) => {
      setSales(list)
      setFolio(list[0].num_venta)
    })
  }, [])

  return (
    <section className="max-w-3xl">
      <div className="flex items-end justify-between gap-4 print:hidden">
        <div className="w-64">
          <Label htmlFor="sale">Sale</Label>
          <Select value={folio ?? ''} onValueChange={setFolio}>
            <SelectTrigger id="sale" className="mt-2">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {sales.map((s) => (
                <SelectItem key={s.num_venta} value={s.num_venta}>
                  {s.num_venta} · {formatDate(s.fecha_venta)}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
        <Button variant="secondary" onClick={() => window.print()}>
          Print
        </Button>
      </div>

      {folio && (
        <div className="mt-10">
          <Invoice folio={folio} />
        </div>
      )}
    </section>
  )
}
