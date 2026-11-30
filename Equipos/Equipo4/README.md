# Proyecto-Final---Equipo-04
Repositorio del proyecto final de Bases de Datos: "Papeleria".

Base de datos en PostgreSQL para una cadena de papelerías (inventario, clientes, proveedores y ventas) y un dashboard en Streamlit con las ventas por día, el top 10 de productos y las alertas de stock.

## Contenido

- `Modelado/MER`: modelo entidad relación y diagrama de dependencias funcionales (Draw.io).
- `Modelado/MR`: modelo relacional (ER/Studio).
- `Scripts/ddl_proyecto_papeleria.sql`: creación de la base y las tablas.
- `Scripts/programacion_proyecto_papeleria.sql`: triggers, vista de factura, funciones, vistas del dashboard e índices.
- `Scripts/dml_proyecto_papeleria.sql`: datos de prueba.
- `Scripts/pruebas_proyecto_papeleria.sql`: pruebas automáticas.
- `Dashboard`: código del dashboard.
- `Documentación`: documento y presentación en español, y su versión en inglés (`Documentation` y `Presentation`).

## Cómo correrlo

Con Docker:

```bash
docker compose up -d
```

El dashboard queda en http://localhost:8501. La versión publicada está en https://papeleria-equipo04.streamlit.app, conectada a la base en Neon. Los pasos sin Docker están en el checklist de despliegue del documento.
