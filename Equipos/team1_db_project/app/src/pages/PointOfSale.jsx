import { useEffect, useState } from 'react'
import { Badge } from '../components/Badge'
import { Button } from '../components/Button'
import { Callout } from '../components/Callout'
import { Input } from '../components/Input'
import { Label } from '../components/Label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../components/Select'
import { RiCloseLine } from '@remixicon/react'
import { getCustomers, getProducts, registerSale } from '../api'
import { currency } from '../format'

export default function PointOfSale() {
  const [products, setProducts] = useState([])
  const [customers, setCustomers] = useState([])
  const [customerId, setCustomerId] = useState('1')
  const [cart, setCart] = useState([])
  const [result, setResult] = useState(null)
  const [error, setError] = useState(null)
  const [search, setSearch] = useState('')

  useEffect(() => {
    getProducts().then(setProducts)
    getCustomers().then(setCustomers)
  }, [])

  function addToCart(product) {
    const item = cart.find((i) => i.id_producto === product.id_producto)
    if (item) {
      changeQuantity(product.id_producto, item.cantidad_articulo + 1)
    } else {
      setCart([
        ...cart,
        {
          id_producto: product.id_producto,
          codigo_barras: product.codigo_barras,
          nombre: product.nombre,
          precio: product.precio,
          cantidad_articulo: 1,
        },
      ])
    }
  }

  function changeQuantity(productId, quantity) {
    setCart(cart.map((i) => (i.id_producto === productId ? { ...i, cantidad_articulo: quantity } : i)))
  }

  function removeFromCart(productId) {
    setCart(cart.filter((i) => i.id_producto !== productId))
  }

  const shownProducts = products.filter(
    (p) => p.nombre.toLowerCase().includes(search.toLowerCase()) || p.codigo_barras.includes(search),
  )

  async function completeSale() {
    setResult(null)
    setError(null)
    try {
      // If any item lacks stock the whole sale is cancelled and nothing is saved
      const sale = await registerSale(Number(customerId), cart)
      setResult(sale)
      setCart([])
      setProducts(await getProducts())
    } catch (e) {
      setError(e.message)
    }
  }

  return (
    <div className="grid gap-8 md:grid-cols-5">
      <section className="md:col-span-3">
        <h1 className="text-lg font-semibold text-gray-900 sm:text-xl">Products</h1>
        <Input
          type="search"
          placeholder="Search by name or barcode"
          className="mt-4"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
        <ul className="mt-4 h-96 divide-y divide-gray-200 overflow-y-auto rounded-lg border border-gray-200">
          {shownProducts.map((p) => (
            <li key={p.id_producto} className="flex items-center gap-4 px-4 py-3">
              <span className="flex-1">
                <span className="block text-sm font-medium text-gray-900">{p.nombre}</span>
                <span className="block text-xs text-gray-500">{p.codigo_barras}</span>
              </span>
              <span className="text-sm text-gray-900">{currency(p.precio)}</span>
              <Badge variant={p.stock === 0 ? 'error' : p.stock < 3 ? 'warning' : 'neutral'}>{p.stock} in stock</Badge>
              <Button variant="secondary" onClick={() => addToCart(p)}>
                Add
              </Button>
            </li>
          ))}
          {shownProducts.length === 0 && <li className="px-4 py-3 text-sm text-gray-500">No products found.</li>}
        </ul>
      </section>

      <section className="md:col-span-2">
        <div className="rounded-lg border border-gray-200 p-6 md:sticky md:top-8">
          <h1 className="text-lg font-semibold text-gray-900 sm:text-xl">New sale</h1>

          <Label htmlFor="customer" className="mt-4 block">
            Customer
          </Label>
          <Select value={customerId} onValueChange={setCustomerId}>
            <SelectTrigger id="customer" className="mt-2">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {customers.map((c) => (
                <SelectItem key={c.id_cliente} value={String(c.id_cliente)}>
                  {c.nombre_cliente}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>

          {cart.length === 0 ? (
            <p className="mt-6 text-sm text-gray-500">Add products to start a sale.</p>
          ) : (
            <ul className="mt-4 max-h-80 divide-y divide-gray-200 overflow-y-auto">
              {cart.map((item) => (
                <li key={item.id_producto} className="flex items-center gap-3 py-3">
                  <span className="flex-1">
                    <span className="block text-sm font-medium text-gray-900">{item.nombre}</span>
                    <span className="block text-xs text-gray-500">{currency(item.precio)} each</span>
                  </span>
                  <Input
                    type="number"
                    min={1}
                    className="w-20"
                    value={item.cantidad_articulo}
                    onChange={(e) => changeQuantity(item.id_producto, Number(e.target.value))}
                  />
                  <Button variant="ghost" className="p-2" onClick={() => removeFromCart(item.id_producto)}>
                    <RiCloseLine className="size-4" />
                  </Button>
                </li>
              ))}
            </ul>
          )}

          <Button className="mt-6 w-full" disabled={cart.length === 0} onClick={completeSale}>
            Complete sale
          </Button>

          <div className="mt-4 space-y-4">
            {result && (
              <Callout title={`Sale ${result.num_venta} completed`} variant="success">
                Total: {currency(result.cantidad_total)}
              </Callout>
            )}
            {result?.alerts.map((alert) => (
              <Callout key={alert} title="Low stock" variant="warning">
                {alert}
              </Callout>
            ))}
            {error && (
              <Callout title="Sale cancelled" variant="error">
                {error} Nothing was saved.
              </Callout>
            )}
          </div>
        </div>
      </section>
    </div>
  )
}
