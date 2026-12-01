import { useEffect, useState } from 'react'
import { getPeriodSales } from '../api'
import { currency, toDateText } from '../format'

export default function SalesSummary({ range }) {
  const [sales, setSales] = useState(null)

  useEffect(() => {
    const from = toDateText(range.from)
    const to = range.to ? toDateText(range.to) : undefined
    getPeriodSales(from, to).then(setSales)
  }, [range])

  if (!sales) return null

  return (
    <dl className="grid grid-cols-2 gap-6">
      <div>
        <dt className="text-sm text-gray-500">Total sales</dt>
        <dd className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">{currency(sales.total_vendido)}</dd>
      </div>
      <div>
        <dt className="text-sm text-gray-500">Profit</dt>
        <dd className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">{currency(sales.ganancia)}</dd>
      </div>
    </dl>
  )
}
