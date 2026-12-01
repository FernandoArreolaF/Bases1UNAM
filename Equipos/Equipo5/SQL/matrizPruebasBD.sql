-- ==============================
-- Script para matriz de prueas
-- ==============================

-- CP01
SELECT numero_venta, id_cliente, fecha_venta, total_venta
FROM venta
ORDER BY numero_venta;

-- CP02
SELECT 'proveedor' AS tabla, COUNT(*) AS total FROM proveedor
UNION ALL SELECT 'proveedor_telefono', COUNT(*) FROM proveedor_telefono
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'producto', COUNT(*) FROM producto
UNION ALL SELECT 'stock', COUNT(*) FROM stock
UNION ALL SELECT 'servicio', COUNT(*) FROM servicio
UNION ALL SELECT 'servicio_tarifa', COUNT(*) FROM servicio_tarifa
UNION ALL SELECT 'compra', COUNT(*) FROM compra
UNION ALL SELECT 'detalle_compra', COUNT(*) FROM detalle_compra
UNION ALL SELECT 'venta', COUNT(*) FROM venta
UNION ALL SELECT 'detalle_venta_producto', COUNT(*) FROM detalle_venta_producto
UNION ALL SELECT 'detalle_venta_servicio', COUNT(*) FROM detalle_venta_servicio;

SELECT p.id_producto, p.cod_barras, p.nombre, s.cantidad_actual, p.stock_minimo
FROM producto p
JOIN stock s ON s.id_producto = p.id_producto
ORDER BY p.id_producto;

-- CP03
SELECT *
FROM vista_factura_compra
WHERE id_compra = 1;

-- CP04
SELECT *
FROM vista_dash_ventas_vs_ganancia;

SELECT *
FROM fn_ventas_y_ganancia_rango((CURRENT_DATE - INTERVAL '7 days')::DATE, CURRENT_DATE);

-- CP05
BEGIN;

SELECT numero_venta, total_venta
FROM venta
WHERE numero_venta = 'VENT-001';

SELECT id_producto, cantidad_actual
FROM stock
WHERE id_producto IN (1, 3);

UPDATE detalle_venta_producto
SET cantidad = 5
WHERE numero_venta = 'VENT-001' AND id_producto = 1;

DELETE FROM detalle_venta_producto
WHERE numero_venta = 'VENT-001' AND id_producto = 3;

SELECT numero_venta, total_venta
FROM venta
WHERE numero_venta = 'VENT-001';

SELECT id_producto, cantidad_actual
FROM stock
WHERE id_producto IN (1, 3);

ROLLBACK;

-- CP06
BEGIN;

INSERT INTO venta (id_cliente) VALUES (1);

INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta)
VALUES ('VENT-013', 6, 2, NULL);

ROLLBACK;

-- CP07
BEGIN;

SELECT p.id_producto, p.nombre, s.cantidad_actual, p.stock_minimo
FROM producto p
JOIN stock s ON s.id_producto = p.id_producto
WHERE p.id_producto = 1;

INSERT INTO venta (id_cliente) VALUES (1);

-- Ajusta la cantidad si el producto 1 tiene menos de 13 unidades en tu base actual
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta)
VALUES ('VENT-013', 1, 13, NULL);

SELECT p.id_producto, p.nombre, s.cantidad_actual, p.stock_minimo
FROM producto p
JOIN stock s ON s.id_producto = p.id_producto
WHERE p.id_producto = 1;

ROLLBACK;

-- CP08
SELECT *
FROM vista_dash_stock_critico
ORDER BY cantidad_actual ASC, cod_barras;

-- CP09
SELECT '750111100001' AS codigo, fn_utilidad_por_codigo('750111100001') AS utilidad
UNION ALL
SELECT '750111100016' AS codigo, fn_utilidad_por_codigo('750111100016') AS utilidad;

-- Excepción
SELECT fn_utilidad_por_codigo('999999999999');

-- CP10
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM venta
WHERE fecha_venta >= CURRENT_DATE - INTERVAL '3 days';

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM producto
WHERE cod_barras = '750111100001';

SELECT *
FROM vista_dash_top10_productos;


-- Verificacion final
SELECT COUNT(*) AS total_ventas FROM venta;