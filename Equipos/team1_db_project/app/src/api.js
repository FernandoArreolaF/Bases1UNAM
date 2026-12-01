import { supabase } from './supabase'

function check({ data, error }) {
  if (error) throw new Error(error.message)
  return data
}

export async function getDailySales(from, to) {
  return check(await supabase.from('v_ventas_diarias').select().gte('fecha_venta', from).lte('fecha_venta', to))
}

export async function getPeriodSales(from, to) {
  const rows = check(await supabase.rpc('fn_ventas_periodo', { inicio: from, fin: to }))
  return rows[0]
}

export async function getTopProducts() {
  return check(await supabase.from('v_top_productos').select())
}

export async function getLowStock() {
  return check(await supabase.from('v_bajo_stock').select())
}

export async function getProductMargin(barcode) {
  const utilidad = check(await supabase.rpc('fn_utilidad', { p_codigo: barcode }))
  return utilidad === null ? null : { utilidad }
}

export async function getSalesByCategory(from, to) {
  return check(await supabase.from('v_ventas_categoria').select().gte('fecha_venta', from).lte('fecha_venta', to))
}

export async function getCategoryTotals(from, to) {
  return check(await supabase.rpc('fn_ventas_categoria', { inicio: from, fin: to }))
}

export async function getRestockList() {
  return check(await supabase.from('v_resurtido').select())
}

export async function getProducts() {
  const rows = check(
    await supabase
      .from('producto')
      .select('id_producto, codigo_barras, nombre, marca, descripcion, precio, inventario(stock, foto_producto)')
      .order('id_producto'),
  )
  return rows.map((p) => ({ ...p, stock: p.inventario.stock, foto_producto: p.inventario.foto_producto }))
}

export async function getCustomers() {
  return check(await supabase.from('cliente').select().order('id_cliente'))
}

export async function saveCustomer(customer, email) {
  const found = check(await supabase.from('cliente').select('id_cliente').eq('rfc', customer.rfc))
  let id = found.length > 0 ? found[0].id_cliente : null

  if (!id) {
    const created = check(await supabase.from('cliente').insert(customer).select('id_cliente').single())
    id = created.id_cliente
  }

  check(await supabase.from('email_cliente').upsert({ id_cliente: id, email }, { ignoreDuplicates: true }))
  return id
}

export async function getSales() {
  return check(await supabase.from('venta').select('num_venta, fecha_venta').order('num_venta', { ascending: false }))
}

export async function getInvoice(folio) {
  return check(await supabase.from('factura_venta').select().eq('folio_venta', folio).order('id_producto'))
}

export async function registerSale(customerId, items) {
  const sale = check(await supabase.from('venta').insert({ id_cliente: customerId }).select().single())

  const details = items.map((item) => ({
    num_venta: sale.num_venta,
    codigo_barras: item.codigo_barras,
    cantidad_articulo: item.cantidad_articulo,
  }))
  const { error } = await supabase.from('detalle_venta').insert(details)

  if (error) {
    await supabase.from('venta').delete().eq('num_venta', sale.num_venta)
    throw new Error(error.message)
  }

  const saved = check(await supabase.from('venta').select().eq('num_venta', sale.num_venta).single())
  const lowStock = check(await supabase.from('v_bajo_stock').select())
  const names = items.map((item) => item.nombre)
  const alerts = lowStock
    .filter((product) => names.includes(product.producto))
    .map((product) => `Only ${product.stock} left of ${product.producto}.`)

  return { num_venta: saved.num_venta, cantidad_total: saved.cantidad_total, alerts }
}
