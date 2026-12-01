-- Proyecto final BD - Cadena de papelerias
-- Script 4: vistas para el dashboard (Metabase)

-- Ventas por dia: monto vendido y ganancia real
CREATE OR REPLACE VIEW v_dash_ventas_dia AS
SELECT v.fecha_venta AS dia,
       COUNT(DISTINCT v.num_venta) AS num_ventas,
       SUM(vp.pago_por_articulo) AS monto_vendido,
       SUM(vp.pago_por_articulo - vp.cantidad_articulo * COALESCE(c.precio_compra, 0)) AS ganancia_real
FROM venta v
JOIN venta_producto vp ON vp.num_venta = v.num_venta
LEFT JOIN LATERAL (
  SELECT pp.precio_compra FROM producto_proveedor pp
  WHERE pp.id_producto = vp.id_producto AND pp.fecha_compra <= v.fecha_venta
  ORDER BY pp.fecha_compra DESC LIMIT 1) c ON true
GROUP BY v.fecha_venta
ORDER BY v.fecha_venta;

-- Top 10 productos mas vendidos
CREATE OR REPLACE VIEW v_dash_top10 AS
SELECT p.descripcion_prod,
       SUM(vp.cantidad_articulo) AS unidades_vendidas,
       SUM(vp.pago_por_articulo) AS monto_vendido
FROM producto p
JOIN venta_producto vp ON vp.id_producto = p.id_producto
GROUP BY p.id_producto, p.descripcion_prod
ORDER BY unidades_vendidas DESC, p.descripcion_prod
LIMIT 10;

-- Productos agotados o con bajo stock
CREATE OR REPLACE VIEW v_dash_bajo_stock AS
SELECT id_producto, descripcion_prod, categoria_prod, stock,
       CASE WHEN stock = 0 THEN 'AGOTADO' ELSE 'BAJO STOCK' END AS estado
FROM producto
WHERE stock < 3
ORDER BY stock, descripcion_prod;
