-- Crea la base papeleria si no existe y se conecta a ella.
-- \gexec y \c son comandos de psql, este script se corre con psql.
select 'create database papeleria'
 where not exists (select from pg_database where datname = 'papeleria')\gexec
\c papeleria

create table proveedor (
    id_proveedor numeric (10,0) not null,
    numero varchar(15) not null,
    calle varchar(100) not null,
    colonia varchar(100) not null,
    cp char(5) not null,
    estado varchar(50) not null,
    nombre_prov varchar(100) not null,
    razon_social varchar(150) not null,
    constraint proveedor_pk primary key (id_proveedor)
);

create table telefono_proveedor (
    id_proveedor numeric (10,0) not null,
    telefono varchar(20) not null,
    constraint telefono_proveedor_pk primary key (id_proveedor, telefono),
    constraint id_proveedor_fk foreign key (id_proveedor) references proveedor(id_proveedor)
);

create table producto (
    id_producto numeric (10,0) not null,
    fecha_compra date not null,
    codigo_barras varchar(20) not null,
    nombre_producto varchar(100) not null,
    marca varchar(100) not null,
    descripcion varchar(255) not null,
    precio_compra numeric(12,2) not null,
    precio_venta numeric(12,2) not null,
    stock integer not null,
    foto bytea not null,
    tipo_producto smallint not null,
    constraint producto_pk primary key (id_producto),
    constraint codigo_barras_uq unique (codigo_barras),
    constraint precio_compra_ck check (precio_compra > 0),
    constraint precio_venta_ck check (precio_venta > 0),
    constraint stock_ck check (stock >= 0),
    constraint tipo_producto_ck check (tipo_producto in (1, 2, 3, 4))
);

create table surte (
    id_proveedor numeric(10,0) not null,
    id_producto numeric(10,0) not null,
    constraint surte_pk primary key (id_proveedor, id_producto),
    constraint surte_proveedor_fk foreign key (id_proveedor) references proveedor(id_proveedor),
    constraint surte_producto_fk foreign key (id_producto) references producto(id_producto)
);

create table cliente (
    id_cliente numeric(10,0) not null,
    rfc varchar(13) not null,
    nombre_cliente varchar(100) not null,
    ap_paterno varchar(50) null,
    ap_materno varchar(50) null,
    estado varchar(50) not null,
    cp char(5) not null,
    colonia varchar(100) not null,
    numero varchar(15) not null,
    calle varchar (100) not null,
    constraint cliente_pk primary key (id_cliente),
    constraint rfc_uq unique (rfc)
);

create table email_cliente (
    id_cliente numeric (10,0) not null,
    email varchar(150) not null,
    constraint email_cliente_pk primary key (id_cliente, email),
    constraint id_cliente_fk foreign key (id_cliente) references cliente(id_cliente)
);

create sequence venta_seq start 1 increment 1;
create table venta (
    id_venta numeric (10,0) not null,
    num_venta varchar(20) not null,
    fecha_venta date not null,
    total_venta numeric(14,2) default 0 not null,
    id_cliente numeric (10,0) not null,
    constraint venta_pk primary key (id_venta),
    constraint id_cliente_fk foreign key (id_cliente) references cliente(id_cliente),
    constraint total_venta_ck check (total_venta >= 0),
    constraint num_venta_uq unique (num_venta),
    constraint num_venta_ck check (num_venta ~ '^VENT-[0-9]{3,}$')
);


create table incluye (
    id_producto numeric(10,0) not null,
    id_venta numeric (10,0) not null,
    cantidad integer not null,
    precio_unitario numeric(12,2) not null,
    costo_unitario numeric(12,2) not null,
    total_por_articulo numeric(14, 2) not null,
    constraint incluye_pk primary key (id_producto, id_venta),
    constraint id_producto_fk foreign key (id_producto) references producto(id_producto),
    constraint id_venta_fk foreign key (id_venta) references venta(id_venta),
    constraint cantidad_ck check (cantidad > 0),
    constraint precio_unitario_ck check (precio_unitario > 0),
    constraint costo_unitario_ck check (costo_unitario > 0),
    constraint total_por_articulo_ck check (total_por_articulo > 0)
);
