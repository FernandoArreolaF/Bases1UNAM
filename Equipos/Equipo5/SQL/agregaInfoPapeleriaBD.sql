-- ============================================================================
-- SCRIPT DE POBLADO DE DATOS DE EJEMPLO - PAPELERIA
-- ============================================================================

BEGIN;

-- 1. PROVEEDORES Y TELÉFONOS MULTIVALUADOS
INSERT INTO proveedor (nombre, razon_social, estado, cp, colonia, calle, numero)
VALUES
    ('Papeleria Mayorista SA', 'Papeleria Mayorista SA de CV', 'CDMX', '06700', 'Roma Norte', 'Cordoba', '85'),
    ('Distribuidora Escolar del Valle', 'Distribuidora Escolar del Valle SA de CV', 'CDMX', '03100', 'Del Valle', 'Insurgentes Sur', '1420'),
    ('Regalos y Detalles Centro', 'Regalos y Detalles Centro SC', 'Estado de Mexico', '53100', 'Ciudad Satelite', 'Circuito Centro Comercial', '42'),
    ('Suministros de Oficina Norte', 'Suministros de Oficina Norte SA de CV', 'CDMX', '07300', 'Lindavista', 'Montevideo', '310'),
    ('Arte y Manualidades Coyoacan', 'Arte y Manualidades Coyoacan SA', 'CDMX', '04000', 'Coyoacan Centro', 'Centenario', '19'),
    ('Impresos y Consumibles Sur', 'Impresos y Consumibles Sur SA de CV', 'CDMX', '14000', 'Tlalpan Centro', 'San Fernando', '204');

INSERT INTO proveedor_telefono (id_proveedor, telefono)
VALUES
    (1, '5551234567'),
    (1, '5559876543'),
    (1, '5551122334'),
    (2, '5554443322'),
    (2, '5554443323'),
    (3, '5557778899'),
    (4, '5552211009'),
    (5, '5556655443'),
    (6, '5558899001');


-- 2. CLIENTES
INSERT INTO cliente (nombre, rfc, estado, cp, colonia, calle, numero, email)
VALUES
    ('Juan Perez', 'PEPJ900101AB1', 'CDMX', '04510', 'Copilco', 'Eje 10 Sur', '120', 'juan.perez@correo.com'),
    ('Maria Lopez', 'LOPM950512CD2', 'CDMX', '04360', 'Pedregal de Santo Domingo', 'Reyna', '44', 'maria.lopez@correo.com'),
    ('Carlos Ramirez', 'RACC881120EF3', 'CDMX', '01000', 'San Angel', 'Revolucion', '910', 'carlos.ramirez@correo.com'),
    ('Ana Sofia Herrera', 'HEHA980315GH4', 'CDMX', '04500', 'Universidad Nacional', 'Delfin Madrigal', '78', 'ana.herrera@correo.com'),
    ('Luis Fernando Castro', 'CACL850702IJ5', 'CDMX', '03020', 'Narvarte', 'Luz Savinon', '512', 'luis.castro@correo.com'),
    ('Valeria Mendoza', 'MEPV010924KL6', 'Estado de Mexico', '53390', 'Naucalpan Centro', '16 de Septiembre', '205', 'valeria.mendoza@correo.com'),
    ('Diego Alejandro Ortiz', 'OIOD921211MN7', 'CDMX', '06100', 'Condesa', 'Juan Escutia', '63', 'diego.ortiz@correo.com'),
    ('Camila Navarro', 'NACC990630OP8', 'CDMX', '04100', 'Del Carmen', 'Higuera', '18', 'camila.navarro@correo.com'),
    ('Ricardo Morales', 'MOCR870418QR9', 'CDMX', '09300', 'Escuadron 201', 'Purisima', '308', 'ricardo.morales@correo.com'),
    ('Fernanda Delgado', 'DELF960829ST1', 'CDMX', '11560', 'Polanco', 'Ejercito Nacional', '450', 'fernanda.delgado@correo.com');


-- 3. PRODUCTOS (16 productos)
--    NOTA: NO se inserta en `stock` manualmente; el trigger `trg_crear_stock`
--    crea automáticamente la fila en `stock` con cantidad_actual = 0.
--    Se incluye el producto 16 sin compras posteriores para probar casos borde.
INSERT INTO producto (cod_barras, nombre, marca, descripcion, precio_venta, url_foto, unidad_de_medida, categoria, stock_minimo)
VALUES
    ('750111100001', 'Cuaderno profesional rayado', 'Scribe', 'Cuaderno cosido 100 hojas', 45.00, NULL, 'pieza', 'Cuadernos', 3),
    ('750111100002', 'Lapiz adhesivo 21g', 'Pritt', 'Barra adhesiva blanca', 22.00, NULL, 'pieza', 'Pegamentos', 3),
    ('750111100003', 'Boligrafo punto fino negro', 'BIC', 'Tinta negra secado rapido', 12.00, NULL, 'pieza', 'Boligrafos', 3),
    ('750111100004', 'Paquete hojas blancas carta', 'HP', 'Paquete de 500 hojas bond 75g', 110.00, NULL, 'paquete', 'Papeleria', 3),
    ('750111100005', 'Juego geometrico 30cm', 'Maped', 'Regla, escuadra, cartabon y transportador', 55.00, NULL, 'pieza', 'Geometria', 3),
    ('750111100006', 'Taza ceramica regalo', 'ArtEscolar', 'Taza estampada para regalo', 85.00, NULL, 'pieza', 'Regalos', 3),
    ('750111100007', 'Marcatextos pastel amarillo', 'Stabilo', 'Resaltador punta cincel', 24.00, NULL, 'pieza', 'Resaltadores', 3),
    ('750111100008', 'Folder tamaño carta manila', 'Wilson Jones', 'Paquete de 25 folders manila', 68.00, NULL, 'paquete', 'Archivo', 3),
    ('750111100009', 'Cinta canela 48mm x 50m', 'Tesa', 'Cinta adhesiva para empaque', 28.00, NULL, 'pieza', 'Cintas', 3),
    ('750111100010', 'Tijeras escolares punta roma', 'Barrilito', 'Acero inoxidable mango ergonomico', 32.00, NULL, 'pieza', 'Corte', 3),
    ('750111100011', 'Caja colores madera 12 pzas', 'Prismacolor', 'Colores hexagonales larga duracion', 95.00, NULL, 'caja', 'Colores', 3),
    ('750111100012', 'Engrapadora metalica estandar', 'Bostitch', 'Capacidad 20 hojas', 125.00, NULL, 'pieza', 'Oficina', 3),
    ('750111100013', 'Block notas adhesivas 3x3', 'Post-it', 'Paquete con 12 blocks amarillos', 135.00, NULL, 'paquete', 'Oficina', 3),
    ('750111100014', 'Bolsa regalo mediana kraft', 'RegalosMX', 'Bolsa decorativa con asa', 18.00, NULL, 'pieza', 'Regalos', 3),
    ('750111100015', 'Corrector liquido tipo pluma', 'Pentel', 'Punta metalica 8ml', 36.00, NULL, 'pieza', 'Correccion', 4),
    ('750111100016', 'Compas de precision metalico', 'Staedtler', 'Incluye estuche y repuestos', 79.00, NULL, 'pieza', 'Geometria', 3);


-- 4. SERVICIOS Y TARIFAS (servicio_tarifa)
--    Incluye:
--      * Servicios con 1 tarifa (ej. id 1, 3, 4, 5)
--      * Servicio con varias tarifas (id 2: 6.00 y 10.00 -> requiere especificar tarifa_aplicada)
--      * Servicio sin tarifas registradas (id 6: tarifa 0.00)
INSERT INTO servicio (nombre, categoria, genera_comision, comision)
VALUES
    ('Copia e impresion B/N', 'Impresion blanco y negro', FALSE, 0.00),
    ('Impresion color laser', 'Impresion a color', TRUE, 3.00),
    ('Recarga tiempo aire', 'Recarga telefonica', TRUE, 2.00),
    ('Engargolado plastico carta', 'Engargolado tamaño carta', TRUE, 5.00),
    ('Enmicado termico carta', 'Enmicado credencial o carta', FALSE, 0.00),
    ('Escaneo de documentos', 'Digitalizacion', FALSE, 0.00);

INSERT INTO servicio_tarifa (id_servicio, tarifa)
VALUES
    (1, 2.00),
    (2, 6.00),
    (2, 10.00),
    (3, 50.00),
    (4, 35.00),
    (5, 15.00);


-- 5. COMPRAS EN DISTINTOS DÍAS (8 compras)
--    Permiten probar historial de costos (ej. producto 1 cambia de $24.00 a $26.50
--    en distintas fechas; producto 3 cambia de $5.50 a $6.00).
INSERT INTO compra (id_proveedor, fecha_compra)
VALUES
    (1, CURRENT_DATE - INTERVAL '7 days'),
    (2, CURRENT_DATE - INTERVAL '6 days'),
    (4, CURRENT_DATE - INTERVAL '5 days'),
    (3, CURRENT_DATE - INTERVAL '4 days'),
    (5, CURRENT_DATE - INTERVAL '3 days'),
    (1, CURRENT_DATE - INTERVAL '2 days'),
    (6, CURRENT_DATE - INTERVAL '1 day'),
    (2, CURRENT_DATE);

-- Compra 1 (hace 7 días)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (1, 1, 40, 24.00),
    (1, 3, 70, 5.50),
    (1, 7, 25, 12.00);

-- Compra 2 (hace 6 días)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (2, 2, 22, 11.50),
    (2, 4, 20, 72.00),
    (2, 5, 12, 28.00);

-- Compra 3 (hace 5 días)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (3, 8, 16, 42.00),
    (3, 12, 10, 78.00),
    (3, 13, 12, 88.00);

-- Compra 4 (hace 4 días)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (4, 6, 8, 45.00),
    (4, 14, 24, 8.50);

-- Compra 5 (hace 3 días)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (5, 10, 15, 16.00),
    (5, 11, 18, 55.00);

-- Compra 6 (hace 2 días): actualiza costo de prod 1 a $26.50 y prod 3 a $6.00
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (6, 9, 20, 15.00),
    (6, 1, 25, 26.50),
    (6, 3, 30, 6.00);

-- Compra 7 (ayer)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (7, 15, 14, 19.00),
    (7, 4, 10, 74.00);

-- Compra 8 (hoy)
INSERT INTO detalle_compra (id_compra, id_producto, cantidad, p_unitario_compra)
VALUES
    (8, 2, 10, 12.00),
    (8, 7, 12, 12.50);


-- 6. VENTAS EN VARIOS DÍAS (VENT-001 a VENT-012)
--    * Se omiten `subtotal_articulo`, `tarifa_aplicada`, `comision_aplicada`,
--      `importe_cobrado` y `total_venta` (o se pasan NULL en precio_unitario_venta)
--      para que los triggers los calculen automáticamente.
--    * Deja productos en 'Bajo stock' (1 o 2 unidades) y otros en 'No disponible' (0).
--    * Incluye una venta sin cliente (id_cliente = NULL) por la cardinalidad (0,1).

-- VENT-001 (hace 6 días)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (1, CURRENT_TIMESTAMP - INTERVAL '6 days');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-001', 1, 12, NULL),
    ('VENT-001', 3, 25, NULL),
    ('VENT-001', 4, 5, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-001', 1, 16.00, NULL, 0, 0);

-- VENT-002 (hace 5 días)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (4, CURRENT_TIMESTAMP - INTERVAL '5 days');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-002', 7, 10, NULL),
    ('VENT-002', 5, 6, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-002', 2, 18.00, 6.00, 0, 0);

-- VENT-003 (hace 4 días) -> prod 13 baja de 12 a 2 (Bajo stock < 3)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (2, CURRENT_TIMESTAMP - INTERVAL '4 days');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-003', 8, 7, NULL),
    ('VENT-003', 13, 10, NULL),
    ('VENT-003', 2, 8, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-003', 4, 35.00, NULL, 0, 0);

-- VENT-004 (hace 3 días) -> prod 12 baja de 10 a 1 (Bajo stock < 3)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (3, CURRENT_TIMESTAMP - INTERVAL '3 days');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-004', 6, 5, NULL),
    ('VENT-004', 14, 10, NULL),
    ('VENT-004', 12, 9, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-004', 3, 50.00, NULL, 0, 0);

-- VENT-005 (hace 3 días - segunda venta del día)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (5, CURRENT_TIMESTAMP - INTERVAL '3 days' + INTERVAL '3 hours');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-005', 1, 14, NULL),
    ('VENT-005', 3, 20, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-005', 5, 15.00, NULL, 0, 0);

-- VENT-006 (hace 2 días)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (6, CURRENT_TIMESTAMP - INTERVAL '2 days');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-006', 10, 8, NULL),
    ('VENT-006', 11, 9, NULL),
    ('VENT-006', 7, 8, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-006', 2, 20.00, 10.00, 0, 0);

-- VENT-007 (ayer)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (7, CURRENT_TIMESTAMP - INTERVAL '1 day');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-007', 9, 10, NULL),
    ('VENT-007', 4, 9, NULL),
    ('VENT-007', 15, 11, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-007', 1, 24.00, NULL, 0, 0);

-- VENT-008 (ayer + 2h) -> prod 6 llega a 0 (5 + 3 = 8 de 8) y prod 5 llega a 0 (6 + 6 = 12 de 12)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (8, CURRENT_TIMESTAMP - INTERVAL '1 day' + INTERVAL '2 hours');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-008', 6, 3, NULL),
    ('VENT-008', 5, 6, NULL),
    ('VENT-008', 1, 15, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-008', 6, 20.00, 0.00, 0, 0);

-- VENT-009 (hoy - hace 4 horas)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (9, CURRENT_TIMESTAMP - INTERVAL '4 hours');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-009', 3, 18, NULL),
    ('VENT-009', 11, 5, NULL),
    ('VENT-009', 8, 6, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-009', 3, 50.00, NULL, 0, 0);

-- VENT-010 (hoy - hace 2 horas)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (10, CURRENT_TIMESTAMP - INTERVAL '2 hours');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-010', 1, 10, NULL),
    ('VENT-010', 10, 4, NULL),
    ('VENT-010', 14, 10, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-010', 2, 12.00, 6.00, 0, 0);

-- VENT-011 (hoy - hace 1 hora, venta sin cliente registrado: id_cliente NULL)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour');
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-011', 2, 18, NULL),
    ('VENT-011', 9, 7, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-011', 5, 15.00, NULL, 0, 0);

-- VENT-012 (hoy - ahora)
INSERT INTO venta (id_cliente, fecha_venta) VALUES (1, CURRENT_TIMESTAMP);
INSERT INTO detalle_venta_producto (numero_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    ('VENT-012', 7, 15, NULL),
    ('VENT-012', 4, 8, NULL);
INSERT INTO detalle_venta_servicio (numero_venta, id_servicio, monto, tarifa_aplicada, comision_aplicada, importe_cobrado) VALUES
    ('VENT-012', 4, 35.00, NULL, 0, 0);

COMMIT;


-- 7. CONSULTAS DE VERIFICACIÓN Y EVIDENCIA

-- Vistas principales para Power BI
SELECT * FROM vista_dash_ventas_vs_ganancia;
SELECT * FROM vista_dash_top10_productos;
SELECT * FROM vista_dash_stock_critico;

-- Vista de factura de compra y bajo stock
SELECT * FROM vista_factura_compra WHERE id_compra = 1;
SELECT * FROM vista_productos_bajo_stock ORDER BY id_producto;

-- Estado actual del inventario completo
SELECT
    p.id_producto,
    p.cod_barras,
    p.nombre,
    p.precio_venta,
    s.cantidad_actual,
    p.stock_minimo,
    fn_costo_unitario(p.id_producto, CURRENT_DATE) AS costo_actual,
    fn_utilidad_por_codigo(p.cod_barras) AS utilidad_actual
FROM producto p
JOIN stock s ON s.id_producto = p.id_producto
ORDER BY p.id_producto;

-- Ventas y ganancia en un rango de fechas (últimos 7 días)
SELECT * FROM fn_ventas_y_ganancia_rango((CURRENT_DATE - INTERVAL '7 days')::DATE, CURRENT_DATE);