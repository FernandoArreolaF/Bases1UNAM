import {
  RiBarChartBoxLine,
  RiLineChartLine,
  RiMoneyDollarCircleLine,
  RiPriceTag3Line,
  RiShoppingBag3Line,
  RiTruckLine,
} from '@remixicon/react'
import DailyRevenue from './DailyRevenue'
import ProductMargin from './ProductMargin'
import ProductStats from './ProductStats'
import Restock from './Restock'
import SalesByCategory from './SalesByCategory'
import SalesSummary from './SalesSummary'

// To add a widget, create its component and add one line here
export const widgets = {
  summary: { title: 'Sales summary', component: SalesSummary, icon: RiMoneyDollarCircleLine },
  revenue: { title: 'Daily revenue', component: DailyRevenue, icon: RiLineChartLine },
  categories: { title: 'Sales by category', component: SalesByCategory, icon: RiBarChartBoxLine },
  products: { title: 'Products', component: ProductStats, icon: RiShoppingBag3Line },
  restock: { title: 'Restock', component: Restock, icon: RiTruckLine },
  margin: { title: 'Product margin', component: ProductMargin, icon: RiPriceTag3Line },
}

export const defaultSettings = [
  { id: 'summary', visible: true },
  { id: 'revenue', visible: true },
  { id: 'categories', visible: true },
  { id: 'products', visible: true },
  { id: 'restock', visible: true },
  { id: 'margin', visible: true },
]
