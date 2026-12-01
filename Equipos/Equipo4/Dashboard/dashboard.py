# Dashboard de la papelería - Equipo 4
# Pestañas para ver el tablero de ventas y para capturar ventas, productos y
# clientes. Las reglas (stock, alerta, folio, totales, correo obligatorio)
# las aplica la base con sus triggers, aquí solo se mandan los datos y se
# muestra lo que responde.
# La conexión se configura con PGHOST, PGDATABASE, PGUSER y PGPASSWORD.
# streamlit run dashboard.py

import datetime

import altair
import pandas
import psycopg
import streamlit

streamlit.set_page_config(page_title="Papelería - Dashboard", layout="wide")

TIPOS_DE_PRODUCTO = {1: "Regalo", 2: "Papelería", 3: "Impresión", 4: "Recarga"}

# mensajes para las restricciones que la base revisa al guardar
MENSAJES_DE_RESTRICCION = {
    "codigo_barras_uq": "ya hay un producto con ese código de barras.",
    "rfc_uq": "ya hay un cliente con ese RFC.",
    "precio_compra_ck": "el precio de compra tiene que ser mayor a cero.",
    "precio_venta_ck": "el precio de venta tiene que ser mayor a cero.",
}


def consultar(sentencia, parametros=None):
    with psycopg.connect() as conexion:
        cursor = conexion.execute(sentencia, parametros)
        columnas = [columna.name for columna in cursor.description]
        return pandas.DataFrame(cursor.fetchall(), columns=columnas)


def guardar(sentencias):
    # corre todas las sentencias en una sola transacción y regresa los
    # warnings de la base (la alerta de stock sale al hacer commit)
    avisos = []
    with psycopg.connect() as conexion:
        conexion.add_notice_handler(lambda aviso: avisos.append(aviso.message_primary))
        resultado = None
        for sentencia, parametros in sentencias:
            cursor = conexion.execute(sentencia, parametros)
            if cursor.description:
                resultado = cursor.fetchone()
        conexion.commit()
    return resultado, avisos


def mostrar_error(error):
    mensaje = MENSAJES_DE_RESTRICCION.get(error.diag.constraint_name, error.diag.message_primary or str(error))
    streamlit.error(f"No se guardó: {mensaje}")


def mostrar_tablero():
    ventas_por_dia = consultar("select * from vista_ventas_por_dia order by fecha_venta")
    if ventas_por_dia.empty:
        streamlit.info("Todavía no hay ventas registradas.")
        return

    primera_fecha = ventas_por_dia["fecha_venta"].min()
    ultima_fecha = ventas_por_dia["fecha_venta"].max()
    periodo = streamlit.date_input(
        "Periodo", value=(primera_fecha, ultima_fecha), min_value=primera_fecha, max_value=ultima_fecha
    )
    # mientras se elige el rango, date_input regresa solo la fecha de inicio
    fecha_inicio, fecha_fin = periodo if len(periodo) == 2 else (periodo[0], periodo[0])

    totales = consultar("select * from fn_ventas_periodo(%s, %s)", (fecha_inicio, fecha_fin))
    numero_de_ventas = consultar(
        "select count(*) as ventas from venta where fecha_venta between %s and %s", (fecha_inicio, fecha_fin)
    )
    stock_bajo = consultar("select * from fn_productos_stock_bajo()")

    total_vendido = float(totales["total_vendido"][0])
    ganancia = float(totales["ganancia"][0])
    columna_vendido, columna_ganancia, columna_ventas, columna_alertas = streamlit.columns(4)
    columna_vendido.metric("Total vendido", f"${total_vendido:,.2f}")
    columna_ganancia.metric("Ganancia real", f"${ganancia:,.2f}")
    columna_ventas.metric("Ventas", int(numero_de_ventas["ventas"][0]))
    columna_alertas.metric("Productos en alerta", len(stock_bajo))

    # ventas por día, una barra para el monto y otra para la ganancia
    streamlit.subheader("Ingresos por día")
    ventas_del_periodo = ventas_por_dia[ventas_por_dia["fecha_venta"].between(fecha_inicio, fecha_fin)]
    ventas_en_formato_largo = ventas_del_periodo.melt(
        id_vars="fecha_venta",
        value_vars=["monto_vendido", "ganancia"],
        var_name="concepto",
        value_name="pesos",
    ).replace({"monto_vendido": "Monto vendido", "ganancia": "Ganancia real"})
    ventas_en_formato_largo["pesos"] = ventas_en_formato_largo["pesos"].astype(float)
    grafica_por_dia = (
        altair.Chart(ventas_en_formato_largo)
        .mark_bar()
        .encode(
            x=altair.X("yearmonthdate(fecha_venta):T", title="Fecha"),
            xOffset=altair.XOffset("concepto:N", sort=["Monto vendido", "Ganancia real"]),
            y=altair.Y("pesos:Q", title="Pesos"),
            color=altair.Color("concepto:N", title=None, sort=["Monto vendido", "Ganancia real"]),
            tooltip=[
                altair.Tooltip("fecha_venta:T", title="Fecha"),
                altair.Tooltip("concepto:N", title="Concepto"),
                altair.Tooltip("pesos:Q", title="Pesos", format="$,.2f"),
            ],
        )
    )
    streamlit.altair_chart(grafica_por_dia, width="stretch")

    columna_top, columna_stock = streamlit.columns(2)

    # top 10 por piezas vendidas
    with columna_top:
        streamlit.subheader("Top 10 de productos más vendidos")
        top_productos = consultar("select * from vista_top_productos")
        top_productos["piezas_vendidas"] = top_productos["piezas_vendidas"].astype(int)
        grafica_top = (
            altair.Chart(top_productos)
            .mark_bar()
            .encode(
                x=altair.X("piezas_vendidas:Q", title="Piezas vendidas"),
                y=altair.Y("nombre_producto:N", title=None, sort="-x", axis=altair.Axis(labelLimit=250)),
                tooltip=[
                    altair.Tooltip("nombre_producto:N", title="Producto"),
                    altair.Tooltip("piezas_vendidas:Q", title="Piezas"),
                    altair.Tooltip("monto_vendido:Q", title="Monto", format="$,.2f"),
                ],
            )
        )
        streamlit.altair_chart(grafica_top, width="stretch")

    # agotados en rojo y con 1 o 2 piezas en amarillo
    with columna_stock:
        streamlit.subheader("Productos no disponibles o con bajo stock")
        for producto in stock_bajo.itertuples():
            if producto.stock == 0:
                streamlit.error(f"Agotado: {producto.nombre_producto}")
            else:
                streamlit.warning(f"Stock bajo: {producto.nombre_producto}, quedan {producto.stock}")
        if stock_bajo.empty:
            streamlit.success("Todos los productos tienen 3 piezas o más.")


def capturar_venta():
    clientes = consultar(
        "select id_cliente, rfc, concat_ws(' ', nombre_cliente, ap_paterno, ap_materno) as nombre "
        "from cliente order by nombre_cliente"
    )
    productos = consultar(
        "select id_producto, nombre_producto, precio_venta, stock from producto order by nombre_producto"
    )
    if clientes.empty or productos.empty:
        streamlit.info("Primero hay que dar de alta al menos un cliente y un producto.")
        return

    cliente_elegido = streamlit.selectbox(
        "Cliente",
        list(clientes.itertuples()),
        format_func=lambda cliente: f"{cliente.nombre} ({cliente.rfc})",
    )
    fecha_venta = streamlit.date_input("Fecha de la venta", value=datetime.date.today())
    productos_elegidos = streamlit.multiselect(
        "Productos",
        list(productos.itertuples()),
        format_func=lambda producto: (
            f"{producto.nombre_producto}, ${producto.precio_venta:,.2f} ({producto.stock} en bodega)"
        ),
        placeholder="Elige uno o varios productos",
    )
    cantidades = {}
    for producto in productos_elegidos:
        cantidades[producto.id_producto] = streamlit.number_input(
            f"Piezas de {producto.nombre_producto}",
            min_value=1,
            value=1,
            step=1,
            key=f"cantidad_{producto.id_producto}",
        )

    if streamlit.button("Registrar venta", type="primary", disabled=not productos_elegidos):
        # el folio y los totales los pone la base, los precios se copian del producto
        sentencias = [
            (
                "insert into venta (id_venta, fecha_venta, id_cliente) "
                "select coalesce(max(id_venta), 0) + 1, %s, %s from venta",
                (fecha_venta, cliente_elegido.id_cliente),
            )
        ]
        for id_producto, cantidad in cantidades.items():
            sentencias.append(
                (
                    "insert into incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario) "
                    "select id_producto, (select max(id_venta) from venta), %s, precio_venta, precio_compra "
                    "from producto where id_producto = %s",
                    (cantidad, id_producto),
                )
            )
        sentencias.append(
            ("select num_venta, total_venta from venta where id_venta = (select max(id_venta) from venta)", None)
        )
        try:
            venta_guardada, avisos = guardar(sentencias)
        except psycopg.Error as error:
            mostrar_error(error)
            return
        streamlit.success(f"Venta {venta_guardada[0]} registrada por ${venta_guardada[1]:,.2f}")
        for aviso in avisos:
            streamlit.warning(aviso)


def capturar_producto():
    proveedores = consultar("select id_proveedor, nombre_prov from proveedor order by nombre_prov")
    with streamlit.form("nuevo_producto"):
        streamlit.markdown("**Nuevo producto**")
        nombre_producto = streamlit.text_input("Nombre")
        codigo_barras = streamlit.text_input("Código de barras")
        marca = streamlit.text_input("Marca")
        descripcion = streamlit.text_input("Descripción")
        tipo_producto = streamlit.selectbox(
            "Tipo", list(TIPOS_DE_PRODUCTO), format_func=lambda tipo: TIPOS_DE_PRODUCTO[tipo]
        )
        proveedor_elegido = streamlit.selectbox(
            "Proveedor", list(proveedores.itertuples()), format_func=lambda proveedor: proveedor.nombre_prov
        )
        precio_compra = streamlit.number_input("Precio de compra", min_value=0.0, step=1.0)
        precio_venta = streamlit.number_input("Precio de venta", min_value=0.0, step=1.0)
        stock = streamlit.number_input("Piezas en bodega", min_value=0, step=1)
        fecha_compra = streamlit.date_input("Fecha de compra", value=datetime.date.today())
        foto = streamlit.file_uploader("Foto", type=["png", "jpg", "jpeg"])
        if streamlit.form_submit_button("Guardar producto"):
            if foto is None:
                streamlit.error("Falta la foto del producto.")
                return
            sentencias = [
                (
                    "insert into producto (id_producto, fecha_compra, codigo_barras, nombre_producto, marca, "
                    "descripcion, precio_compra, precio_venta, stock, foto, tipo_producto) "
                    "select coalesce(max(id_producto), 0) + 1, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s from producto",
                    (
                        fecha_compra, codigo_barras, nombre_producto, marca, descripcion,
                        precio_compra, precio_venta, stock, foto.getvalue(), tipo_producto,
                    ),
                ),
                (
                    "insert into surte (id_proveedor, id_producto) select %s, max(id_producto) from producto",
                    (proveedor_elegido.id_proveedor,),
                ),
            ]
            try:
                guardar(sentencias)
            except psycopg.Error as error:
                mostrar_error(error)
                return
            streamlit.success(f"Producto {nombre_producto} guardado con {stock} piezas.")

    productos = consultar(
        "select id_producto, nombre_producto, stock from producto order by nombre_producto"
    )
    with streamlit.form("resurtir", clear_on_submit=True):
        streamlit.markdown("**Resurtir**")
        producto_elegido = streamlit.selectbox(
            "Producto",
            list(productos.itertuples()),
            format_func=lambda producto: f"{producto.nombre_producto} ({producto.stock} en bodega)",
        )
        piezas_nuevas = streamlit.number_input("Piezas que llegaron", min_value=1, step=1)
        if streamlit.form_submit_button("Agregar al inventario"):
            guardar(
                [
                    (
                        "update producto set stock = stock + %s where id_producto = %s",
                        (piezas_nuevas, producto_elegido.id_producto),
                    )
                ]
            )
            streamlit.success(f"Se agregaron {piezas_nuevas} piezas de {producto_elegido.nombre_producto}.")

    inventario = consultar(
        "select codigo_barras as \"Código\", nombre_producto as \"Producto\", precio_venta as \"Precio\", "
        "stock as \"Piezas\" from producto order by nombre_producto"
    )
    streamlit.dataframe(inventario, hide_index=True, width="stretch")


def capturar_cliente():
    with streamlit.form("nuevo_cliente"):
        streamlit.markdown("**Nuevo cliente**")
        rfc = streamlit.text_input("RFC")
        nombre_cliente = streamlit.text_input("Nombre")
        apellido_paterno = streamlit.text_input("Apellido paterno")
        apellido_materno = streamlit.text_input("Apellido materno")
        correo = streamlit.text_input("Correo")
        calle = streamlit.text_input("Calle")
        numero = streamlit.text_input("Número")
        colonia = streamlit.text_input("Colonia")
        codigo_postal = streamlit.text_input("Código postal", max_chars=5)
        estado = streamlit.text_input("Estado")
        if streamlit.form_submit_button("Guardar cliente"):
            # si no trae correo la base rechaza al cliente al hacer commit
            sentencias = [
                (
                    "insert into cliente (id_cliente, rfc, nombre_cliente, ap_paterno, ap_materno, estado, cp, "
                    "colonia, numero, calle) "
                    "select coalesce(max(id_cliente), 0) + 1, %s, %s, %s, %s, %s, %s, %s, %s, %s from cliente",
                    (
                        rfc, nombre_cliente, apellido_paterno or None, apellido_materno or None,
                        estado, codigo_postal, colonia, numero, calle,
                    ),
                )
            ]
            if correo:
                sentencias.append(
                    (
                        "insert into email_cliente (id_cliente, email) select max(id_cliente), %s from cliente",
                        (correo,),
                    )
                )
            try:
                guardar(sentencias)
            except psycopg.Error as error:
                mostrar_error(error)
                return
            streamlit.success(f"Cliente {nombre_cliente} guardado.")


streamlit.title("Papelería - Dashboard de ventas")
pestana_tablero, pestana_venta, pestana_productos, pestana_clientes = streamlit.tabs(
    ["Tablero", "Registrar venta", "Productos", "Clientes"]
)
with pestana_tablero:
    mostrar_tablero()
with pestana_venta:
    capturar_venta()
with pestana_productos:
    capturar_producto()
with pestana_clientes:
    capturar_cliente()
