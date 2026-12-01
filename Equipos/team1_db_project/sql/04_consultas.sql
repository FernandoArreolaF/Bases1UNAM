-- Consultas de verificación

-- Consultar todas las facturas
SELECT * FROM factura_venta
ORDER BY folio_venta, id_producto;

-- Consultar solamente la primera factura
SELECT * FROM factura_venta
WHERE folio_venta = 'VENT-001';

-- Consultar el resumen de todas las ventas
SELECT DISTINCT
    folio_venta,
    fecha_venta,
    nombre_cliente,
    total_venta
FROM factura_venta
ORDER BY fecha_venta;

-- Consultar productos con menos de 3 unidades
SELECT
    p.id_producto,
    p.nombre,
    p.marca,
    i.codigo_barras,
    i.stock
FROM producto p
INNER JOIN inventario i
    ON p.codigo_barras = i.codigo_barras
WHERE i.stock < 3;

-- Consultar la utilidad de un producto por código de barras
SELECT
    p.nombre,
    i.codigo_barras,
    p.precio AS precio_venta,
    i.precio_compra,
    (p.precio - i.precio_compra) AS utilidad_unitaria
FROM producto p
INNER JOIN inventario i
    ON p.codigo_barras = i.codigo_barras
WHERE i.codigo_barras = '7501234500011';

-- Consultar ventas y ganancias por fecha
SELECT
    v.fecha_venta,
    SUM(d.precio_total_art) AS total_vendido,
    SUM((d.precio_unitario - i.precio_compra) * d.cantidad_articulo) AS ganancia
FROM venta v
INNER JOIN detalle_venta d
    ON v.num_venta = d.num_venta
INNER JOIN inventario i
    ON d.codigo_barras = i.codigo_barras
WHERE v.fecha_venta BETWEEN '2026-11-17' AND '2026-11-30'
GROUP BY v.fecha_venta
ORDER BY v.fecha_venta;

SELECT * FROM fn_ventas_periodo('2026-11-30');

SELECT * FROM fn_ventas_periodo('2026-11-17', '2026-11-30');

SELECT * FROM v_bajo_stock;

SELECT fn_utilidad('7501234500011');

BEGIN;
INSERT INTO venta (id_cliente) VALUES (1);
INSERT INTO detalle_venta (num_venta, codigo_barras, cantidad_articulo)
VALUES
('VENT-065', '7501234500011', 1),
('VENT-065', '7501234500110', 1);
COMMIT;

BEGIN;
INSERT INTO venta (id_cliente) VALUES (1);
INSERT INTO detalle_venta (num_venta, codigo_barras, cantidad_articulo)
VALUES
('VENT-066', '7501234500011', 1),
('VENT-066', '7501234500080', 1);
COMMIT;

SELECT * FROM v_ventas_diarias;

SELECT * FROM v_top_productos;

SELECT * FROM v_ventas_categoria;

SELECT * FROM fn_ventas_categoria('2026-11-17', '2026-11-30');

SELECT * FROM v_resurtido;
