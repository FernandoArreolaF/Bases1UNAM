create sequence seq_venta;

create table proveedor (
    id_proveedor serial primary key,
    razon_social varchar(100) not null,
    nombre varchar(100) not null,
    estado varchar(50) not null,
    cp char(5) not null,
    colonia varchar(80) not null,
    calle varchar(80) not null,
    numero varchar(10) not null
);

create table telefono_proveedor (
    id_proveedor int not null references proveedor(id_proveedor),
    telefono varchar(15) not null,
    primary key (id_proveedor, telefono)
);

create table cliente (
    rfc varchar(13) primary key,
    nombre varchar(100) not null,
    estado varchar(50) not null,
    cp char(5) not null,
    colonia varchar(80) not null,
    calle varchar(80) not null,
    numero varchar(10) not null
);

create table email_cliente (
    rfc varchar(13) not null references cliente(rfc),
    email varchar(100) not null,
    primary key (rfc, email)
);

create table inventario (
    codigo_barras varchar(20) primary key,
    precio_compra numeric(10,2) not null check (precio_compra > 0),
    foto text,
    fecha_compra date not null,
    stock int not null check (stock >= 0),
    id_proveedor int not null references proveedor(id_proveedor)
);

create table articulo (
    codigo_barras varchar(20) primary key references inventario(codigo_barras),
    tipo varchar(20) not null check (tipo in ('regalo', 'papeleria', 'impresion', 'recarga')),
    marca varchar(60) not null,
    nombre varchar(100) not null,
    descripcion varchar(150) not null,
    precio numeric(10,2) not null check (precio > 0)
);

create function fn_generar_num_venta()
returns text
language plpgsql
as $$
declare
    consecutivo text;
begin
    consecutivo := nextval('seq_venta')::text;
    return 'VENT-' || lpad(consecutivo, greatest(3, length(consecutivo)), '0');
end;
$$;

create table venta (
    num_venta varchar(20) primary key default fn_generar_num_venta(),
    fecha date not null default current_date,
    total numeric(12,2) not null default 0,
    rfc varchar(13) not null references cliente(rfc)
);

create table detalle_venta (
    num_venta varchar(20) not null references venta(num_venta),
    codigo_barras varchar(20) not null references articulo(codigo_barras),
    cantidad int not null check (cantidad > 0),
    precio_unitario numeric(10,2) not null check (precio_unitario > 0),
    costo_unitario numeric(10,2) not null check (costo_unitario > 0),
    total_articulo numeric(12,2) not null default 0,
    primary key (num_venta, codigo_barras)
);
