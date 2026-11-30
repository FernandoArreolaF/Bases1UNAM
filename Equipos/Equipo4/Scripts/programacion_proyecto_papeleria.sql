-- PROYECTO PAPELERIA - EQUIPO 4
-- Toda la programación de la base: triggers, vista de factura, funciones,
-- vistas del dashboard e índices.
-- Se corre después del ddl y antes del dml.

-- =====================================================================
-- Trigger 1: total por artículo en INCLUYE
-- =====================================================================
-- Calcula total_por_articulo como cantidad * precio_unitario cada vez
-- que se inserta o se modifica un renglón de INCLUYE.
-- Es BEFORE porque modifica el mismo renglón antes de que se guarde.
-- Como corre antes de revisar los NOT NULL y los CHECK, en el insert no
-- hace falta mandar total_por_articulo, el trigger lo llena.

create or replace function fn_total_por_articulo()
returns trigger as $$
begin
  -- new es el renglón que se va a guardar
  -- se calcula el total del artículo y se escribe en el mismo renglón
  new.total_por_articulo := new.cantidad * new.precio_unitario;
  -- se regresa new para que se guarde el renglón con el valor calculado
  return new;
end;
$$ language plpgsql;

create trigger trg_total_por_articulo
before insert or update on incluye
for each row execute function fn_total_por_articulo();

-- =====================================================================
-- Trigger 2: total de la venta en VENTA
-- =====================================================================
-- Cada vez que se inserta, modifica o borra un renglón de INCLUYE,
-- vuelve a sumar los total_por_articulo de esa venta y guarda el
-- resultado en venta.total_venta.
-- Es AFTER porque la suma debe tomar en cuenta el renglón que ya se
-- guardó (o que ya se borró).
-- No suma ni resta solo lo que cambió, recalcula el total completo.

create or replace function fn_total_venta()
returns trigger as $$
declare
-- número de la venta a la que pertenece el renglón que cambió
  v_id_venta numeric(10,0);
begin
  -- se obtiene el id de la venta
  -- en un DELETE no existe new, por eso se toma de old (el renglón borrado)
  -- en INSERT y UPDATE se toma de new
  -- tg_op la llena PostgreSQL con 'INSERT', 'UPDATE' o 'DELETE', es una variable de postgresql
  if tg_op = 'DELETE' then
    v_id_venta := old.id_venta;
  else
    v_id_venta := new.id_venta;
  end if;

  -- se suman los artículos que quedan en INCLUYE para esa venta
  -- si ya no queda ninguno, sum regresa null y coalesce lo cambia por 0
  -- así total_venta no rompe la restricción NOT NULL
  update venta
     set total_venta = coalesce((select sum(total_por_articulo)
                                   from incluye
                                  where id_venta = v_id_venta), 0)
   where id_venta = v_id_venta;

  -- en un trigger AFTER el valor de retorno no se usa, se regresa null
  return null;
end;
$$ language plpgsql;

create trigger trg_total_venta
after insert or update or delete on incluye
for each row execute function fn_total_venta();

-- 3. Al menos un correo por cliente y un teléfono por proveedor
-- Son constraint triggers diferidos, se revisan hasta el commit. Así se
-- puede insertar el cliente y después sus correos en la misma transacción.
-- También revisan que no se borre el último correo o teléfono.

create or replace function fn_cliente_con_correo()
returns trigger as $$
declare
  cliente_revisado numeric(10,0);
begin
  if tg_table_name = 'cliente' then
    cliente_revisado := new.id_cliente;
  else
    cliente_revisado := old.id_cliente;
  end if;

  if exists (select 1 from cliente where id_cliente = cliente_revisado)
     and not exists (select 1 from email_cliente where id_cliente = cliente_revisado) then
    raise exception 'El cliente % tiene que tener al menos un correo', cliente_revisado;
  end if;
  return null;
end;
$$ language plpgsql;

create constraint trigger trg_cliente_con_correo
after insert on cliente
deferrable initially deferred
for each row execute function fn_cliente_con_correo();

create constraint trigger trg_correo_de_cliente
after update or delete on email_cliente
deferrable initially deferred
for each row execute function fn_cliente_con_correo();

create or replace function fn_proveedor_con_telefono()
returns trigger as $$
declare
  proveedor_revisado numeric(10,0);
begin
  if tg_table_name = 'proveedor' then
    proveedor_revisado := new.id_proveedor;
  else
    proveedor_revisado := old.id_proveedor;
  end if;

  if exists (select 1 from proveedor where id_proveedor = proveedor_revisado)
     and not exists (select 1 from telefono_proveedor where id_proveedor = proveedor_revisado) then
    raise exception 'El proveedor % tiene que tener al menos un teléfono', proveedor_revisado;
  end if;
  return null;
end;
$$ language plpgsql;

create constraint trigger trg_proveedor_con_telefono
after insert on proveedor
deferrable initially deferred
for each row execute function fn_proveedor_con_telefono();

create constraint trigger trg_telefono_de_proveedor
after update or delete on telefono_proveedor
deferrable initially deferred
for each row execute function fn_proveedor_con_telefono();

-- 4. Trigger de stock
-- Al vender un artículo copia los precios del producto al renglón de incluye
-- y descuenta del stock lo vendido. Si el stock llegaría a 0 la venta se
-- aborta.
-- En un update solo descuenta la diferencia de piezas y deja los precios con
-- los que se vendió. No se puede cambiar el producto de un renglón, para eso
-- se borra y se agrega otro. En un delete regresa las piezas.
-- Se llama trg_stock_incluye porque los triggers BEFORE corren en orden
-- alfabético y este tiene que ir antes de trg_total_por_articulo.

create or replace function fn_stock_incluye()
returns trigger as $$
declare
  producto_vendido producto%rowtype;
  cantidad_a_descontar integer;
  stock_restante integer;
begin
  if tg_op = 'DELETE' then
    update producto
       set stock = stock + old.cantidad
     where id_producto = old.id_producto;
    return old;
  end if;

  if tg_op = 'UPDATE' and new.id_producto <> old.id_producto then
    raise exception 'No se puede cambiar el producto de un renglón, hay que borrarlo y agregar el nuevo';
  end if;

  -- for update bloquea el producto hasta que termine la venta, por si
  -- dos cajas venden lo mismo al mismo tiempo
  select * into producto_vendido
    from producto
   where id_producto = new.id_producto
     for update;

  if not found then
    raise exception 'No existe el producto con id %', new.id_producto;
  end if;

  if tg_op = 'INSERT' then
    new.precio_unitario := producto_vendido.precio_venta;
    new.costo_unitario := producto_vendido.precio_compra;
    cantidad_a_descontar := new.cantidad;
  else
    new.precio_unitario := old.precio_unitario;
    new.costo_unitario := old.costo_unitario;
    cantidad_a_descontar := new.cantidad - old.cantidad;
  end if;

  stock_restante := producto_vendido.stock - cantidad_a_descontar;

  if stock_restante <= 0 then
    raise exception 'Venta cancelada: hay % pieza(s) de "%" y se piden %, el stock llegaría a %',
      producto_vendido.stock, producto_vendido.nombre_producto,
      cantidad_a_descontar, stock_restante;
  end if;

  update producto
     set stock = stock_restante
   where id_producto = new.id_producto;

  return new;
end;
$$ language plpgsql;

create trigger trg_stock_incluye
before insert or update or delete on incluye
for each row execute function fn_stock_incluye();

-- 5. Alerta de stock bajo
-- Va aparte y diferido para que el warning salga hasta el commit, cuando la
-- venta ya se completó. Si la venta se aborta no sale ninguna alerta.

create or replace function fn_alerta_stock()
returns trigger as $$
declare
  producto_vendido producto%rowtype;
begin
  select * into producto_vendido
    from producto
   where id_producto = new.id_producto;

  if producto_vendido.stock < 3 then
    raise warning 'Alerta de stock: quedan % pieza(s) de "%" (código %)',
      producto_vendido.stock, producto_vendido.nombre_producto, producto_vendido.codigo_barras;
  end if;
  return null;
end;
$$ language plpgsql;

create constraint trigger trg_alerta_stock
after insert or update on incluye
deferrable initially deferred
for each row execute function fn_alerta_stock();

-- 6. Folio y total de la venta
-- El folio siempre sale de venta_seq aunque en el insert se mande otro, así
-- no se repiten ni se brincan el formato. Después ya no se puede cambiar.
-- total_venta solo lo puede cambiar trg_total_venta: pg_trigger_depth() es 1
-- cuando el update viene directo de una sentencia y 2 cuando viene de ese
-- trigger.

create or replace function fn_folio_venta()
returns trigger as $$
begin
  if tg_op = 'INSERT' then
    new.num_venta := 'VENT-' || to_char(nextval('venta_seq'), 'FM999999000');
    new.total_venta := 0;
    return new;
  end if;

  if new.num_venta <> old.num_venta then
    raise exception 'El folio % no se puede cambiar', old.num_venta;
  end if;

  if new.total_venta <> old.total_venta and pg_trigger_depth() = 1 then
    raise exception 'total_venta se calcula con los artículos de la venta, no se captura';
  end if;
  return new;
end;
$$ language plpgsql;

create trigger trg_folio_venta
before insert or update on venta
for each row execute function fn_folio_venta();

-- 7. Vista de factura
-- Un renglón por artículo, con los datos de la venta y del cliente.
-- Ejemplo: select * from vista_factura where num_venta = 'VENT-001';

create or replace view vista_factura as
select venta.num_venta,
       venta.fecha_venta,
       cliente.rfc,
       concat_ws(' ', cliente.nombre_cliente, cliente.ap_paterno, cliente.ap_materno) as nombre_cliente,
       cliente.calle || ' ' || cliente.numero || ', col. ' || cliente.colonia
         || ', C.P. ' || cliente.cp || ', ' || cliente.estado as domicilio_cliente,
       (select string_agg(email_cliente.email, ', ' order by email_cliente.email)
          from email_cliente
         where email_cliente.id_cliente = cliente.id_cliente) as correos_cliente,
       producto.codigo_barras,
       producto.nombre_producto,
       incluye.cantidad,
       incluye.precio_unitario,
       incluye.total_por_articulo,
       venta.total_venta
  from venta
  join cliente on cliente.id_cliente = venta.id_cliente
  join incluye on incluye.id_venta = venta.id_venta
  join producto on producto.id_producto = incluye.id_producto;

-- 8. Total vendido y ganancia de un día o de un periodo
-- Si no se manda fecha_fin solo cuenta fecha_inicio. La ganancia sale del
-- precio y costo guardados en incluye, no de los precios actuales.
-- Ejemplo: select * from fn_ventas_periodo('2026-11-01', '2026-11-30');

create or replace function fn_ventas_periodo(fecha_inicio date, fecha_fin date default null)
returns table (total_vendido numeric, ganancia numeric) as $$
  select coalesce(sum(incluye.total_por_articulo), 0),
         coalesce(sum(incluye.cantidad * (incluye.precio_unitario - incluye.costo_unitario)), 0)
    from venta
    join incluye on incluye.id_venta = venta.id_venta
   where venta.fecha_venta between fecha_inicio and coalesce(fecha_fin, fecha_inicio);
$$ language sql stable;

-- 9. Productos con menos de 3 piezas (también salen los que están en 0)

create or replace function fn_productos_stock_bajo()
returns table (nombre_producto varchar, stock integer) as $$
  select producto.nombre_producto, producto.stock
    from producto
   where producto.stock < 3
   order by producto.stock, producto.nombre_producto;
$$ language sql stable;

-- 10. Utilidad por código de barras (precio de venta menos precio de compra)
-- Si el código no existe marca error en lugar de regresar null.

create or replace function fn_utilidad_producto(codigo_buscado varchar)
returns numeric as $$
declare
  utilidad numeric(12,2);
begin
  select precio_venta - precio_compra into utilidad
    from producto
   where codigo_barras = codigo_buscado;

  if not found then
    raise exception 'No hay ningún producto con código de barras %', codigo_buscado;
  end if;

  return utilidad;
end;
$$ language plpgsql stable;

-- 11. Vistas que usa el dashboard

-- monto vendido y ganancia de cada día
create or replace view vista_ventas_por_dia as
select venta.fecha_venta,
       sum(incluye.total_por_articulo) as monto_vendido,
       sum(incluye.cantidad * (incluye.precio_unitario - incluye.costo_unitario)) as ganancia
  from venta
  join incluye on incluye.id_venta = venta.id_venta
 group by venta.fecha_venta;

-- los 10 productos con más piezas vendidas
create or replace view vista_top_productos as
select producto.nombre_producto,
       sum(incluye.cantidad) as piezas_vendidas,
       sum(incluye.total_por_articulo) as monto_vendido
  from incluye
  join producto on producto.id_producto = incluye.id_producto
 group by producto.id_producto, producto.nombre_producto
 order by piezas_vendidas desc, producto.nombre_producto
 limit 10;

-- 12. Índices
-- La llave primaria de incluye empieza con id_producto, entonces no ayuda a
-- buscar por id_venta, que es lo que hace trg_total_venta en cada insert.
create index incluye_id_venta_idx on incluye (id_venta);

-- fn_ventas_periodo busca por rango de fechas y la vista de ventas agrupa
-- por día. Es b-tree porque es el que sirve para rangos.
create index venta_fecha_venta_idx on venta (fecha_venta);
