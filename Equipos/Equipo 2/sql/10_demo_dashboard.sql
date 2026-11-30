-- Demostración del dashboard: ejecutar completo en la copia de desarrollo.
-- Requiere las tablas y los datos de 01 y 02 corregidos, el trigger 04
-- y fn_registrar_venta del script 05. Los códigos DEMO-BI-* son exclusivos
-- de esta carga. Al repetirla, la PK de inventario rechaza los duplicados
-- y se revierte la transacción completa.
begin;

create temporary table demo_articulos (
    codigo varchar(20) primary key,
    nombre varchar(100) not null,
    costo numeric(10,2) not null,
    precio numeric(10,2) not null,
    stock_inicial integer not null
) on commit drop;

insert into demo_articulos values
    ('DEMO-BI-01', 'Carpeta de argollas', 30, 45, 12),
    ('DEMO-BI-02', 'Marcador permanente', 10, 16, 12),
    ('DEMO-BI-03', 'Regla de aluminio', 12, 20, 12),
    ('DEMO-BI-04', 'Pegamento en barra', 8, 14, 18),
    ('DEMO-BI-05', 'Tijeras escolares', 14, 22, 20),
    ('DEMO-BI-06', 'Plastilina', 12, 18, 15),
    ('DEMO-BI-07', 'Cinta adhesiva', 6, 10, 15),
    ('DEMO-BI-08', 'Papel de colores', 10, 18, 15),
    ('DEMO-BI-09', 'Notas adhesivas', 9, 15, 12),
    ('DEMO-BI-10', 'Sacapuntas', 3, 6, 12),
    ('DEMO-BI-11', 'Sobre amarillo', 2, 5, 12),
    ('DEMO-BI-12', 'Papel vegetal', 8, 14, 0);

insert into public.inventario
    (codigo_barras, precio_compra, fecha_compra, stock, id_proveedor)
select d.codigo, d.costo, date '2026-11-15', d.stock_inicial,
       (select id_proveedor from public.inventario
        where codigo_barras = '7500000000011')
from demo_articulos as d;

insert into public.articulo (codigo_barras, tipo, marca, nombre, descripcion, precio)
select codigo, 'papeleria', 'Demo', nombre, 'Presentación escolar de muestra', precio
from demo_articulos;

-- Las ventas pasan por la misma función y el mismo trigger que usa el equipo.
-- Solo se cambia la fecha del folio que acaba de devolver cada llamada.
do $$
declare
    pedido record;
    folio varchar;
begin
    for pedido in
        select * from (values
            (date '2026-11-16', array['DEMO-BI-01','DEMO-BI-02']::varchar[], array[11,10]),
            (date '2026-11-16', array['DEMO-BI-03']::varchar[], array[9]),
            (date '2026-11-17', array['DEMO-BI-04','DEMO-BI-05']::varchar[], array[8,7]),
            (date '2026-11-18', array['DEMO-BI-06','DEMO-BI-07']::varchar[], array[6,5]),
            (date '2026-11-19', array['DEMO-BI-08','DEMO-BI-09']::varchar[], array[4,3]),
            (date '2026-11-20', array['DEMO-BI-10','DEMO-BI-11']::varchar[], array[2,1])
        ) as pedidos(fecha, codigos, cantidades)
    loop
        folio := public.fn_registrar_venta('PEPA010203AB1', pedido.codigos, pedido.cantidades);
        update public.venta set fecha = pedido.fecha where num_venta = folio;
    end loop;
end;
$$;

create or replace view public.v_bi_ingresos_diarios as
select v.fecha, sum(d.total_articulo) as ingresos,
       sum(d.cantidad * (d.precio_unitario - d.costo_unitario)) as ganancia
from public.venta as v
join public.detalle_venta as d on d.num_venta = v.num_venta
group by v.fecha;

create or replace view public.v_bi_top10_productos as
select a.codigo_barras, a.nombre, sum(d.cantidad) as unidades_vendidas
from public.detalle_venta as d
join public.articulo as a on a.codigo_barras = d.codigo_barras
group by a.codigo_barras, a.nombre
order by unidades_vendidas desc, a.codigo_barras
limit 10;

create or replace view public.v_bi_stock as
select a.codigo_barras, a.nombre, i.stock,
       case when i.stock = 0 then 'Agotado' else 'Bajo stock' end as estado
from public.inventario as i
join public.articulo as a on a.codigo_barras = i.codigo_barras
where i.stock < 3;

commit;

-- Comprobación de la carga: seis ventas nuevas, 66 unidades, ingreso 1393,
-- ganancia 516.
select count(distinct num_venta) as ventas_demo, sum(cantidad) as unidades_demo,
       sum(total_articulo) as ingresos_demo,
       sum(cantidad * (precio_unitario - costo_unitario)) as ganancia_demo
from public.detalle_venta
where codigo_barras like 'DEMO-BI-%';
