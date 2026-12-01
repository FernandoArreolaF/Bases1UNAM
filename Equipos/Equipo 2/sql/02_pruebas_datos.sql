insert into proveedor (razon_social, nombre, estado, cp, colonia, calle, numero) values
('Papelería El Chilango', 'Don Chuy Ramírez', 'Ciudad de México', '06020', 'Centro', 'Calle República de Brasil', '12'),
('Distribuidora Los Compadres', 'Doña Chela Pérez', 'Estado de México', '54030', 'Tlalnepantla Centro', 'Av. Hidalgo', '77'),
('Regalos La Güera', 'Mari Carmen Soto', 'Ciudad de México', '04600', 'Coyoacán', 'Calle Aguayo', '9');

insert into telefono_proveedor values
(1, '5555123456'),
(1, '5555123457'),
(2, '5555987654'),
(3, '5555000111');

insert into cliente values
('PEPA010203AB1', 'Pepe Pecas Treviño', 'Ciudad de México', '04510', 'Copilco', 'Calle del Aguacate', '5'),
('TOCH991231XY9', 'Toño Chávez Cruz', 'Ciudad de México', '03100', 'Narvarte', 'Calle Eje Central', '321'),
('RAMM000515ZZ2', 'Memo Ramírez Mendoza', 'Estado de México', '54040', 'Los Reyes', 'Calle Reforma', '14');

insert into email_cliente values
('PEPA010203AB1', 'pepe.pecas@gmail.com'),
('TOCH991231XY9', 'tonito_chavez@hotmail.com'),
('TOCH991231XY9', 'tono.chavez99@gmail.com'),
('RAMM000515ZZ2', 'memo_el_crack@outlook.com');

insert into inventario (codigo_barras, precio_compra, foto, fecha_compra, stock, id_proveedor) values
('7500000000011', 18.00, 'cuaderno.jpg', '2026-11-03', 25, 1),
('7500000000028', 4.00, 'pluma.jpg', '2026-11-03', 40, 1),
('7500000000035', 3.00, 'lapiz.jpg', '2026-11-05', 4, 1),
('7500000000042', 5.00, 'goma.jpg', '2026-11-05', 3, 2),
('7500000000059', 35.00, 'colores.jpg', '2026-11-08', 2, 2),
('7500000000066', 60.00, 'peluche.jpg', '2026-11-10', 8, 3),
('7500000000073', 12.00, 'tarjeta.jpg', '2026-11-10', 12, 3),
('RECARGA-50', 48.00, null, '2026-11-12', 100, 2),
('IMPRESION-BN', 0.50, null, '2026-11-12', 500, 1);

insert into articulo (codigo_barras, tipo, marca, nombre, descripcion, precio) values
('7500000000011', 'papeleria', 'Scribe',    'Cuaderno',       'Cuaderno profesional',         28.00),
('7500000000028', 'papeleria', 'Bic',       'Pluma',          'Pluma azul',                    7.00),
('7500000000035', 'papeleria', 'Mirado',    'Lápiz',          'Lápiz del 2',                   5.00),
('7500000000042', 'papeleria', 'Pelikan',   'Goma',           'Goma blanca',                   9.00),
('7500000000059', 'papeleria', 'Crayola',   'Caja de colores', 'Caja de colores 12 piezas',   55.00),
('7500000000066', 'regalo',    'Genérico',  'Peluche',        'Peluche de oso mediano',      110.00),
('7500000000073', 'regalo',    'Genérico',  'Tarjeta',        'Tarjeta de cumpleaños',        25.00),
('RECARGA-50',    'recarga',   'Telcel',    'Recarga de $50', 'Recarga de 50 pesos',          50.00),
('IMPRESION-BN',  'impresion', 'Copias',    'Impresión B/N',  'Impresión blanco y negro',      2.00);
