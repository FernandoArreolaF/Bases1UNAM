import { useState } from 'react'
import { TabNavigation, TabNavigationLink } from './components/TabNavigation'
import Dashboard from './pages/Dashboard'
import PointOfSale from './pages/PointOfSale'
import Invoices from './pages/Invoices'

const pages = {
  Dashboard: <Dashboard />,
  'Point of sale': <PointOfSale />,
  Invoices: <Invoices />,
}

export default function App() {
  const [page, setPage] = useState('Dashboard')

  return (
    <div className="mx-auto max-w-6xl px-6 py-8">
      <p className="text-lg font-semibold text-gray-900 print:hidden">La Pluma Stationery</p>

      <TabNavigation className="mt-6 print:hidden">
        {Object.keys(pages).map((name) => (
          <TabNavigationLink
            key={name}
            active={page === name}
            onClick={() => setPage(name)}
            className="cursor-pointer"
          >
            {name}
          </TabNavigationLink>
        ))}
      </TabNavigation>

      <main className="mt-10">{pages[page]}</main>
    </div>
  )
}
