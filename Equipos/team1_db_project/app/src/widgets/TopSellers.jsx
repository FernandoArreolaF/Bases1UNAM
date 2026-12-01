import { useEffect, useState } from 'react'
import { ProgressBar } from '../components/ProgressBar'
import { getTopProducts } from '../api'

export default function TopSellers() {
  const [products, setProducts] = useState([])

  useEffect(() => {
    getTopProducts().then(setProducts)
  }, [])

  const mostSold = products[0]?.unidades_vendidas

  return (
    <ul className="space-y-4">
      {products.map((p) => (
        <li key={p.producto}>
          <div className="flex justify-between text-sm">
            <span className="text-gray-900">{p.producto}</span>
            <span className="text-gray-500">{p.unidades_vendidas}</span>
          </div>
          <ProgressBar className="mt-2" value={p.unidades_vendidas} max={mostSold} />
        </li>
      ))}
    </ul>
  )
}
