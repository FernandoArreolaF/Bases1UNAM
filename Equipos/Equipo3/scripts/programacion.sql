-- Proyecto final BD - Cadena de papelerias
-- Script 3: programacion

CREATE VIEW vista_factura AS
SELECT v.num_venta, v.fecha_venta, c.nombre_cliente, c.rfc_cliente,
       vp.id_producto, p.descripcion_prod, vp.cantidad_articulo,
       vp.precio_unitario, vp.pago_por_articulo, v.total_venta
FROM venta v
JOIN cliente c ON c.id_cliente = v.id_cliente
JOIN venta_producto vp ON vp.num_venta = v.num_venta
JOIN producto p ON p.id_producto = vp.id_producto;

CREATE OR REPLACE FUNCTION ventas_ganancia_periodo(fecha_ini date, fecha_fin date)
RETURNS TABLE(total_vendido numeric, ganancia numeric) AS $$
  SELECT COALESCE(SUM(vp.pago_por_articulo), 0),
         COALESCE(SUM(vp.pago_por_articulo - vp.cantidad_articulo * c.precio_compra), 0)
  FROM venta v
  JOIN venta_producto vp ON vp.num_venta = v.num_venta
  LEFT JOIN LATERAL (
    SELECT pp.precio_compra
    FROM producto_proveedor pp
    WHERE pp.id_producto = vp.id_producto AND pp.fecha_compra <= v.fecha_venta
    ORDER BY pp.fecha_compra DESC
    LIMIT 1) c ON true
  WHERE v.fecha_venta BETWEEN fecha_ini AND fecha_fin;
$$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION utilidad_producto(codigo varchar)
RETURNS numeric AS $$
  SELECT p.precio_venta - pp.precio_compra
  FROM producto p
  JOIN producto_proveedor pp ON pp.id_producto = p.id_producto
  WHERE p.codigo_barras_prod = codigo
  ORDER BY pp.fecha_compra DESC
  LIMIT 1;
$$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION productos_bajo_stock()
RETURNS TABLE(id_producto int, descripcion_prod varchar, stock int) AS $$
  SELECT p.id_producto, p.descripcion_prod, p.stock
  FROM producto p
  WHERE p.stock < 3
  ORDER BY p.stock;
$$ LANGUAGE sql;

CREATE OR REPLACE FUNCTION fn_stock() RETURNS trigger AS $$
DECLARE
  existencia int;
BEGIN
  NEW.pago_por_articulo := NEW.cantidad_articulo * NEW.precio_unitario;
  SELECT stock INTO existencia FROM producto WHERE id_producto = NEW.id_producto FOR UPDATE;
  IF existencia < NEW.cantidad_articulo THEN
    RAISE EXCEPTION 'Stock insuficiente del producto %', NEW.id_producto;
  END IF;
  UPDATE producto SET stock = stock - NEW.cantidad_articulo WHERE id_producto = NEW.id_producto;
  IF existencia - NEW.cantidad_articulo < 3 THEN
    RAISE WARNING 'Alerta: el producto % tiene % unidades', NEW.id_producto, existencia - NEW.cantidad_articulo;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_total() RETURNS trigger AS $$
BEGIN
  UPDATE venta
  SET total_venta = (SELECT SUM(pago_por_articulo) FROM venta_producto WHERE num_venta = NEW.num_venta)
  WHERE num_venta = NEW.num_venta;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_stock BEFORE INSERT ON venta_producto
FOR EACH ROW EXECUTE FUNCTION fn_stock();

CREATE TRIGGER tr_total AFTER INSERT ON venta_producto
FOR EACH ROW EXECUTE FUNCTION fn_total();

-- Las consultas por periodo filtran por fecha_venta, por eso se indexa esa columna.
CREATE INDEX idx_venta_fecha ON venta (fecha_venta);
