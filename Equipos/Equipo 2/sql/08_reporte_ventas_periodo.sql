create or replace function public.fn_reporte_ventas(
    p_fecha_inicio date,
    p_fecha_fin date default null
)
returns table (
    monto_vendido numeric,
    ganancia numeric
)
language plpgsql
as $$
declare
    fecha_final date := coalesce(p_fecha_fin, p_fecha_inicio);
begin
    if p_fecha_inicio is null then
        raise exception 'Debes indicar la fecha de inicio.';
    end if;

    if fecha_final < p_fecha_inicio then
        raise exception 'La fecha final debe ser igual o posterior a la inicial.';
    end if;

    return query
    select
        coalesce(sum(d.total_articulo), 0) as monto_vendido,
        coalesce(sum(d.cantidad * (d.precio_unitario - d.costo_unitario)), 0)
            as ganancia
    from public.venta as v
    join public.detalle_venta as d on d.num_venta = v.num_venta
    where v.fecha between p_fecha_inicio and fecha_final;
end;
$$;
