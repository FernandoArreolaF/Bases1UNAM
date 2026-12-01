-- ============================================================================
-- REGLAS DE NEGOCIO - PROYECTO FINAL BASES DE DATOS (2027-1)
-- Triggers, funciones, vistas e índices
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0. LIMPIEZA (permite volver a ejecutar este script)
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS vista_dash_stock_critico        CASCADE;
DROP VIEW IF EXISTS vista_dash_top10_productos      CASCADE;
DROP VIEW IF EXISTS vista_dash_ventas_vs_ganancia   CASCADE;
DROP VIEW IF EXISTS vista_productos_bajo_stock      CASCADE;
DROP VIEW IF EXISTS vista_factura_compra            CASCADE;

DROP FUNCTION IF EXISTS fn_ventas_y_ganancia_rango(DATE, DATE) CASCADE;
DROP FUNCTION IF EXISTS fn_utilidad_por_codigo(VARCHAR)        CASCADE;
DROP FUNCTION IF EXISTS fn_costo_unitario(INT, DATE)           CASCADE;
DROP FUNCTION IF EXISTS fn_total_venta_prod()                  CASCADE;  -- versión anterior
DROP FUNCTION IF EXISTS fn_total_venta_serv()                  CASCADE;  -- versión anterior
DROP FUNCTION IF EXISTS fn_total_venta()                       CASCADE;
DROP FUNCTION IF EXISTS fn_recalcular_total_venta(VARCHAR)     CASCADE;
DROP FUNCTION IF EXISTS fn_venta_servicio()                    CASCADE;
DROP FUNCTION IF EXISTS fn_venta_producto()                    CASCADE;
DROP FUNCTION IF EXISTS fn_total_compra()                      CASCADE;
DROP FUNCTION IF EXISTS fn_recalcular_total_compra(INT)        CASCADE;
DROP FUNCTION IF EXISTS fn_compra_detalle()                    CASCADE;
DROP FUNCTION IF EXISTS fn_crear_stock()                       CASCADE;


-- ============================================================================
-- 1. STOCK AUTOMÁTICO (cumple el (1,1) de la relación Posee)
-- ============================================================================

-- Cada producto nuevo nace con su fila en stock (cantidad 0)
CREATE FUNCTION fn_crear_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO stock (id_producto) VALUES (NEW.id_producto);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_crear_stock
AFTER INSERT ON producto
FOR EACH ROW
EXECUTE FUNCTION fn_crear_stock();

-- Rellena stock para productos que ya existieran antes del trigger
INSERT INTO stock (id_producto)
SELECT id_producto FROM producto
ON CONFLICT (id_producto) DO NOTHING;


-- ============================================================================
-- 2. TRIGGERS DE COMPRAS
-- ============================================================================

-- Calcula el subtotal del renglón y mantiene el stock sincronizado en
-- INSERT, UPDATE y DELETE de detalle_compra.
-- (Si el stock quedara negativo, falla chk_stock_no_negativo.)
CREATE FUNCTION fn_compra_detalle()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        UPDATE stock
        SET cantidad_actual = cantidad_actual - OLD.cantidad
        WHERE id_producto = OLD.id_producto;
        RETURN OLD;
    END IF;

    NEW.subtotal_compra := NEW.cantidad * NEW.p_unitario_compra;

    IF TG_OP = 'INSERT' THEN
        UPDATE stock
        SET cantidad_actual = cantidad_actual + NEW.cantidad
        WHERE id_producto = NEW.id_producto;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'El producto % no tiene registro en stock', NEW.id_producto;
        END IF;

    ELSE  -- UPDATE
        IF OLD.id_producto = NEW.id_producto THEN
            UPDATE stock
            SET cantidad_actual = cantidad_actual + (NEW.cantidad - OLD.cantidad)
            WHERE id_producto = NEW.id_producto;
        ELSE
            UPDATE stock
            SET cantidad_actual = cantidad_actual - OLD.cantidad
            WHERE id_producto = OLD.id_producto;

            UPDATE stock
            SET cantidad_actual = cantidad_actual + NEW.cantidad
            WHERE id_producto = NEW.id_producto;

            IF NOT FOUND THEN
                RAISE EXCEPTION 'El producto % no tiene registro en stock', NEW.id_producto;
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_compra_detalle
BEFORE INSERT OR UPDATE OR DELETE ON detalle_compra
FOR EACH ROW
EXECUTE FUNCTION fn_compra_detalle();


-- Recalcula total_compra sumando los detalles de una compra
CREATE FUNCTION fn_recalcular_total_compra(p_id_compra INT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE compra
    SET total_compra = COALESCE((
        SELECT SUM(subtotal_compra)
        FROM detalle_compra
        WHERE id_compra = p_id_compra
    ), 0)
    WHERE id_compra = p_id_compra;
END;
$$;

CREATE FUNCTION fn_total_compra()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM fn_recalcular_total_compra(OLD.id_compra);
        RETURN OLD;
    END IF;

    PERFORM fn_recalcular_total_compra(NEW.id_compra);

    IF TG_OP = 'UPDATE' AND OLD.id_compra <> NEW.id_compra THEN
        PERFORM fn_recalcular_total_compra(OLD.id_compra);
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_total_compra
AFTER INSERT OR UPDATE OR DELETE ON detalle_compra
FOR EACH ROW
EXECUTE FUNCTION fn_total_compra();


-- ============================================================================
-- 3. TRIGGERS DE VENTAS
-- ============================================================================

-- Productos: toma el precio de producto si viene NULL, revisa stock (con
-- bloqueo de fila para evitar sobreventa concurrente), calcula el subtotal,
-- descuenta inventario y avisa si queda por debajo de stock_minimo.
-- En UPDATE/DELETE primero devuelve al stock lo que se había descontado.
CREATE FUNCTION fn_venta_producto()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INT;
    v_min   INT;
    v_nuevo INT;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        UPDATE stock
        SET cantidad_actual = cantidad_actual + OLD.cantidad
        WHERE id_producto = OLD.id_producto;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    -- Precio por defecto = precio de lista actual del producto
    IF NEW.precio_unitario_venta IS NULL THEN
        SELECT precio_venta INTO NEW.precio_unitario_venta
        FROM producto
        WHERE id_producto = NEW.id_producto;
    END IF;

    -- Existencia actual (bloquea la fila de stock hasta terminar la transacción)
    SELECT s.cantidad_actual, p.stock_minimo
    INTO v_stock, v_min
    FROM stock s
    JOIN producto p ON p.id_producto = s.id_producto
    WHERE s.id_producto = NEW.id_producto
    FOR UPDATE OF s;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto % no existe o no tiene registro en stock', NEW.id_producto;
    END IF;

    IF v_stock < NEW.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente o agotado para el producto % (disponible: %, solicitado: %)',
            NEW.id_producto, v_stock, NEW.cantidad;
    END IF;

    NEW.subtotal_articulo := NEW.cantidad * NEW.precio_unitario_venta;

    v_nuevo := v_stock - NEW.cantidad;

    UPDATE stock
    SET cantidad_actual = v_nuevo
    WHERE id_producto = NEW.id_producto;

    IF v_nuevo < v_min THEN
        RAISE NOTICE 'Alerta: el producto % tiene stock bajo (quedan %, mínimo %)',
            NEW.id_producto, v_nuevo, v_min;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_venta_producto
BEFORE INSERT OR UPDATE OR DELETE ON detalle_venta_producto
FOR EACH ROW
EXECUTE FUNCTION fn_venta_producto();


-- Servicios: valida la tarifa contra servicio_tarifa, aplica la comisión del
-- servicio y calcula importe_cobrado.
--   * tarifa_aplicada NULL  -> si el servicio tiene 0 tarifas usa 0;
--                              si tiene 1 usa esa; si tiene varias, error.
--   * tarifa_aplicada dada  -> debe existir en servicio_tarifa (o ser 0 si el
--                              servicio no tiene tarifas).
--   * comision_aplicada     -> siempre se toma de servicio (0 si no genera).
CREATE FUNCTION fn_venta_servicio()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_genera   BOOLEAN;
    v_comision NUMERIC;
    v_n_tarifas INT;
BEGIN
    SELECT genera_comision, comision
    INTO v_genera, v_comision
    FROM servicio
    WHERE id_servicio = NEW.id_servicio;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El servicio % no existe', NEW.id_servicio;
    END IF;

    NEW.comision_aplicada := CASE WHEN v_genera THEN v_comision ELSE 0 END;

    SELECT COUNT(*) INTO v_n_tarifas
    FROM servicio_tarifa
    WHERE id_servicio = NEW.id_servicio;

    IF NEW.tarifa_aplicada IS NULL THEN
        IF v_n_tarifas = 0 THEN
            NEW.tarifa_aplicada := 0;
        ELSIF v_n_tarifas = 1 THEN
            SELECT tarifa INTO NEW.tarifa_aplicada
            FROM servicio_tarifa
            WHERE id_servicio = NEW.id_servicio;
        ELSE
            RAISE EXCEPTION 'El servicio % tiene varias tarifas; indica tarifa_aplicada', NEW.id_servicio;
        END IF;
    ELSE
        IF v_n_tarifas = 0 THEN
            IF NEW.tarifa_aplicada <> 0 THEN
                RAISE EXCEPTION 'El servicio % no tiene tarifas registradas', NEW.id_servicio;
            END IF;
        ELSIF NOT EXISTS (
            SELECT 1 FROM servicio_tarifa
            WHERE id_servicio = NEW.id_servicio
              AND tarifa = NEW.tarifa_aplicada
        ) THEN
            RAISE EXCEPTION 'La tarifa % no es válida para el servicio %',
                NEW.tarifa_aplicada, NEW.id_servicio;
        END IF;
    END IF;

    NEW.importe_cobrado := NEW.monto + NEW.tarifa_aplicada + NEW.comision_aplicada;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_venta_servicio
BEFORE INSERT OR UPDATE ON detalle_venta_servicio
FOR EACH ROW
EXECUTE FUNCTION fn_venta_servicio();


-- total_venta = suma de productos + suma de servicios.
-- Una sola función sirve para las dos tablas de detalle.
CREATE FUNCTION fn_recalcular_total_venta(p_numero_venta VARCHAR)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE venta
    SET total_venta =
        COALESCE((SELECT SUM(subtotal_articulo) FROM detalle_venta_producto
                  WHERE numero_venta = p_numero_venta), 0)
        +
        COALESCE((SELECT SUM(importe_cobrado) FROM detalle_venta_servicio
                  WHERE numero_venta = p_numero_venta), 0)
    WHERE numero_venta = p_numero_venta;
END;
$$;

CREATE FUNCTION fn_total_venta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM fn_recalcular_total_venta(OLD.numero_venta);
        RETURN OLD;
    END IF;

    PERFORM fn_recalcular_total_venta(NEW.numero_venta);

    IF TG_OP = 'UPDATE' AND OLD.numero_venta <> NEW.numero_venta THEN
        PERFORM fn_recalcular_total_venta(OLD.numero_venta);
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_total_venta_prod
AFTER INSERT OR UPDATE OR DELETE ON detalle_venta_producto
FOR EACH ROW
EXECUTE FUNCTION fn_total_venta();

CREATE TRIGGER trg_total_venta_serv
AFTER INSERT OR UPDATE OR DELETE ON detalle_venta_servicio
FOR EACH ROW
EXECUTE FUNCTION fn_total_venta();


-- ============================================================================
-- 4. VISTAS: FACTURA DE COMPRA Y PRODUCTOS CON STOCK BAJO
-- ============================================================================

-- Datos de una compra como si fuera una factura (filtra por id_compra)
CREATE VIEW vista_factura_compra AS
SELECT
    c.id_compra,
    c.fecha_compra,
    prov.nombre       AS proveedor,
    prov.razon_social,
    prov.estado,
    prov.cp,
    prov.colonia,
    prov.calle,
    prov.numero,
    p.cod_barras,
    p.nombre          AS producto,
    dc.cantidad,
    dc.p_unitario_compra,
    dc.subtotal_compra,
    c.total_compra
FROM compra c
JOIN proveedor     prov ON c.id_proveedor = prov.id_proveedor
JOIN detalle_compra dc  ON c.id_compra    = dc.id_compra
JOIN producto       p   ON dc.id_producto = p.id_producto;


-- Productos con stock por debajo de su mínimo (por defecto, menos de 3)
CREATE VIEW vista_productos_bajo_stock AS
SELECT
    p.id_producto,
    p.cod_barras,
    p.nombre,
    s.cantidad_actual,
    p.stock_minimo
FROM producto p
JOIN stock s ON p.id_producto = s.id_producto
WHERE s.cantidad_actual < p.stock_minimo;


-- ============================================================================
-- 5. FUNCIONES: COSTO, UTILIDAD Y VENTAS/GANANCIA POR FECHA O RANGO
-- ============================================================================

-- Costo unitario de un producto: precio de la compra más reciente con
-- fecha_compra <= p_fecha (ordenada por fecha, no por id). Si p_fecha es NULL
-- usa la compra más reciente de todas. Si no hay compra anterior a p_fecha,
-- usa la más antigua. Devuelve NULL si el producto nunca se ha comprado.
CREATE FUNCTION fn_costo_unitario(p_id_producto INT, p_fecha DATE DEFAULT NULL)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_costo NUMERIC;
BEGIN
    SELECT dc.p_unitario_compra INTO v_costo
    FROM detalle_compra dc
    JOIN compra c ON c.id_compra = dc.id_compra
    WHERE dc.id_producto = p_id_producto
      AND (p_fecha IS NULL OR c.fecha_compra <= p_fecha)
    ORDER BY c.fecha_compra DESC, dc.id_detalle_compra DESC
    LIMIT 1;

    IF v_costo IS NULL AND p_fecha IS NOT NULL THEN
        SELECT dc.p_unitario_compra INTO v_costo
        FROM detalle_compra dc
        JOIN compra c ON c.id_compra = dc.id_compra
        WHERE dc.id_producto = p_id_producto
        ORDER BY c.fecha_compra ASC, dc.id_detalle_compra ASC
        LIMIT 1;
    END IF;

    RETURN v_costo;
END;
$$;


-- Utilidad unitaria = precio de venta - costo de la última compra.
-- Error si el código no existe; NULL si el producto nunca se ha comprado.
CREATE FUNCTION fn_utilidad_por_codigo(p_cod_barras VARCHAR)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_id_producto  INT;
    v_precio_venta NUMERIC;
    v_costo        NUMERIC;
BEGIN
    SELECT id_producto, precio_venta
    INTO v_id_producto, v_precio_venta
    FROM producto
    WHERE cod_barras = p_cod_barras;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe un producto con código de barras %', p_cod_barras;
    END IF;

    v_costo := fn_costo_unitario(v_id_producto);

    IF v_costo IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN v_precio_venta - v_costo;
END;
$$;


-- Unidades vendidas, total vendido (productos + servicios) y ganancia
-- estimada en un rango de fechas (misma fecha en ambos = un solo día).
--   ganancia productos = subtotal - cantidad * costo a la fecha de la venta
--   ganancia servicios = tarifa_aplicada + comision_aplicada
CREATE FUNCTION fn_ventas_y_ganancia_rango(
    p_fecha_inicio DATE,
    p_fecha_fin    DATE
)
RETURNS TABLE (
    unidades_vendidas  BIGINT,
    total_vendido      NUMERIC,
    ganancia_productos NUMERIC,
    ganancia_servicios NUMERIC,
    ganancia_estimada  NUMERIC
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    IF p_fecha_inicio IS NULL OR p_fecha_fin IS NULL OR p_fecha_inicio > p_fecha_fin THEN
        RAISE EXCEPTION 'Rango de fechas inválido: % a %', p_fecha_inicio, p_fecha_fin;
    END IF;

    RETURN QUERY
    WITH prod AS (
        SELECT
            COALESCE(SUM(dvp.cantidad), 0)          AS u,
            COALESCE(SUM(dvp.subtotal_articulo), 0) AS ventas,
            COALESCE(SUM(
                dvp.subtotal_articulo
                - dvp.cantidad * COALESCE(fn_costo_unitario(dvp.id_producto, v.fecha_venta::DATE), 0)
            ), 0) AS ganancia
        FROM detalle_venta_producto dvp
        JOIN venta v ON v.numero_venta = dvp.numero_venta
        WHERE v.fecha_venta >= p_fecha_inicio
          AND v.fecha_venta <  p_fecha_fin + 1
    ),
    serv AS (
        SELECT
            COALESCE(SUM(dvs.importe_cobrado), 0)                          AS ventas,
            COALESCE(SUM(dvs.tarifa_aplicada + dvs.comision_aplicada), 0)  AS ganancia
        FROM detalle_venta_servicio dvs
        JOIN venta v ON v.numero_venta = dvs.numero_venta
        WHERE v.fecha_venta >= p_fecha_inicio
          AND v.fecha_venta <  p_fecha_fin + 1
    )
    SELECT
        prod.u,
        prod.ventas + serv.ventas,
        prod.ganancia,
        serv.ganancia,
        prod.ganancia + serv.ganancia
    FROM prod, serv;
END;
$$;


-- ============================================================================
-- 6. VISTAS PARA EL DASHBOARD
-- ============================================================================

-- 6.1 Ingresos por día: monto vendido (productos + servicios) vs ganancia
--     estimada (costo = última compra a la fecha de la venta)
CREATE VIEW vista_dash_ventas_vs_ganancia AS
WITH prod AS (
    SELECT
        DATE(v.fecha_venta) AS dia,
        SUM(dvp.subtotal_articulo) AS monto,
        SUM(dvp.subtotal_articulo
            - dvp.cantidad * COALESCE(fn_costo_unitario(dvp.id_producto, DATE(v.fecha_venta)), 0)) AS ganancia
    FROM detalle_venta_producto dvp
    JOIN venta v ON v.numero_venta = dvp.numero_venta
    GROUP BY DATE(v.fecha_venta)
),
serv AS (
    SELECT
        DATE(v.fecha_venta) AS dia,
        SUM(dvs.importe_cobrado) AS monto,
        SUM(dvs.tarifa_aplicada + dvs.comision_aplicada) AS ganancia
    FROM detalle_venta_servicio dvs
    JOIN venta v ON v.numero_venta = dvs.numero_venta
    GROUP BY DATE(v.fecha_venta)
)
SELECT
    COALESCE(p.dia, s.dia)                         AS dia,
    COALESCE(p.monto, 0)                           AS monto_productos,
    COALESCE(s.monto, 0)                           AS monto_servicios,
    COALESCE(p.monto, 0) + COALESCE(s.monto, 0)    AS monto_vendido,
    COALESCE(p.ganancia, 0) + COALESCE(s.ganancia, 0) AS ganancia_estimada
FROM prod p
FULL JOIN serv s ON p.dia = s.dia
ORDER BY 1;


-- 6.2 Top 10 de productos más vendidos
CREATE VIEW vista_dash_top10_productos AS
SELECT
    p.nombre AS producto,
    SUM(dvp.cantidad)          AS unidades_vendidas,
    SUM(dvp.subtotal_articulo) AS total_generado
FROM detalle_venta_producto dvp
JOIN producto p ON dvp.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY unidades_vendidas DESC, total_generado DESC
LIMIT 10;


-- 6.3 Productos no disponibles o con bajo stock
CREATE VIEW vista_dash_stock_critico AS
SELECT
    p.cod_barras,
    p.nombre AS producto,
    s.cantidad_actual,
    p.stock_minimo,
    CASE
        WHEN s.cantidad_actual = 0 THEN 'No disponible'
        ELSE 'Bajo stock'
    END AS estado
FROM producto p
JOIN stock s ON p.id_producto = s.id_producto
WHERE s.cantidad_actual < p.stock_minimo;


-- ============================================================================
-- 7. ÍNDICES
-- ============================================================================
-- NOTA: producto.cod_barras ya tiene un índice B-tree único creado por su
-- restricción UNIQUE, así que crear otro sería redundante. Por eso se agregan
-- índices donde sí hacen falta: llaves foráneas (PostgreSQL no las indexa
-- solo) y columnas usadas para filtrar en reportes.

-- Reportes por rango de fechas (fn_ventas_y_ganancia_rango, dashboard)
CREATE INDEX idx_venta_fecha_venta       ON venta (fecha_venta);
CREATE INDEX idx_compra_fecha_compra     ON compra (fecha_compra);

-- Llaves foráneas (las de detalle_compra.id_compra, detalle_venta_producto.id_producto,
-- proveedor_telefono y servicio_tarifa ya quedan cubiertas por sus UNIQUE)
CREATE INDEX idx_venta_cliente           ON venta (id_cliente);
CREATE INDEX idx_compra_proveedor        ON compra (id_proveedor);
CREATE INDEX idx_detalle_compra_producto ON detalle_compra (id_producto);
CREATE INDEX idx_dvp_venta               ON detalle_venta_producto (numero_venta);
CREATE INDEX idx_dvs_venta               ON detalle_venta_servicio (numero_venta);
CREATE INDEX idx_dvs_servicio            ON detalle_venta_servicio (id_servicio);

-- Búsqueda de productos por nombre en el punto de venta
CREATE INDEX idx_producto_nombre         ON producto (nombre);
