

-- REQUERIMIENTO 1: factura por venta
SELECT * FROM vista_factura WHERE num_venta = 'VENT-001';
SELECT * FROM vista_factura WHERE num_venta = 'VENT-004';

-- REQUERIMIENTO 2: ventas y ganancia por periodo
SELECT * FROM ventas_ganancia_periodo('2026-11-01', '2026-11-07');
SELECT * FROM ventas_ganancia_periodo('2026-11-01', '2026-11-30');
SELECT * FROM ventas_ganancia_periodo('2026-01-01', '2026-01-31');

-- REQUERIMIENTO 2: utilidad por codigo de barras
SELECT utilidad_producto('7501000000035') AS utilidad_taza;
SELECT utilidad_producto('0000000000000') AS codigo_inexistente;

-- REQUERIMIENTO 3: el trigger descuenta stock y calcula el total
-- Venta de 3 gomas (producto 1, stock 45): debe quedar en 42 y el total en 7.02
BEGIN;
SELECT stock AS stock_antes FROM producto WHERE id_producto = 1;
INSERT INTO venta (num_venta, fecha_venta, id_cliente) VALUES ('PRUEBA-01', '2026-11-25', 2);
INSERT INTO venta_producto (num_venta, id_producto, cantidad_articulo, precio_unitario)
VALUES ('PRUEBA-01', 1, 3, 2.34);
SELECT stock AS stock_despues FROM producto WHERE id_producto = 1;
SELECT num_venta, total_venta FROM venta WHERE num_venta = 'PRUEBA-01';
ROLLBACK;

-- REQUERIMIENTO 3: stock insuficiente cancela la venta
-- Calculadora (producto 11) con 3 piezas; se piden 5
BEGIN;
UPDATE producto SET stock = 3 WHERE id_producto = 11;
DO $$
BEGIN
  INSERT INTO venta (num_venta, fecha_venta, id_cliente) VALUES ('PRUEBA-02', '2026-11-26', 3);
  INSERT INTO venta_producto (num_venta, id_producto, cantidad_articulo, precio_unitario)
  VALUES ('PRUEBA-02', 11, 5, 289.00);
  RAISE NOTICE 'ERROR EN LA PRUEBA: la venta NO debio permitirse';
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'CORRECTO: venta cancelada -> %', SQLERRM;
END $$;
SELECT stock AS stock_sigue_en_3 FROM producto WHERE id_producto = 11;
SELECT COUNT(*) AS ventas_prueba_02 FROM venta WHERE num_venta = 'PRUEBA-02';
ROLLBACK;

-- REQUERIMIENTO 4: alerta cuando el stock queda menor a 3
-- Calculadora con 3 piezas; se vende 1 y debe quedar en 2 con la alerta
BEGIN;
UPDATE producto SET stock = 3 WHERE id_producto = 11;
INSERT INTO venta (num_venta, fecha_venta, id_cliente) VALUES ('PRUEBA-03', '2026-11-27', 1);
INSERT INTO venta_producto (num_venta, id_producto, cantidad_articulo, precio_unitario)
VALUES ('PRUEBA-03', 11, 1, 289.00);
SELECT stock AS stock_despues_alerta FROM producto WHERE id_producto = 11;
ROLLBACK;

-- REQUERIMIENTO 3: el total de cada venta es la suma de sus articulos (todas deben dar OK)
SELECT v.num_venta,
       CASE WHEN v.total_venta = SUM(vp.pago_por_articulo) THEN 'OK' ELSE 'MAL' END AS total_correcto
FROM venta v JOIN venta_producto vp ON vp.num_venta = v.num_venta
GROUP BY v.num_venta, v.total_venta
ORDER BY v.num_venta;

-- Ventas sin articulos (esperado: 0)
SELECT COUNT(*) AS ventas_sin_articulos
FROM venta v WHERE NOT EXISTS (SELECT 1 FROM venta_producto vp WHERE vp.num_venta = v.num_venta);

-- DASHBOARD: las tres vistas
SELECT * FROM v_dash_ventas_dia;
SELECT * FROM v_dash_top10;
SELECT * FROM v_dash_bajo_stock;