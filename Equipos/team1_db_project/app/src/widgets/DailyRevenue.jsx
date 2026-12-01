import { useEffect, useState } from 'react'
import { LineChart } from '../components/LineChart'
import { getDailySales } from '../api'
import { currency, formatDate, toDateText } from '../format'

export default function DailyRevenue({ range }) {
  const [days, setDays] = useState([])

  useEffect(() => {
    const from = toDateText(range.from)
    const to = toDateText(range.to ?? range.from)
    getDailySales(from, to).then(setDays)
  }, [range])

  const chartData = days.map((day) => ({
    date: formatDate(day.fecha_venta),
    Sales: day.total_vendido,
    Profit: day.ganancia,
  }))

  return (
    <LineChart
      className="h-72"
      data={chartData}
      index="date"
      categories={['Sales', 'Profit']}
      colors={['indigo', 'emerald']}
      valueFormatter={currency}
      yAxisWidth={80}
    />
  )
}
