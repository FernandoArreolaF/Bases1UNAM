import { useState } from 'react'
import { Button } from '../components/Button'
import { Input } from '../components/Input'
import { getProductMargin } from '../api'
import { currency } from '../format'

export default function ProductMargin() {
  const [barcode, setBarcode] = useState('7501234500011')
  const [margin, setMargin] = useState(undefined)

  async function search(event) {
    event.preventDefault()
    setMargin(await getProductMargin(barcode.trim()))
  }

  return (
    <div className="space-y-4">
      <form onSubmit={search} className="flex gap-2">
        <Input aria-label="Barcode" value={barcode} onChange={(e) => setBarcode(e.target.value)} />
        <Button type="submit">Search</Button>
      </form>
      {margin === null && <p className="text-sm text-gray-500">No product has that barcode.</p>}
      {margin && (
        <p className="text-3xl font-semibold tracking-tight text-gray-900">
          {currency(margin.utilidad)} <span className="text-sm text-gray-500">per unit</span>
        </p>
      )}
    </div>
  )
}
