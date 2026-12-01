-- 1. Buscar un producto por su código de barras.
create or replace function fn_buscar_producto(p_codigo varchar)
returns table (
    codigo_barras varchar,
    tipo varchar,
    marca varchar,
    nombre varchar,
    descripcion varchar,
    precio numeric,
    stock int
)
language sql
as $$
    select a.codigo_barras,
           a.tipo,
           a.marca,
           a.nombre,
           a.descripcion,
           a.precio,
           i.stock
    from articulo a
    inner join inventario i on i.codigo_barras = a.codigo_barras
    where a.codigo_barras = p_codigo;
$$;

-- 2. Consultar los productos con menos de tres unidades en stock.
create or replace view v_productos_bajo_stock as
select a.codigo_barras,
       a.nombre as nombre_producto,
       i.stock
from articulo a
inner join inventario i on i.codigo_barras = a.codigo_barras
where i.stock < 3;

-- 3. Obtener la utilidad actual por unidad a partir del código de barras.
create or replace function fn_utilidad_producto(p_codigo varchar)
returns numeric
language sql
as $$
    select a.precio - i.precio_compra
    from articulo a
    inner join inventario i on i.codigo_barras = a.codigo_barras
    where a.codigo_barras = p_codigo;
$$;
