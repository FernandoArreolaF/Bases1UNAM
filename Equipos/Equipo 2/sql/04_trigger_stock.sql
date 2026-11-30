create or replace function fn_descontar_stock()
returns trigger
language plpgsql
as $$
declare
    stock_actual int;
    stock_restante int;
begin
    -- Obtener el stock, el costo de compra y el precio de venta.
    -- Bloquear la fila de inventario mientras se registra la venta.
    select i.stock, i.precio_compra, a.precio
    into stock_actual, new.costo_unitario, new.precio_unitario
    from inventario i
    inner join articulo a on a.codigo_barras = i.codigo_barras
    where i.codigo_barras = new.codigo_barras
    for update of i;

    if not found then
        raise exception 'Venta abortada: no existe un artículo con el código %.',
            new.codigo_barras;
    end if;

    if new.cantidad is null or new.cantidad <= 0 then
        raise exception 'Venta abortada: la cantidad debe ser mayor que cero.';
    end if;

    stock_restante := stock_actual - new.cantidad;

    if stock_restante <= 0 then
        raise exception
            'Venta abortada: hay % unidades del artículo % y se solicitaron %. Debe quedar al menos una.',
            stock_actual, new.codigo_barras, new.cantidad;
    end if;

    update inventario
    set stock = stock_restante
    where codigo_barras = new.codigo_barras;

    -- Calcular el importe del renglón y sumarlo al total de la venta.
    new.total_articulo := new.cantidad * new.precio_unitario;

    update venta
    set total = total + new.total_articulo
    where num_venta = new.num_venta;

    if stock_restante < 3 then
        raise notice 'Alerta: quedan % unidades del artículo %.',
            stock_restante, new.codigo_barras;
    end if;

    return new;
end;
$$;

drop trigger if exists trg_descontar_stock on detalle_venta;

create trigger trg_descontar_stock
before insert on detalle_venta
for each row
execute function fn_descontar_stock();
