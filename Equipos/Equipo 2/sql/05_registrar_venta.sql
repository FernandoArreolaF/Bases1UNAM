create or replace function fn_registrar_venta(
    p_rfc varchar,
    p_codigos varchar[],
    p_cantidades int[]
)
returns varchar
language plpgsql
as $$
declare
    v_num_venta venta.num_venta%type;
begin
    if coalesce(cardinality(p_codigos), 0) = 0 then
        raise exception 'La venta debe contener al menos un artículo.';
    end if;

    if cardinality(p_codigos) is distinct from cardinality(p_cantidades) then
        raise exception 'Cada código de artículo debe tener una cantidad.';
    end if;

    insert into venta (rfc)
    values (p_rfc)
    returning num_venta into v_num_venta;

    insert into detalle_venta (num_venta, codigo_barras, cantidad)
    select v_num_venta, detalle.codigo_barras, detalle.cantidad
    from unnest(p_codigos, p_cantidades) as detalle(codigo_barras, cantidad);

    return v_num_venta;
end;
$$;
