-- ============================================================================
-- SCRIPT DDL - PROYECTO FINAL BASES DE DATOS (2027-1)
-- Sistema de Gestión para Cadena de Papelerías
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0. LIMPIEZA (permite volver a ejecutar el script desde cero)
--    ¡Borra todos los datos! Comenta este bloque si no quieres eso.
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS detalle_venta_producto  CASCADE;
DROP TABLE IF EXISTS detalle_venta_servicio  CASCADE;
DROP TABLE IF EXISTS detalle_compra          CASCADE;
DROP TABLE IF EXISTS servicio_tarifa         CASCADE;
DROP TABLE IF EXISTS venta                   CASCADE;
DROP TABLE IF EXISTS compra                  CASCADE;
DROP TABLE IF EXISTS stock                   CASCADE;
DROP TABLE IF EXISTS servicio                CASCADE;
DROP TABLE IF EXISTS producto                CASCADE;
DROP TABLE IF EXISTS cliente                 CASCADE;
DROP TABLE IF EXISTS proveedor_telefono      CASCADE;
DROP TABLE IF EXISTS proveedor               CASCADE;
DROP SEQUENCE IF EXISTS seq_numero_venta;

BEGIN;

-- 1. PROVEEDOR (domicilio aplanado en columnas) y su atributo multivaluado
CREATE TABLE proveedor (
    id_proveedor INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    razon_social VARCHAR(150) NOT NULL,
    estado       VARCHAR(50)  NOT NULL,   -- estado del domicilio
    cp           VARCHAR(10)  NOT NULL,
    colonia      VARCHAR(100) NOT NULL,
    calle        VARCHAR(100) NOT NULL,
    numero       VARCHAR(20)  NOT NULL
);

-- Atributo multivaluado: teléfono de PROVEEDOR.
CREATE TABLE proveedor_telefono (
    id_proveedor_telefono INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_proveedor INT         NOT NULL,
    telefono     VARCHAR(20) NOT NULL,
    CONSTRAINT fk_telefono_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT uq_proveedor_telefono
        UNIQUE (id_proveedor, telefono)
);


-- 2. CLIENTE (domicilio compuesto, email obligatorio)
CREATE TABLE cliente (
    id_cliente INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre  VARCHAR(150) NOT NULL,
    rfc     VARCHAR(13)  NOT NULL UNIQUE,
    estado  VARCHAR(50)  NOT NULL,
    cp      VARCHAR(10)  NOT NULL,
    colonia VARCHAR(100) NOT NULL,
    calle   VARCHAR(100) NOT NULL,
    numero  VARCHAR(20)  NOT NULL,
    email   VARCHAR(100) NOT NULL,
    CONSTRAINT chk_cliente_email_valido
        CHECK (email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
    -- RFC mexicano: 3-4 letras + 6 dígitos (fecha) + 3 homoclave
    CONSTRAINT chk_cliente_rfc_formato
        CHECK (rfc ~* '^[A-Z&Ñ]{3,4}[0-9]{6}[A-Z0-9]{3}$')
);


-- 3. PRODUCTO
CREATE TABLE producto (
    id_producto      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_barras       VARCHAR(50)    NOT NULL UNIQUE,
    nombre           VARCHAR(100)   NOT NULL,
    marca            VARCHAR(80)    NOT NULL,
    descripcion      TEXT,
    precio_venta     NUMERIC(10, 2) NOT NULL,
    url_foto         TEXT,
    unidad_de_medida VARCHAR(30)    NOT NULL,
    categoria        VARCHAR(50)    NOT NULL,
    stock_minimo     INT            NOT NULL DEFAULT 3,
    CONSTRAINT chk_producto_precio_venta CHECK (precio_venta > 0),
    CONSTRAINT chk_producto_stock_minimo CHECK (stock_minimo >= 0)
);


-- 4. STOCK 
CREATE TABLE stock (
    id_producto     INT PRIMARY KEY,
    cantidad_actual INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_stock_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_stock_no_negativo CHECK (cantidad_actual >= 0)
);

-- 5. COMPRA y DETALLE_COMPRA
CREATE TABLE compra (
    id_compra    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_proveedor INT            NOT NULL,
    fecha_compra DATE           NOT NULL DEFAULT CURRENT_DATE,
    total_compra NUMERIC(10, 2) NOT NULL DEFAULT 0.00,   -- derivado (trigger)
    CONSTRAINT fk_compra_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_compra_total_no_negativo CHECK (total_compra >= 0)
);

CREATE TABLE detalle_compra (
    id_detalle_compra INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_compra         INT            NOT NULL,
    id_producto       INT            NOT NULL,
    cantidad          INT            NOT NULL,
    p_unitario_compra NUMERIC(10, 2) NOT NULL,
    subtotal_compra   NUMERIC(10, 2) NOT NULL DEFAULT 0.00,  -- derivado (trigger)
    CONSTRAINT fk_detalle_compra_compra
        FOREIGN KEY (id_compra)
        REFERENCES compra(id_compra)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_compra_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_compra_producto UNIQUE (id_compra, id_producto),
    CONSTRAINT chk_detalle_compra_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_compra_precio   CHECK (p_unitario_compra >= 0),
    CONSTRAINT chk_detalle_compra_subtotal CHECK (subtotal_compra >= 0)
);


-- 6. CLIENTE -> VENTA (número con formatoVENT-001) 
CREATE SEQUENCE seq_numero_venta START 1 INCREMENT 1;

CREATE TABLE venta (
    numero_venta VARCHAR(20) PRIMARY KEY
        DEFAULT ('VENT-' || LPAD(nextval('seq_numero_venta')::TEXT, 3, '0')),
    id_cliente   INT,                                    -- (0,1): venta puede ser sin cliente
    fecha_venta  TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_venta  NUMERIC(10, 2) NOT NULL DEFAULT 0.00,   -- derivado (trigger)
    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON DELETE RESTRICT          -- no se pierde el historial de ventas
        ON UPDATE CASCADE,
    CONSTRAINT chk_venta_formato_id CHECK (numero_venta ~ '^VENT-[0-9]{3,}$'),
    CONSTRAINT chk_venta_total_no_negativo CHECK (total_venta >= 0)
);

ALTER SEQUENCE seq_numero_venta OWNED BY venta.numero_venta;


-- 7. SERVICIO, TARIFAS (multivaluado) y DETALLE_VENTA_SERVICIO
CREATE TABLE servicio (
    id_servicio     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          VARCHAR(100)   NOT NULL,
    categoria       VARCHAR(50)    NOT NULL,
    genera_comision BOOLEAN        NOT NULL DEFAULT FALSE,
    comision        NUMERIC(10, 2) NOT NULL DEFAULT 0.00,  -- monto fijo en pesos
    CONSTRAINT chk_servicio_comision CHECK (comision >= 0),
    -- si no genera comisión, la comisión debe ser 0; si genera, debe ser > 0
    CONSTRAINT chk_servicio_comision_coherente
        CHECK ( (genera_comision AND comision > 0)
             OR (NOT genera_comision AND comision = 0) )
);

-- Atributo multivaluado: tarifa de SERVICIO
CREATE TABLE servicio_tarifa (
    id_servicio_tarifa INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_servicio        INT            NOT NULL,
    tarifa             NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_servicio_tarifa
        FOREIGN KEY (id_servicio)
        REFERENCES servicio(id_servicio)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_tarifa_no_negativa CHECK (tarifa >= 0),
    CONSTRAINT uq_servicio_tarifa UNIQUE (id_servicio, tarifa)
);

-- Relación VENTA - SERVICIO (varios servicios por venta; puede repetirse el
-- mismo servicio en una venta, por eso NO hay UNIQUE (venta, servicio)).
-- tarifa_aplicada, comision_aplicada e importe_cobrado los calcula el trigger
CREATE TABLE detalle_venta_servicio (
    id_venta_servicio INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_venta      VARCHAR(20)    NOT NULL,
    id_servicio       INT            NOT NULL,
    monto             NUMERIC(10, 2) NOT NULL,
    tarifa_aplicada   NUMERIC(10, 2) NOT NULL,
    comision_aplicada NUMERIC(10, 2) NOT NULL,
    importe_cobrado   NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_detalle_servicio_venta
        FOREIGN KEY (numero_venta)
        REFERENCES venta(numero_venta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_servicio_servicio
        FOREIGN KEY (id_servicio)
        REFERENCES servicio(id_servicio)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_detalle_servicio_monto    CHECK (monto > 0),
    CONSTRAINT chk_detalle_servicio_tarifa   CHECK (tarifa_aplicada >= 0),
    CONSTRAINT chk_detalle_servicio_comision CHECK (comision_aplicada >= 0),
    CONSTRAINT chk_detalle_servicio_importe
        CHECK (importe_cobrado = monto + tarifa_aplicada + comision_aplicada)
);


-- 8. RELACIÓN M:M (VENTA - PRODUCTO)
CREATE TABLE detalle_venta_producto (
    id_venta_producto     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_venta          VARCHAR(20)    NOT NULL,
    id_producto           INT            NOT NULL,
    cantidad              INT            NOT NULL DEFAULT 1,
    precio_unitario_venta NUMERIC(10, 2) NOT NULL,
    subtotal_articulo     NUMERIC(10, 2) NOT NULL DEFAULT 0.00,  -- derivado (trigger)
    CONSTRAINT fk_detalle_prod_venta
        FOREIGN KEY (numero_venta)
        REFERENCES venta(numero_venta)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_prod_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_producto_venta UNIQUE (id_producto, numero_venta),
    CONSTRAINT chk_detalle_prod_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_prod_precio   CHECK (precio_unitario_venta >= 0),
    CONSTRAINT chk_detalle_prod_subtotal CHECK (subtotal_articulo >= 0)
);

COMMIT;