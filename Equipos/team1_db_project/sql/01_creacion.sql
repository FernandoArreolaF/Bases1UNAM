DROP TABLE IF EXISTS detalle_venta, venta, email_cliente, cliente, surte, producto,
    categoria, telefono_proveedor, proveedor, inventario CASCADE;
DROP SEQUENCE IF EXISTS seq_cliente, seq_venta, seq_detalle_venta;

-- Secuencias
CREATE SEQUENCE seq_cliente
START WITH 1
INCREMENT BY 1;

CREATE SEQUENCE seq_venta
START WITH 1
INCREMENT BY 1;

CREATE SEQUENCE seq_detalle_venta
START WITH 1
INCREMENT BY 1;

-- Tablas
CREATE TABLE cliente (
    id_cliente INT PRIMARY KEY
        DEFAULT NEXTVAL('seq_cliente'),
    nombre_cliente VARCHAR(100) NOT NULL,
    rfc VARCHAR(13) NOT NULL UNIQUE,
    estado VARCHAR(50),
    cp VARCHAR(10),
    colonia VARCHAR(100),
    calle VARCHAR(100),
    num_calle VARCHAR(10)
);

CREATE TABLE email_cliente (
    id_cliente INT NOT NULL,
    email VARCHAR(100) NOT NULL,

    PRIMARY KEY (id_cliente, email),

    CONSTRAINT email_cliente_FK
    FOREIGN KEY (id_cliente)
    REFERENCES cliente(id_cliente)
    ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE proveedor (
    id_proveedor INT PRIMARY KEY,
    razon_social VARCHAR(100) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL,
    estado VARCHAR(30) NOT NULL,
    cp VARCHAR(10) NOT NULL,
    colonia VARCHAR(50) NOT NULL,
    calle VARCHAR(60) NOT NULL,
    num_calle VARCHAR(15) NOT NULL,

    CONSTRAINT verif_cp_proveedor
    CHECK (cp SIMILAR TO '[0-9]{5}')
);

CREATE TABLE categoria (
    id_categoria INT PRIMARY KEY,
    nombre_categoria VARCHAR(50) NOT NULL UNIQUE,
    descripcion_categoria VARCHAR(150),

    CONSTRAINT verif_nm_categoria
    CHECK (
        nombre_categoria IN
        ('Papelería', 'Regalos', 'Impresiones', 'Recargas')
    )
);

CREATE TABLE inventario (
    codigo_barras VARCHAR(30) PRIMARY KEY,
    precio_compra NUMERIC(10,2) NOT NULL,
    fecha_compra DATE NOT NULL DEFAULT CURRENT_DATE,
    stock INT NOT NULL,
    foto_producto VARCHAR(100),

    CONSTRAINT verif_precio_compra
    CHECK (precio_compra > 0),

    CONSTRAINT verif_stock
    CHECK (stock >= 0)
);

CREATE TABLE telefono_proveedor (
    id_proveedor INT NOT NULL,
    telefono VARCHAR(15) NOT NULL,

    PRIMARY KEY (id_proveedor, telefono),

    CONSTRAINT telefono_prov_proveedor_FK
    FOREIGN KEY (id_proveedor)
    REFERENCES proveedor(id_proveedor)
    ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT verif_telefono
    CHECK (telefono SIMILAR TO '[0-9]{10}')
);

CREATE TABLE venta (
    num_venta VARCHAR(15) PRIMARY KEY
        DEFAULT ('VENT-' || LPAD(NEXTVAL('seq_venta')::TEXT, 3, '0')),
    fecha_venta DATE NOT NULL DEFAULT CURRENT_DATE,
    cantidad_total NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    id_cliente INT NOT NULL,

    CONSTRAINT fk_venta_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES cliente(id_cliente),

    CONSTRAINT chk_cantidad_total
    CHECK (cantidad_total >= 0)
);

CREATE TABLE producto (
    id_producto INT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200),
    precio NUMERIC(10,2) NOT NULL,
    codigo_barras VARCHAR(30) NOT NULL UNIQUE,
    id_categoria INT NOT NULL,

    CONSTRAINT verif_precio_venta
    CHECK (precio > 0),

    CONSTRAINT producto_inventario_FK
    FOREIGN KEY (codigo_barras)
    REFERENCES inventario(codigo_barras)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT producto_categoria_FK
    FOREIGN KEY (id_categoria)
    REFERENCES categoria(id_categoria)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE surte (
    id_proveedor INT NOT NULL,
    codigo_barras VARCHAR(30) NOT NULL,

    PRIMARY KEY (id_proveedor, codigo_barras),

    CONSTRAINT surte_proveedor_FK
    FOREIGN KEY (id_proveedor)
    REFERENCES proveedor(id_proveedor)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT surte_inventario_FK
    FOREIGN KEY (codigo_barras)
    REFERENCES inventario(codigo_barras)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE detalle_venta (
    id_detalle_venta INT PRIMARY KEY
        DEFAULT NEXTVAL('seq_detalle_venta'),
    num_venta VARCHAR(15) NOT NULL,
    codigo_barras VARCHAR(30) NOT NULL,
    cantidad_articulo INT NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,
    costo_unitario NUMERIC(10,2) NOT NULL,
    precio_total_art NUMERIC(10,2) NOT NULL,

    CONSTRAINT fk_detalle_venta
    FOREIGN KEY (num_venta)
    REFERENCES venta(num_venta),

    CONSTRAINT fk_detalle_producto
    FOREIGN KEY (codigo_barras)
    REFERENCES producto(codigo_barras),

    CONSTRAINT chk_cantidad
    CHECK (cantidad_articulo > 0),

    CONSTRAINT chk_precio_unitario
    CHECK (precio_unitario > 0),

    CONSTRAINT chk_precio
    CHECK (precio_total_art >= 0)
);

-- Índice para optimizar consultas de ventas y ganancias por fecha
CREATE INDEX idx_venta_fecha ON venta(fecha_venta);
