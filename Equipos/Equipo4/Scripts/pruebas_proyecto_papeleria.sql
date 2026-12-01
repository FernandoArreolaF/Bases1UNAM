-- PROYECTO PAPELERIA - EQUIPO 4
-- Pruebas de triggers, funciones, vistas y restricciones.
-- Se corre después de cargar ddl, programación y dml:
--   psql -v ON_ERROR_STOP=1 -d papeleria -f pruebas_proyecto_papeleria.sql
-- Al final hay un rollback, así que la base no cambia. Si una prueba falla
-- psql se detiene en esa y muestra el mensaje del assert.
-- Los datos de aquí usan ids desde 9001 y fechas de 2030 para no chocar
-- con los del dml. Las ventas de prueba gastan folios de venta_seq, por eso
-- se guarda cómo estaba la secuencia y se regresa antes del rollback.

begin;

create temporary table secuencia_antes as
select last_value, is_called from venta_seq;

insert into cliente (id_cliente, rfc, nombre_cliente, ap_paterno, ap_materno, estado, cp, colonia, numero, calle)
values (9001, 'PRUE300101AAA', 'Cliente', 'De', 'Prueba', 'CDMX', '04510', 'Ciudad Universitaria', '3000', 'Insurgentes Sur');
insert into email_cliente (id_cliente, email) values (9001, 'cliente.prueba@example.com');

insert into producto (id_producto, fecha_compra, codigo_barras, nombre_producto, marca, descripcion, precio_compra, precio_venta, stock, foto, tipo_producto)
values (9001, '2030-01-01', '999000000001', 'Producto de prueba', 'Prueba', 'Producto con stock 10', 12, 20, 10, decode('01', 'hex'), 2),
       (9002, '2030-01-01', '999000000002', 'Producto escaso', 'Prueba', 'Producto con stock 3', 5, 9, 3, decode('02', 'hex'), 1);

insert into venta (id_venta, fecha_venta, id_cliente)
values (9001, '2030-01-15', 9001),
       (9002, '2030-01-16', 9001);

-- P01 a P04: una venta normal
do $$
declare
  renglon incluye%rowtype;
begin
  -- se manda precio 1 a propósito, el trigger lo tiene que cambiar por el del producto
  insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario)
  values (9001, 9001, 4, 1, 1);

  select * into renglon from incluye where id_producto = 9001 and id_venta = 9001;
  assert renglon.precio_unitario = 20 and renglon.costo_unitario = 12,
    'P01: no se copiaron los precios del producto';
  raise notice 'P01 precio y costo copiados del producto: OK';

  assert renglon.total_por_articulo = 80, 'P02: total_por_articulo debía ser 4 x 20 = 80';
  raise notice 'P02 total por artículo calculado: OK';

  assert (select stock from producto where id_producto = 9001) = 6, 'P03: el stock debía bajar de 10 a 6';
  raise notice 'P03 stock descontado: OK';

  insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario)
  values (9002, 9001, 1, 9, 5);
  assert (select total_venta from venta where id_venta = 9001) = 89, 'P04: total_venta debía ser 80 + 9 = 89';
  raise notice 'P04 total de la venta acumulado: OK';
end $$;

-- P05 y P06: ventas que dejarían el stock en cero o negativo
do $$
begin
  begin
    -- después de P04 al producto escaso le quedan 2, vender 2 lo deja en 0
    insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario)
    values (9002, 9002, 2, 9, 5);
    raise exception 'P05: la venta debió abortarse';
  exception when raise_exception then
    assert sqlerrm like 'Venta cancelada%', 'P05: error inesperado: ' || sqlerrm;
  end;
  assert (select stock from producto where id_producto = 9002) = 2, 'P05: el stock no debía cambiar';
  assert not exists (select 1 from incluye where id_venta = 9002), 'P05: no debía guardarse el renglón';
  raise notice 'P05 venta que deja el stock en cero se aborta: OK';

  begin
    insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario)
    values (9001, 9002, 50, 20, 12);
    raise exception 'P06: la venta debió abortarse';
  exception when raise_exception then
    assert sqlerrm like 'Venta cancelada%', 'P06: error inesperado: ' || sqlerrm;
  end;
  assert (select stock from producto where id_producto = 9001) = 6, 'P06: el stock no debía cambiar';
  raise notice 'P06 venta mayor al stock se aborta: OK';
end $$;

-- P07: stock bajo (el warning se ve en la salida de psql)
do $$
begin
  assert exists (select 1 from fn_productos_stock_bajo() where nombre_producto = 'Producto escaso' and stock = 2),
    'P07: Producto escaso debía aparecer con stock 2';
  assert not exists (select 1 from fn_productos_stock_bajo() where nombre_producto = 'Producto de prueba'),
    'P07: Producto de prueba tiene 6 piezas y no debía aparecer';
  raise notice 'P07 productos con menos de 3 piezas: OK';
end $$;

-- P08 y P09: modificar y quitar artículos de una venta
do $$
begin
  update incluye set cantidad = 1 where id_producto = 9001 and id_venta = 9001;
  assert (select stock from producto where id_producto = 9001) = 9, 'P08: al pasar de 4 a 1 debían regresar 3 piezas';
  assert (select total_venta from venta where id_venta = 9001) = 29, 'P08: total_venta debía ser 20 + 9 = 29';
  raise notice 'P08 cambio de cantidad ajusta stock y totales: OK';

  delete from incluye where id_producto = 9002 and id_venta = 9001;
  assert (select stock from producto where id_producto = 9002) = 3, 'P09: la pieza debía regresar al stock';
  assert (select total_venta from venta where id_venta = 9001) = 20, 'P09: total_venta debía quedar en 20';
  raise notice 'P09 quitar un artículo regresa stock y recalcula total: OK';
end $$;

-- P10 a P12: ganancia por fecha y por periodo
do $$
declare
  resultado record;
begin
  insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario)
  values (9001, 9002, 2, 20, 12);

  select * into resultado from fn_ventas_periodo('2030-01-15');
  assert resultado.total_vendido = 20 and resultado.ganancia = 8, 'P10: el 15 de enero se vendieron 20 con ganancia 8';
  raise notice 'P10 ventas y ganancia de una fecha: OK';

  select * into resultado from fn_ventas_periodo('2030-01-15', '2030-01-16');
  assert resultado.total_vendido = 60 and resultado.ganancia = 24, 'P11: en el periodo se vendieron 60 con ganancia 24';
  raise notice 'P11 ventas y ganancia de un periodo: OK';

  select * into resultado from fn_ventas_periodo('2030-02-01', '2030-02-28');
  assert resultado.total_vendido = 0 and resultado.ganancia = 0, 'P12: un periodo sin ventas debía dar 0';
  raise notice 'P12 periodo sin ventas regresa cero: OK';
end $$;

-- P13 y P14: utilidad por código de barras
do $$
begin
  assert fn_utilidad_producto('999000000001') = 8, 'P13: la utilidad debía ser 20 - 12 = 8';
  raise notice 'P13 utilidad de un producto: OK';

  begin
    perform fn_utilidad_producto('000000000000');
    raise exception 'P14: debía fallar con un código inexistente';
  exception when raise_exception then
    assert sqlerrm like 'No hay ningún producto%', 'P14: error inesperado: ' || sqlerrm;
  end;
  raise notice 'P14 código de barras inexistente: OK';
end $$;

-- P15 a P17: vistas
do $$
declare
  folio_de_prueba varchar;
begin
  select num_venta into folio_de_prueba from venta where id_venta = 9002;
  assert (select count(*) from vista_factura where num_venta = folio_de_prueba) = 1, 'P15: la factura debía tener un renglón';
  assert (select total_venta from vista_factura where num_venta = folio_de_prueba) = 40, 'P15: el total de la factura debía ser 40';
  assert (select correos_cliente from vista_factura where num_venta = folio_de_prueba) = 'cliente.prueba@example.com',
    'P15: faltan los correos del cliente';
  raise notice 'P15 vista de factura: OK';

  assert (select ganancia from vista_ventas_por_dia where fecha_venta = '2030-01-16') = 16,
    'P16: la ganancia del 16 de enero debía ser 16';
  assert (select sum(monto_vendido) from vista_ventas_por_dia)
       = (select total_vendido from fn_ventas_periodo('2000-01-01', '2100-12-31')),
    'P16: la vista y la función no coinciden';
  raise notice 'P16 vista de ventas por día: OK';

  assert (select count(*) from vista_top_productos) <= 10, 'P17: el top debía tener a lo más 10 productos';
  assert (select max(piezas_vendidas) from vista_top_productos)
       = (select max(piezas) from (select sum(cantidad) as piezas from incluye group by id_producto) as ventas_por_producto),
    'P17: el primer lugar del top no es el producto más vendido';
  raise notice 'P17 top 10 de productos: OK';
end $$;

-- P18 a P22: restricciones de integridad
do $$
begin
  begin
    update producto set stock = -1 where id_producto = 9001;
    raise exception 'P18: se aceptó un stock negativo';
  exception when check_violation then null;
  end;
  raise notice 'P18 stock negativo rechazado: OK';

  begin
    update producto set tipo_producto = 5 where id_producto = 9001;
    raise exception 'P19: se aceptó un tipo de producto inexistente';
  exception when check_violation then null;
  end;
  raise notice 'P19 tipo de producto fuera de 1 a 4 rechazado: OK';

  insert into venta (id_venta, num_venta, fecha_venta, id_cliente) values (9003, 'VENTA-1', '2030-01-17', 9001);
  assert (select num_venta from venta where id_venta = 9003) ~ '^VENT-[0-9]{3,}$',
    'P20: el folio mandado a mano no se reemplazó por uno de la secuencia';
  begin
    update venta set num_venta = 'VENT-001' where id_venta = 9003;
    raise exception 'P20: se pudo cambiar el folio';
  exception when raise_exception then
    assert sqlerrm like 'El folio%no se puede cambiar', 'P20: error inesperado: ' || sqlerrm;
  end;
  assert not exists (select 1 from venta where num_venta !~ '^VENT-[0-9]{3,}$'), 'P20: hay ventas con formato incorrecto';
  raise notice 'P20 folio a mano ignorado y folio sin cambios: OK';

  begin
    insert into cliente (id_cliente, rfc, nombre_cliente, estado, cp, colonia, numero, calle)
    values (9002, 'PRUE300101AAA', 'Repetido', 'CDMX', '04510', 'Copilco', '1', 'Avenida Universidad');
    raise exception 'P21: se aceptó un RFC repetido';
  exception when unique_violation then null;
  end;
  raise notice 'P21 RFC repetido rechazado: OK';

  begin
    insert into venta (id_venta, num_venta, fecha_venta, id_cliente) values (9004, 'VENT-9004', '2030-01-17', 123456);
    raise exception 'P22: se aceptó una venta de un cliente inexistente';
  exception when foreign_key_violation then null;
  end;
  raise notice 'P22 venta con cliente inexistente rechazada: OK';
end $$;

-- P23 a P25: al menos un correo y un teléfono
-- los triggers son diferidos, set constraints all immediate los obliga a
-- revisarse ahí mismo en vez de esperar al commit
do $$
begin
  begin
    insert into cliente (id_cliente, rfc, nombre_cliente, estado, cp, colonia, numero, calle)
    values (9003, 'SINC300101AAA', 'Sin correo', 'CDMX', '04510', 'Copilco', '2', 'Avenida Universidad');
    set constraints all immediate;
    raise exception 'P23: se aceptó un cliente sin correo';
  exception when raise_exception then
    assert sqlerrm like 'El cliente 9003 tiene que tener%', 'P23: error inesperado: ' || sqlerrm;
  end;
  set constraints all deferred;
  raise notice 'P23 cliente sin correo rechazado: OK';

  begin
    insert into proveedor (id_proveedor, numero, calle, colonia, cp, estado, nombre_prov, razon_social)
    values (9001, '1', 'Copilco', 'Copilco', '04360', 'CDMX', 'Sin telefono', 'Sin Telefono SA de CV');
    set constraints all immediate;
    raise exception 'P24: se aceptó un proveedor sin teléfono';
  exception when raise_exception then
    assert sqlerrm like 'El proveedor 9001 tiene que tener%', 'P24: error inesperado: ' || sqlerrm;
  end;
  set constraints all deferred;
  raise notice 'P24 proveedor sin teléfono rechazado: OK';

  begin
    delete from email_cliente where id_cliente = 9001;
    set constraints all immediate;
    raise exception 'P25: se borró el único correo del cliente';
  exception when raise_exception then
    assert sqlerrm like 'El cliente 9001 tiene que tener%', 'P25: error inesperado: ' || sqlerrm;
  end;
  set constraints all deferred;
  raise notice 'P25 no se puede borrar el último correo: OK';
end $$;

-- P26: folio VENT generado por la secuencia
-- setval no se deshace con el rollback, por eso al final se regresa la
-- secuencia a como estaba y las ventas reales no se saltan números
do $$
declare
  ultimo_valor bigint;
  ya_se_uso boolean;
  folio_generado varchar;
begin
  select last_value, is_called into ultimo_valor, ya_se_uso from venta_seq;

  perform setval('venta_seq', 41, true);
  insert into venta (id_venta, fecha_venta, id_cliente) values (9006, '2030-01-18', 9001)
  returning num_venta into folio_generado;
  assert folio_generado = 'VENT-042', 'P26: se esperaba VENT-042 y salió ' || folio_generado;

  perform setval('venta_seq', 999, true);
  insert into venta (id_venta, fecha_venta, id_cliente) values (9007, '2030-01-18', 9001)
  returning num_venta into folio_generado;
  assert folio_generado = 'VENT-1000', 'P26: se esperaba VENT-1000 y salió ' || folio_generado;

  perform setval('venta_seq', ultimo_valor, ya_se_uso);
  raise notice 'P26 folio VENT-042 y VENT-1000 generados: OK';
end $$;

-- P27 a P29: datos que no se pueden alterar a mano
do $$
begin
  begin
    update venta set total_venta = 99999 where id_venta = 9001;
    raise exception 'P27: se pudo cambiar total_venta a mano';
  exception when raise_exception then
    assert sqlerrm like 'total_venta se calcula%', 'P27: error inesperado: ' || sqlerrm;
  end;
  raise notice 'P27 total_venta no se captura a mano: OK';

  update incluye set precio_unitario = 0.01, costo_unitario = 0.01 where id_producto = 9001 and id_venta = 9001;
  assert (select precio_unitario from incluye where id_producto = 9001 and id_venta = 9001) = 20
     and (select costo_unitario from incluye where id_producto = 9001 and id_venta = 9001) = 12,
    'P28: el update cambió los precios de la venta';
  assert (select total_venta from venta where id_venta = 9001) = 20, 'P28: total_venta debía seguir en 20';
  raise notice 'P28 los precios de un renglón vendido no cambian: OK';

  begin
    update incluye set id_producto = 9002 where id_producto = 9001 and id_venta = 9001;
    raise exception 'P29: se pudo cambiar el producto del renglón';
  exception when raise_exception then
    assert sqlerrm like 'No se puede cambiar el producto%', 'P29: error inesperado: ' || sqlerrm;
  end;
  raise notice 'P29 no se cambia el producto de un renglón: OK';
end $$;

select setval('venta_seq', last_value, is_called) from secuencia_antes;

rollback;
