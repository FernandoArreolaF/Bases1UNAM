import LowStock from './LowStock'
import TopSellers from './TopSellers'

export default function ProductStats() {
  return (
    <div className="grid gap-8 md:grid-cols-2">
      <div>
        <h3 className="text-sm font-medium text-gray-500">Best sellers</h3>
        <div className="mt-4">
          <TopSellers />
        </div>
      </div>
      <div>
        <h3 className="text-sm font-medium text-gray-500">Low stock</h3>
        <div className="mt-4">
          <LowStock />
        </div>
      </div>
    </div>
  )
}
