begin;

do $$
declare
    v_num_venta venta.num_venta%type;
begin
    -- 1. Crear la cabecera y guardar el folio que generó PostgreSQL.
    insert into venta (rfc)
    values ('PEPA010203AB1')
    returning num_venta into v_num_venta;

    -- 2. Registrar ambos artículos con el mismo folio.
    insert into detalle_venta (num_venta, codigo_barras, cantidad)
    values
        (v_num_venta, '7500000000011', 3),
        (v_num_venta, '7500000000035', 2);

    raise notice 'Folio registrado: %', v_num_venta;
end;
$$;

commit;
