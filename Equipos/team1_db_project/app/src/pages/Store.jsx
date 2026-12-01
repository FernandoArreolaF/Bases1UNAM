import { RiCloseLine, RiImageLine, RiUser3Line } from '@remixicon/react'
import { useEffect, useState } from 'react'
import { Badge } from '../components/Badge'
import { Button } from '../components/Button'
import { Callout } from '../components/Callout'
import { Dialog, DialogClose, DialogContent, DialogFooter, DialogTitle, DialogTrigger } from '../components/Dialog'
import { Input } from '../components/Input'
import { Label } from '../components/Label'
import { Switch } from '../components/Switch'
import { Tooltip } from '../components/Tooltip'
import { getProducts, registerSale, saveCustomer } from '../api'
import { currency } from '../format'
import Invoice from './Invoice'

const maxQuantity = 5

const defaultBilling = {
  email: 'cliente@correo.mx',
  estado: 'Ciudad de México',
  cp: '04510',
  colonia: 'Ciudad Universitaria',
  calle: 'Av. Universidad',
  num_calle: '3000',
}

const profiles = [
  {
    rfc: 'PEGJ950817H52',
    nombre_cliente: 'Juan Pérez García',
    email: 'juan.perez@correo.mx',
    estado: 'Ciudad de México',
    cp: '03100',
    colonia: 'Del Valle',
    calle: 'Insurgentes Sur',
    num_calle: '1450',
  },
  {
    rfc: 'LORM900514AB3',
    nombre_cliente: 'María Fernanda López Ruiz',
    email: 'mafer.lopez@correo.mx',
    estado: 'Puebla',
    cp: '72000',
    colonia: 'Centro',
    calle: '5 de Mayo',
    num_calle: '410',
  },
  {
    rfc: 'TOMA880203KL7',
    nombre_cliente: 'Ana Torres Medina',
    email: 'ana.torres@correo.mx',
    estado: 'Jalisco',
    cp: '44100',
    colonia: 'Americana',
    calle: 'Av. Chapultepec',
    num_calle: '88',
  },
]

const billingFields = [
  ['rfc', 'RFC'],
  ['nombre_cliente', 'Name'],
  ['email', 'Email'],
  ['estado', 'State'],
  ['cp', 'ZIP code'],
  ['colonia', 'Neighborhood'],
  ['calle', 'Street'],
  ['num_calle', 'Number'],
]

function ProductPhoto({ src, alt }) {
  const [failed, setFailed] = useState(false)

  if (failed) {
    return (
      <div className="flex aspect-square w-full items-center justify-center rounded-lg bg-gray-100">
        <RiImageLine className="size-10 text-gray-300" />
      </div>
    )
  }

  return (
    <img
      src={src}
      alt={alt}
      onError={() => setFailed(true)}
      className="aspect-square w-full rounded-lg bg-gray-100 object-cover"
    />
  )
}

export default function Store() {
  const [products, setProducts] = useState([])
  const [cart, setCart] = useState([])
  const [result, setResult] = useState(null)
  const [error, setError] = useState(null)
  const [wantsInvoice, setWantsInvoice] = useState(false)
  const [billing, setBilling] = useState(defaultBilling)

  useEffect(() => {
    getProducts().then(setProducts)
  }, [])

  const storeProducts = products.filter((p) => p.foto_producto)
  const itemsInCart = cart.reduce((sum, item) => sum + item.cantidad_articulo, 0)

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
    const limited = Math.min(quantity, maxQuantity)
    setCart(cart.map((i) => (i.id_producto === productId ? { ...i, cantidad_articulo: limited } : i)))
  }

  function removeFromCart(productId) {
    setCart(cart.filter((i) => i.id_producto !== productId))
  }

  async function placeOrder(e) {
    e.preventDefault()
    setResult(null)
    setError(null)
    try {
      // 1 is "Público en general", used when no invoice is requested
      let customerId = 1
      if (wantsInvoice) {
        const { email, ...customer } = billing
        customerId = await saveCustomer(customer, email)
      }
      // If any item lacks stock the whole sale is cancelled and nothing is saved
      const sale = await registerSale(customerId, cart)
      setResult(sale)
      setCart([])
      setProducts(await getProducts())
    } catch (e) {
      setError(e.message)
    }
  }

  return (
    <div className="mx-auto max-w-6xl px-6 py-8 print:hidden">
      <header className="border-b border-gray-200 pb-6">
        <p className="text-2xl font-semibold tracking-tight text-gray-900">La Pluma Stationery</p>
      </header>

      <div className="mt-8 grid gap-8 md:grid-cols-3">
        <section className="grid grid-cols-2 gap-6 md:col-span-2 lg:grid-cols-3">
          {storeProducts.map((p) => (
            <div key={p.id_producto}>
              <ProductPhoto src={p.foto_producto} alt={p.nombre} />
              <p className="mt-3 text-xs text-gray-500">{p.marca}</p>
              <p className="text-sm font-medium text-gray-900">{p.nombre}</p>
              <p className="mt-1 text-xs text-gray-500">{p.descripcion}</p>
              <div className="mt-1 flex items-center gap-2">
                <span className="text-gray-900">{currency(p.precio)}</span>
                {p.stock === 0 && <Badge variant="error">Sold out</Badge>}
                {p.stock > 0 && p.stock < 3 && <Badge variant="warning">Only {p.stock} left</Badge>}
              </div>
              <Button variant="secondary" className="mt-3 w-full" disabled={p.stock === 0} onClick={() => addToCart(p)}>
                Add to cart
              </Button>
            </div>
          ))}
        </section>

        <section>
          <div className="rounded-lg border border-gray-200 p-6 md:sticky md:top-8">
            <div className="flex items-center justify-between">
              <h1 className="text-lg font-semibold text-gray-900">Your cart</h1>
              {itemsInCart > 0 && <Badge>{itemsInCart} items</Badge>}
            </div>

            <form onSubmit={placeOrder}>
              {cart.length === 0 ? (
                <p className="mt-4 text-sm text-gray-500">Your cart is empty.</p>
              ) : (
                <ul className="mt-4 divide-y divide-gray-200">
                  {cart.map((item) => (
                    <li key={item.id_producto} className="flex items-center gap-3 py-3">
                      <span className="flex-1">
                        <span className="block text-sm font-medium text-gray-900">{item.nombre}</span>
                        <span className="block text-xs text-gray-500">{currency(item.precio)} each</span>
                      </span>
                      <Input
                        type="number"
                        min={1}
                        max={maxQuantity}
                        className="w-20"
                        value={item.cantidad_articulo}
                        onChange={(e) => changeQuantity(item.id_producto, Number(e.target.value))}
                      />
                      <Button
                        type="button"
                        variant="ghost"
                        className="p-2"
                        onClick={() => removeFromCart(item.id_producto)}
                      >
                        <RiCloseLine className="size-4" />
                      </Button>
                    </li>
                  ))}
                </ul>
              )}

              <div className="mt-6 flex items-center gap-3">
                <Switch id="invoice" checked={wantsInvoice} onCheckedChange={setWantsInvoice} />
                <Label htmlFor="invoice">I need an invoice</Label>
              </div>

              {wantsInvoice && (
                <div className="mt-4 grid grid-cols-2 gap-3">
                  <div className="col-span-2 flex items-center gap-2">
                    <span className="text-sm text-gray-500">Saved profiles:</span>
                    {profiles.map((profile) => (
                      <Tooltip
                        key={profile.rfc}
                        content={`Use saved profile: ${profile.nombre_cliente}`}
                        triggerAsChild
                      >
                        <Button type="button" variant="secondary" className="p-2" onClick={() => setBilling(profile)}>
                          <RiUser3Line className="size-4" />
                        </Button>
                      </Tooltip>
                    ))}
                  </div>
                  {billingFields.map(([field, label]) => (
                    <div key={field} className={field === 'nombre_cliente' || field === 'email' ? 'col-span-2' : ''}>
                      <Label htmlFor={field}>{label}</Label>
                      <Input
                        id={field}
                        type={field === 'email' ? 'email' : 'text'}
                        required
                        className="mt-1"
                        value={billing[field] ?? ''}
                        onChange={(e) => setBilling({ ...billing, [field]: e.target.value })}
                      />
                    </div>
                  ))}
                </div>
              )}

              <Button type="submit" className="mt-6 w-full" disabled={cart.length === 0}>
                Place order
              </Button>
            </form>

            <div className="mt-4 space-y-4">
              {result && (
                <Callout title={`Order ${result.num_venta} placed`} variant="success">
                  <p>Total: {currency(result.cantidad_total)}. Thank you!</p>
                  <Dialog>
                    <DialogTrigger asChild>
                      <Button variant="secondary" className="mt-3">
                        View receipt
                      </Button>
                    </DialogTrigger>
                    <DialogContent className="max-w-2xl">
                      <DialogTitle className="sr-only">Receipt</DialogTitle>
                      <Invoice folio={result.num_venta} />
                      <DialogFooter className="mt-6 print:hidden">
                        <Button variant="secondary" onClick={() => window.print()}>
                          Print
                        </Button>
                        <DialogClose asChild>
                          <Button>Close</Button>
                        </DialogClose>
                      </DialogFooter>
                    </DialogContent>
                  </Dialog>
                </Callout>
              )}
              {error && (
                <Callout title="Order cancelled" variant="error">
                  <p>{error}</p>
                  <p className="mt-1">You were not charged.</p>
                </Callout>
              )}
            </div>
          </div>
        </section>
      </div>
    </div>
  )
}
