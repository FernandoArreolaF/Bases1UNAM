-- Proyecto final BD - Cadena de papelerias
-- Script 1: creacion de tablas

CREATE TABLE cliente (
id_cliente int not null,
rfc_cliente varchar(13) not null,
nombre_cliente varchar(100) not null,
estado_cte varchar(30) not null,
cp_cliente char(5) not null,
colonia_cte varchar(50) not null,
calle_cte varchar(50) not null,
num_cte varchar(10) not null,
CONSTRAINT cliente_PK PRIMARY KEY(id_cliente),
CONSTRAINT rfc_cliente_UQ UNIQUE(rfc_cliente)
);

CREATE TABLE email_cliente (
id_cliente int not null,
email_cliente varchar(100) not null,
CONSTRAINT email_cliente_PK PRIMARY KEY(id_cliente, email_cliente),
CONSTRAINT email_cliente_FK FOREIGN KEY (id_cliente)
REFERENCES cliente(id_cliente) ON DELETE CASCADE
ON UPDATE CASCADE
);

CREATE TABLE proveedor (
id_proveedor int not null,
razon_social_prov varchar(100) not null,
nombre_prov varchar(100) not null,
estado_prov varchar(30) not null,
cp_prov char(5) not null,
colonia_prov varchar(50) not null,
calle_prov varchar(50) not null,
num_prov varchar(10) not null,
CONSTRAINT proveedor_PK PRIMARY KEY(id_proveedor),
CONSTRAINT razon_social_UQ UNIQUE(razon_social_prov)
);

CREATE TABLE telefono_proveedor (
id_proveedor int not null,
telefono_proveedor varchar(10) not null,
CONSTRAINT telefono_proveedor_PK PRIMARY KEY(id_proveedor, telefono_proveedor),
CONSTRAINT telefono_proveedor_FK FOREIGN KEY (id_proveedor)
REFERENCES proveedor(id_proveedor) ON DELETE CASCADE
ON UPDATE CASCADE
);

CREATE TABLE producto (
id_producto int not null,
codigo_barras_prod varchar(13) not null,
foto_prod varchar(255) null,
stock int not null,
marca_prod varchar(50) not null,
descripcion_prod varchar(150) not null,
precio_venta numeric(10,2) not null,
categoria_prod varchar(20) not null,
CONSTRAINT producto_PK PRIMARY KEY(id_producto),
CONSTRAINT codigo_barras_UQ UNIQUE(codigo_barras_prod),
CONSTRAINT verifica_Stock CHECK (stock >= 0),
CONSTRAINT verifica_Precio CHECK (precio_venta > 0),
CONSTRAINT verifica_Categoria CHECK (categoria_prod IN
('REGALO', 'ARTICULO_PAPELERIA', 'IMPRESION', 'RECARGA'))
);

CREATE TABLE producto_proveedor (
id_producto int not null,
id_proveedor int not null,
fecha_compra date not null,
precio_compra numeric(10,2) not null,
CONSTRAINT producto_proveedor_PK PRIMARY KEY(id_producto, id_proveedor, fecha_compra),
CONSTRAINT verifica_Precio_Compra CHECK (precio_compra >= 0),
CONSTRAINT prod_prov_producto_FK FOREIGN KEY (id_producto)
REFERENCES producto(id_producto) ON DELETE RESTRICT
ON UPDATE CASCADE,
CONSTRAINT prod_prov_proveedor_FK FOREIGN KEY (id_proveedor)
REFERENCES proveedor(id_proveedor) ON DELETE RESTRICT
ON UPDATE CASCADE
);

CREATE SEQUENCE venta_seq
INCREMENT 1
MINVALUE 1
START 1
NO CYCLE;

CREATE TABLE venta (
num_venta varchar(10) not null DEFAULT 'VENT-' || LPAD(nextval('venta_seq')::text, 3, '0'),
fecha_venta date not null DEFAULT now(),
total_venta numeric(10,2) not null DEFAULT 0,
id_cliente int not null,
CONSTRAINT venta_PK PRIMARY KEY(num_venta),
CONSTRAINT venta_cliente_FK FOREIGN KEY (id_cliente)
REFERENCES cliente(id_cliente) ON DELETE RESTRICT
ON UPDATE CASCADE
);

CREATE TABLE venta_producto (
num_venta varchar(10) not null,
id_producto int not null,
cantidad_articulo int not null,
precio_unitario numeric(10,2) not null,
pago_por_articulo numeric(10,2) not null DEFAULT 0,
CONSTRAINT venta_producto_PK PRIMARY KEY(num_venta, id_producto),
CONSTRAINT verifica_Cantidad CHECK (cantidad_articulo > 0),
CONSTRAINT venta_producto_venta_FK FOREIGN KEY (num_venta)
REFERENCES venta(num_venta) ON DELETE CASCADE
ON UPDATE CASCADE,
CONSTRAINT venta_producto_producto_FK FOREIGN KEY (id_producto)
REFERENCES producto(id_producto) ON DELETE RESTRICT
ON UPDATE CASCADE
);
