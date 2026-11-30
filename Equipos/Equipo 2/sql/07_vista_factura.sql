create or replace view public.v_factura as
select
    v.num_venta,
    v.fecha as fecha_venta,
    c.rfc,
    c.nombre as nombre_cliente,
    c.calle,
    c.numero,
    c.colonia,
    c.cp,
    c.estado,
    a.codigo_barras,
    a.nombre as nombre_articulo,
    a.descripcion,
    d.cantidad,
    d.precio_unitario,
    d.total_articulo,
    v.total as total_venta
from public.venta as v
join public.cliente as c on c.rfc = v.rfc
join public.detalle_venta as d on d.num_venta = v.num_venta
join public.articulo as a on a.codigo_barras = d.codigo_barras;
