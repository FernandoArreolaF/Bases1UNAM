-- PROYECTO PAPELERIA - EQUIPO 4
-- Ejecutar despues del DDL y del script de programacion, en tablas vacias.
-- Tipo de producto: 1 regalo, 2 papeleria, 3 impresion, 4 recarga.
-- Datos binarios de prueba para las fotografias.

BEGIN;

-- 1. Proveedores
INSERT INTO proveedor (id_proveedor, numero, calle, colonia, cp, estado, nombre_prov, razon_social) VALUES
(1,'125','Insurgentes','Roma Norte','06700','CDMX','Distribuidora Escolar','Distribuidora Escolar SA de CV'),
(2,'45','Reforma','Juarez','06600','CDMX','Papeleria Nacional','Papeleria Nacional SA de CV'),
(3,'78','Universidad','Del Valle','03100','CDMX','Regalos Mexico','Regalos Mexico SA de CV'),
(4,'32','Cuauhtemoc','Narvarte','03020','CDMX','Servicios Digitales','Servicios Digitales SA de CV'),
(5,'150','Tlalpan','Portales','03300','CDMX','Distribuidora Creativa','Distribuidora Creativa SA de CV');

-- 2. Productos (stock de ejemplo)
INSERT INTO producto (id_producto, fecha_compra, codigo_barras, nombre_producto, marca, descripcion, precio_compra, precio_venta, stock, foto, tipo_producto) VALUES
(1,'2026-11-01','750100000001','Cuaderno profesional','Scribe','Cuaderno de 100 hojas',25,45,50,decode('01','hex'),2),
(2,'2026-11-01','750100000002','Lapiz HB','Mirado','Lapiz de grafito',3,8,100,decode('02','hex'),2),
(3,'2026-11-02','750100000003','Boligrafo azul','BIC','Boligrafo de tinta azul',5,12,0,decode('03','hex'),2),
(4,'2026-11-02','750100000004','Oso de peluche','Generic','Peluche mediano',80,150,15,decode('04','hex'),1),
(5,'2026-11-03','750100000005','Bolsa de regalo','Decorart','Bolsa decorativa',10,25,40,decode('05','hex'),1),
(6,'2026-11-03','750100000006','Recarga de 100','Telcel','Recarga telefonica',95,100,50,decode('06','hex'),4),
(7,'2026-11-04','750100000007','Impresion blanco y negro','HP','Impresion por hoja',0.50,2,500,decode('07','hex'),3),
(8,'2026-11-04','750100000008','Impresion a color','HP','Impresion a color por hoja',2,5,500,decode('08','hex'),3),
(9,'2026-11-05','750100000009','Marcadores','Sharpie','Paquete de marcadores',40,75,30,decode('09','hex'),2),
(10,'2026-11-05','750100000010','Tijeras escolares','Maped','Tijeras de punta redonda',15,30,35,decode('0A','hex'),2),
(11,'2026-11-05','750100000011','Goma blanca','Pelikan','Goma escolar',4,8,1,decode('0B','hex'),2),
(12,'2026-11-05','750100000012','Regla 30 cm','Maped','Regla de plastico',8,15,2,decode('0C','hex'),2),
(13,'2026-11-06','750100000013','Folder tamano carta','Oxford','Folder de carton',2,5,120,decode('0D','hex'),2),
(14,'2026-11-06','750100000014','Pegamento en barra','Pritt','Lapiz adhesivo de 21 g',12,22,45,decode('0E','hex'),2),
(15,'2026-11-06','750100000015','Colores 12 piezas','Prismacolor','Caja de lapices de colores',35,60,25,decode('0F','hex'),2),
(16,'2026-11-07','750100000016','Calculadora cientifica','Casio','Calculadora de 240 funciones',180,290,6,decode('10','hex'),2),
(17,'2026-11-07','750100000017','Paquete de papel bond','Copamex','Paquete de 500 hojas carta',85,120,20,decode('11','hex'),2),
(18,'2026-11-07','750100000018','Tarjeta de felicitacion','Hallmark','Tarjeta con sobre',15,35,30,decode('12','hex'),1),
(19,'2026-11-08','750100000019','Taza decorada','Decorart','Taza de ceramica con caja',60,110,10,decode('13','hex'),1),
(20,'2026-11-08','750100000020','Recarga de 50','Telcel','Recarga telefonica',47,50,60,decode('14','hex'),4),
(21,'2026-11-08','750100000021','Recarga de 200','Movistar','Recarga telefonica',190,200,30,decode('15','hex'),4),
(22,'2026-11-08','750100000022','Cinta adhesiva','Scotch','Cinta transparente de 33 m',10,18,40,decode('16','hex'),2),
(23,'2026-11-08','750100000023','Corrector liquido','BIC','Corrector de 20 ml',14,25,4,decode('17','hex'),2),
(24,'2026-11-08','750100000024','Engrapadora','Swingline','Engrapadora de escritorio',55,95,8,decode('18','hex'),2);

-- 3. Clientes
INSERT INTO cliente (id_cliente, rfc, nombre_cliente, ap_paterno, ap_materno, estado, cp, colonia, numero, calle) VALUES
(1,'GAML000315A01','Luis','Garcia','Martinez','CDMX','03100','Del Valle','25','Amores'),
(2,'LOPA010520B02','Ana','Lopez','Perez','CDMX','03020','Narvarte','40','Xola'),
(3,'HERS990810C03','Sofia','Hernandez','Ramirez','CDMX','06700','Roma Norte','18','Colima'),
(4,'ROMC020112D04','Carlos','Rodriguez','Morales','CDMX','03300','Portales','90','Municipio Libre'),
(5,'TOVE000625E05','Elena','Torres','Vega','CDMX','06600','Juarez','15','Londres');

-- 4. Telefonos de proveedores
INSERT INTO telefono_proveedor (id_proveedor, telefono) VALUES
(1,'5500000001'),(1,'5500000002'),(2,'5500000003'),(3,'5500000004'),(4,'5500000005'),(5,'5500000006'),(5,'5500000007');

-- 5. Correos de clientes
INSERT INTO email_cliente (id_cliente, email) VALUES
(1,'luis.garcia@example.com'),(1,'luis.personal@example.com'),(2,'ana.lopez@example.com'),(3,'sofia.hernandez@example.com'),(4,'carlos.rodriguez@example.com'),(5,'elena.torres@example.com');

-- 6. Relacion proveedor-producto
INSERT INTO surte (id_proveedor, id_producto) VALUES
(1,1),(1,2),(1,3),(2,1),(2,9),(2,10),(3,4),(3,5),(4,6),(4,7),(4,8),(5,5),(5,9),(5,10),(1,11),(2,12),
(1,13),(2,14),(2,15),(5,16),(2,17),(3,18),(3,19),(4,20),(4,21),(1,22),(5,23),(5,24);

-- 7. Ventas: num_venta se genera con venta_seq; total_venta inicia en cero.
INSERT INTO venta (id_venta, fecha_venta, id_cliente) VALUES
(1,'2026-11-10',1),(2,'2026-11-11',2),(3,'2026-11-12',3),(4,'2026-11-13',4),(5,'2026-11-14',5),(6,'2026-11-14',1),
(7,'2026-11-15',5),
(8,'2026-11-15',5),
(9,'2026-11-16',1),
(10,'2026-11-16',3),
(11,'2026-11-17',4),
(12,'2026-11-18',3),
(13,'2026-11-18',3),
(14,'2026-11-19',1),
(15,'2026-11-19',3),
(16,'2026-11-20',2),
(17,'2026-11-20',2),
(18,'2026-11-20',5),
(19,'2026-11-21',3),
(20,'2026-11-21',3),
(21,'2026-11-22',4),
(22,'2026-11-23',3),
(23,'2026-11-24',2),
(24,'2026-11-24',1),
(25,'2026-11-24',2),
(26,'2026-11-25',2),
(27,'2026-11-25',4),
(28,'2026-11-26',2),
(29,'2026-11-26',5),
(30,'2026-11-27',3),
(31,'2026-11-27',1),
(32,'2026-11-28',4),
(33,'2026-11-28',3),
(34,'2026-11-28',2);

-- 8. Detalles: ambos totales se calculan mediante los triggers del script de programacion.
INSERT INTO incluye (id_producto, id_venta, cantidad, precio_unitario, costo_unitario) VALUES
(1,1,2,45,25),(2,1,2,8,3),
(4,2,1,150,80),(5,2,1,25,10),
(6,3,1,100,95),
(7,4,10,2,0.50),(8,4,5,5,2),
(9,5,1,75,40),(10,5,2,30,15),
(1,6,1,45,25),(2,6,3,8,3),
(1,7,2,45,25),
(5,8,1,25,10),(22,8,3,18,10),
(5,9,2,25,10),(18,9,1,35,15),
(5,10,2,25,10),(7,10,10,2,0.5),
(9,11,1,75,40),(20,11,1,50,47),
(21,12,3,200,190),
(19,13,3,110,60),
(6,14,1,100,95),(8,14,5,5,2),(13,14,3,5,2),
(1,15,3,45,25),
(2,16,1,8,3),(9,16,2,75,40),
(7,17,11,2,0.5),(13,17,6,5,2),(22,17,3,18,10),
(1,18,1,45,25),(2,18,3,8,3),
(8,19,3,5,2),
(1,20,2,45,25),(13,20,6,5,2),(16,20,3,290,180),
(8,21,13,5,2),
(10,22,2,30,15),(19,22,1,110,60),
(1,23,1,45,25),(8,23,8,5,2),
(5,24,2,25,10),(13,24,5,5,2),
(7,25,2,2,0.5),(13,25,1,5,2),(24,25,1,95,55),
(20,26,3,50,47),
(2,27,5,8,3),(24,27,2,95,55),
(6,28,1,100,95),(7,28,14,2,0.5),(20,28,2,50,47),
(1,29,2,45,25),(18,29,2,35,15),(20,29,1,50,47),
(7,30,11,2,0.5),(13,30,1,5,2),
(24,31,2,95,55),
(2,32,2,8,3),(4,32,2,150,80),(7,32,10,2,0.5),
(18,33,3,35,15),(20,33,3,50,47),
(16,34,1,290,180),(21,34,2,200,190);

COMMIT;
