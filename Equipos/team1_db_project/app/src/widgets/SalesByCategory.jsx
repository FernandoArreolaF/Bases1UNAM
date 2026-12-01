import { useEffect, useState } from 'react'
import { BarChart } from '../components/BarChart'
import { Tabs, TabsList, TabsTrigger } from '../components/Tabs'
import { getCategoryTotals, getSalesByCategory } from '../api'
import { currency, formatDate, toDateText } from '../format'

const colors = ['indigo', 'violet', 'pink', 'cyan']
const markers = ['bg-indigo-600', 'bg-violet-500', 'bg-pink-500', 'bg-cyan-500']

export default function SalesByCategory({ range }) {
  const [rows, setRows] = useState([])
  const [totals, setTotals] = useState([])
  const [measure, setMeasure] = useState('total_vendido')

  useEffect(() => {
    const from = toDateText(range.from)
    const to = toDateText(range.to ?? range.from)
    getSalesByCategory(from, to).then(setRows)
    getCategoryTotals(from, to).then(setTotals)
  }, [range])

  const categories = totals.map((total) => total.nombre_categoria)
  const days = [...new Set(rows.map((row) => row.fecha_venta))]

  // The view returns one row per day and category, so the rows are grouped by day for the chart
  const chartData = days.map((day) => {
    const point = { date: formatDate(day) }
    for (const row of rows.filter((r) => r.fecha_venta === day)) {
      point[row.nombre_categoria] = row[measure]
    }
    return point
  })

  const format = measure === 'total_vendido' ? currency : (value) => `${value} units`

  return (
    <>
      <Tabs value={measure} onValueChange={setMeasure}>
        <TabsList>
          <TabsTrigger value="total_vendido">Sales</TabsTrigger>
          <TabsTrigger value="unidades">Units</TabsTrigger>
        </TabsList>
      </Tabs>

      <BarChart
        className="mt-6 h-64"
        data={chartData}
        index="date"
        categories={categories}
        colors={colors}
        type="stacked"
        valueFormatter={format}
        yAxisWidth={80}
        showLegend={false}
      />

      <ul className="mt-6 divide-y divide-gray-200 text-sm">
        {totals.map((total, i) => (
          <li key={total.nombre_categoria} className="flex items-center gap-3 py-2">
            <span className={`h-1 w-3 rounded-full ${markers[i]}`} />
            <span className="flex-1 text-gray-600">{total.nombre_categoria}</span>
            <span className="font-medium text-gray-900">{format(total[measure])}</span>
          </li>
        ))}
      </ul>
    </>
  )
}
