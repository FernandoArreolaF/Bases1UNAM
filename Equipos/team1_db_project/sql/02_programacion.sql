-- Triggers

CREATE OR REPLACE FUNCTION calcular_importe_articulo()
RETURNS TRIGGER AS $$
BEGIN
    SELECT p.precio, i.precio_compra
    INTO NEW.precio_unitario, NEW.costo_unitario
    FROM producto p
    INNER JOIN inventario i
        ON p.codigo_barras = i.codigo_barras
    WHERE p.codigo_barras = NEW.codigo_barras;

    IF NEW.precio_unitario IS NULL THEN
        RAISE EXCEPTION
            'No existe el producto con código de barras %',
            NEW.codigo_barras;
    END IF;

    NEW.precio_total_art := NEW.cantidad_articulo * NEW.precio_unitario;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calcular_importe_articulo
BEFORE INSERT ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION calcular_importe_articulo();

CREATE OR REPLACE FUNCTION fn_control_stock()
RETURNS TRIGGER AS $$
DECLARE
    v_stock INT;
BEGIN
    SELECT stock
    INTO v_stock
    FROM inventario
    WHERE codigo_barras = NEW.codigo_barras;

    IF v_stock < NEW.cantidad_articulo THEN
        RAISE EXCEPTION 'Stock insuficiente (Disponible: %)', v_stock;
    END IF;

    UPDATE inventario
    SET stock = stock - NEW.cantidad_articulo
    WHERE codigo_barras = NEW.codigo_barras;

    IF (v_stock - NEW.cantidad_articulo) < 3 THEN
        RAISE NOTICE 'ALERTA: Stock bajo (% unidades restantes)', (v_stock - NEW.cantidad_articulo);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_control_stock
BEFORE INSERT ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_control_stock();

CREATE OR REPLACE FUNCTION actualizar_total_venta()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE venta
    SET cantidad_total = cantidad_total + NEW.precio_total_art
    WHERE num_venta = NEW.num_venta;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_actualizar_total_venta
AFTER INSERT ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION actualizar_total_venta();

-- Vista factura
CREATE OR REPLACE VIEW factura_venta AS
WITH totales AS (
    SELECT
        num_venta,
        SUM(precio_total_art) AS total_venta
    FROM detalle_venta
    GROUP BY num_venta
)
SELECT
    v.num_venta AS folio_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre_cliente,
    c.rfc,
    CONCAT_WS(', ', c.calle, 'No. ' || c.num_calle, c.colonia, c.estado, 'CP ' || c.cp) AS domicilio_cliente,
    p.id_producto,
    p.nombre AS nombre_producto,
    p.marca,
    p.codigo_barras,
    d.cantidad_articulo,
    d.precio_unitario,
    d.precio_total_art AS importe_articulo,
    COALESCE(t.total_venta, 0)::DECIMAL(10,2) AS total_venta
FROM venta v
INNER JOIN cliente c
    ON v.id_cliente = c.id_cliente
LEFT JOIN detalle_venta d
    ON v.num_venta = d.num_venta
LEFT JOIN producto p
    ON d.codigo_barras = p.codigo_barras
LEFT JOIN totales t
    ON v.num_venta = t.num_venta;

CREATE OR REPLACE FUNCTION fn_ventas_periodo(inicio DATE, fin DATE DEFAULT NULL)
RETURNS TABLE (total_vendido NUMERIC, ganancia NUMERIC) AS $$
BEGIN
    IF fin IS NULL THEN
        fin := inicio;
    END IF;

    RETURN QUERY
    SELECT
        COALESCE(SUM(d.precio_total_art), 0),
        COALESCE(SUM((d.precio_unitario - d.costo_unitario) * d.cantidad_articulo), 0)
    FROM venta v
    INNER JOIN detalle_venta d
        ON v.num_venta = d.num_venta
    WHERE v.fecha_venta BETWEEN inicio AND fin;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE VIEW v_bajo_stock AS
SELECT
    p.nombre AS producto,
    i.stock
FROM producto p
INNER JOIN inventario i
    ON p.codigo_barras = i.codigo_barras
WHERE i.stock < 3
ORDER BY i.stock;

CREATE OR REPLACE FUNCTION fn_utilidad(p_codigo VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    v_utilidad NUMERIC;
BEGIN
    SELECT p.precio - i.precio_compra
    INTO v_utilidad
    FROM producto p
    INNER JOIN inventario i
        ON p.codigo_barras = i.codigo_barras
    WHERE i.codigo_barras = p_codigo;

    RETURN v_utilidad;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE VIEW v_ventas_diarias AS
SELECT
    v.fecha_venta,
    SUM(d.precio_total_art) AS total_vendido,
    SUM((d.precio_unitario - d.costo_unitario) * d.cantidad_articulo) AS ganancia
FROM venta v
INNER JOIN detalle_venta d
    ON v.num_venta = d.num_venta
GROUP BY v.fecha_venta
ORDER BY v.fecha_venta;

CREATE OR REPLACE VIEW v_top_productos AS
SELECT
    p.nombre AS producto,
    SUM(d.cantidad_articulo) AS unidades_vendidas
FROM detalle_venta d
INNER JOIN producto p
    ON d.codigo_barras = p.codigo_barras
GROUP BY p.nombre
ORDER BY unidades_vendidas DESC
LIMIT 10;

CREATE OR REPLACE VIEW v_ventas_categoria AS
SELECT
    v.fecha_venta,
    c.nombre_categoria,
    SUM(d.precio_total_art) AS total_vendido,
    SUM(d.cantidad_articulo) AS unidades
FROM venta v
INNER JOIN detalle_venta d
    ON v.num_venta = d.num_venta
INNER JOIN producto p
    ON d.codigo_barras = p.codigo_barras
INNER JOIN categoria c
    ON p.id_categoria = c.id_categoria
GROUP BY v.fecha_venta, c.nombre_categoria
ORDER BY v.fecha_venta;

CREATE OR REPLACE FUNCTION fn_ventas_categoria(inicio DATE, fin DATE)
RETURNS TABLE (nombre_categoria VARCHAR, total_vendido NUMERIC, unidades NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT
        vc.nombre_categoria,
        SUM(vc.total_vendido),
        SUM(vc.unidades)
    FROM v_ventas_categoria vc
    WHERE vc.fecha_venta BETWEEN inicio AND fin
    GROUP BY vc.nombre_categoria;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE VIEW v_resurtido AS
SELECT
    p.nombre AS producto,
    i.stock,
    pr.razon_social,
    pr.nombre,
    t.telefono
FROM producto p
INNER JOIN inventario i
    ON p.codigo_barras = i.codigo_barras
INNER JOIN surte s
    ON i.codigo_barras = s.codigo_barras
INNER JOIN proveedor pr
    ON s.id_proveedor = pr.id_proveedor
LEFT JOIN telefono_proveedor t
    ON pr.id_proveedor = t.id_proveedor
WHERE i.stock < 3
ORDER BY i.stock;
