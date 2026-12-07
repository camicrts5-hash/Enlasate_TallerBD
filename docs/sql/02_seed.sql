-- =====================================================================
--  ENLÁSATE · Datos de prueba
--  Ejecutar después de 01_schema.sql
-- =====================================================================

SET search_path TO catalogo, enlasate, seguridad, auditoria, public;

TRUNCATE auditoria.auditoria_clientes, enlasate.ticket_soporte,
         enlasate.renta, enlasate.compra,
         enlasate.recibo, enlasate.cliente, enlasate.empleado,
         enlasate.equipo, enlasate.plan_internet,
         seguridad.usuario,
         enlasate.persona, enlasate.direccion,
         catalogo.colonia, catalogo.municipio, catalogo.estado
    RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------------
-- catálogo geográfico
-- ---------------------------------------------------------------------
INSERT INTO catalogo.estado (id_estado, nombre) VALUES
(1, 'Oaxaca'), (2, 'Puebla'), (3, 'Ciudad de México'), (4, 'Veracruz');

INSERT INTO catalogo.municipio (id_municipio, id_estado, nombre) VALUES
(1,  1, 'Oaxaca de Juárez'),
(2,  1, 'San Bartolo Coyotepec'),
(3,  1, 'Santa Cruz Xoxocotlán'),
(4,  1, 'Tlalixtac de Cabrera'),
(5,  1, 'Ocotlán de Morelos'),
(6,  1, 'Santa Lucía del Camino'),
(7,  2, 'Puebla'),
(8,  2, 'San Andrés Cholula'),
(9,  3, 'Coyoacán'),
(10, 4, 'Veracruz');

INSERT INTO catalogo.colonia (id_colonia, id_municipio, nombre, codigo_postal) VALUES
(1,  1, 'Centro',               '68000'),
(2,  1, 'Jalatlaco',            '68020'),
(3,  1, 'Reforma',              '68050'),
(4,  1, 'Xochimilco',           '68120'),
(5,  1, 'San Felipe del Agua',  '68070'),
(6,  1, 'Pueblo Nuevo',         '68130'),
(7,  2, 'San Bartolo',          '71246'),
(8,  3, 'Xoxocotlán Centro',    '68120'),
(9,  3, 'Santa Cruz',           '68125'),
(10, 4, 'Tlalixtac',            '68270'),
(11, 5, 'El Paraíso',           '71510'),
(12, 5, 'Ocotlán Centro',       '71500'),
(13, 6, 'Santa Lucía',          '68150'),
(14, 7, 'La Paz',               '72000'),
(15, 7, 'Centro Puebla',        '72010'),
(16, 8, 'Cholula',              '72810'),
(17, 9, 'Del Valle',            '04100'),
(18, 10, 'Veracruz Centro',     '91700');

-- ---------------------------------------------------------------------
-- personas   (1-5 empleados · 6-25 clientes)
-- ---------------------------------------------------------------------
INSERT INTO enlasate.persona (id_persona, nombre, apellido, telefono, email) VALUES
(1,  'Erendira', 'Ruíz',      '9511000001', 'erandi@enlasate.mx'),
(2,  'Karla',    'Martínez',  '9511000002', 'karla@enlasate.mx'),
(3,  'Olegario', 'Sánchez',   '9511000003', 'admin@enlasate.mx'),
(4,  'María',    'López',     '9511000004', 'maria@enlasate.mx'),
(5,  'Jorge',    'Ramírez',   '9511000005', 'jorge@enlasate.mx'),
(6,  'Camila',   'Ruíz',      '9511234567', 'camila@correo.com'),
(7,  'Luis',     'Hernández', '9512345678', 'luis@correo.com'),
(8,  'Ana',      'López',     '9513456789', 'ana@correo.com'),
(9,  'Jorge',    'Martínez',  '9514567890', 'jorgem@correo.com'),
(10, 'Sofía',    'Gómez',     '9515678901', 'sofia@correo.com'),
(11, 'Diego',    'Ramírez',   '9516789012', 'diego@correo.com'),
(12, 'María',    'Cruz',      '9517890123', 'mariac@correo.com'),
(13, 'Pedro',    'Sánchez',   '9518901234', 'pedro@correo.com'),
(14, 'Lucía',    'Flores',    '9519012345', 'lucia@correo.com'),
(15, 'Raúl',     'Vega',      '9510123456', 'raul@correo.com'),
(16, 'Elena',    'Ortiz',     '9511234500', 'elena@correo.com'),
(17, 'Tomás',    'Ríos',      '9512345601', 'tomas@correo.com'),
(18, 'Irene',    'Ruiz',      '9513456702', 'irene@correo.com'),
(19, 'Sofía',    'Abigail',   '9514567803', 'sofiaa@correo.com'),
(20, 'Bruno',    'Méndez',    '9515678904', 'bruno@correo.com'),
(21, 'Gloria',   'Pérez',     '9516789015', 'gloria@correo.com'),
(22, 'Andrés',   'Castro',    '9517890126', 'andres@correo.com'),
(23, 'Mónica',   'Salazar',   '9518901237', 'monica@correo.com'),
(24, 'Felipe',   'Núñez',     '9519012348', 'felipe@correo.com'),
(25, 'Rosa',     'Domínguez', '9510123459', 'rosa@correo.com');

-- ---------------------------------------------------------------------
-- direcciones   (1-5 empleados · 6-25 clientes)
-- ---------------------------------------------------------------------
INSERT INTO enlasate.direccion (id_direccion, id_colonia, calle, numero, referencia) VALUES
(1,  1,  'Avenida Juárez',          '101', 'Frente al zócalo'),
(2,  2,  'Calle Macedonio Alcalá',  '215', 'Junto a la iglesia'),
(3,  3,  'Avenida Reforma',         '48',  'Edificio azul'),
(4,  4,  'Calle Xochimilco',        '7',   'Portón negro'),
(5,  5,  'Camino San Felipe',       '330', 'Casa de dos pisos'),
(6,  1,  'Calle Aldama',            '77',  'Casa blanca'),
(7,  2,  'Calle García Vigil',      '302', 'Segundo piso'),
(8,  3,  'Avenida Hidalgo',         '15',  'Esquina con Reforma'),
(9,  4,  'Calle Murguía',           '410', 'Frente al parque'),
(10, 5,  'Calle Niños Héroes',      '55',  'Casa de ladrillo'),
(11, 6,  'Calle Morelos',           '9',   'Junto a la tienda'),
(12, 7,  'Calle Juárez',            '12',  'Portón verde'),
(13, 8,  'Avenida Universidad',     '900', 'Edificio gris'),
(14, 9,  'Calle Santa Cruz',        '23',  'Casa con reja'),
(15, 10, 'Calle Tlalixtac',         '55',  'Frente al jardín'),
(16, 11, 'Privada El Paraíso',      '3',   'Al fondo de la privada'),
(17, 12, 'Calle 5 de Mayo',         '120', 'Casa amarilla'),
(18, 13, 'Calle Santa Lucía',       '18',  'Junto a la escuela'),
(19, 14, 'Avenida La Paz',          '202', 'Edificio blanco'),
(20, 15, 'Calle 16 de Septiembre',  '61',  'Frente al mercado'),
(21, 16, 'Avenida Cholula',         '18',  'Casa de esquina'),
(22, 17, 'Calle Del Valle',         '202', 'Edificio rojo'),
(23, 18, 'Calle Independencia',     '45',  'Frente al muelle'),
(24, 1,  'Calle Bustamante',        '808', 'Casa naranja'),
(25, 3,  'Calle Colón',             '12',  'Segundo piso');

-- ---------------------------------------------------------------------
-- seguridad   (el rol se guarda como texto con CHECK:
--              Admin / Empleado / Cliente)
-- ---------------------------------------------------------------------
INSERT INTO seguridad.usuario (id_usuario, id_persona, rol, usuario, password, estado_usuario) VALUES
(1,  3,  'Admin',    'admin',  '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(2,  1,  'Empleado', 'erandi', '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(3,  2,  'Empleado', 'karla',  '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(4,  4,  'Empleado', 'maria',  '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(5,  5,  'Empleado', 'jorge',  '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(6,  6,  'Cliente',  'camila', '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(7,  7,  'Cliente',  'luis',   '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(8,  8,  'Cliente',  'ana',    '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo'),
(9,  19, 'Cliente',  'sofiaa', '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Inactivo'),
(10, 25, 'Cliente',  'rosa',   '$2a$10$MPx.8p8X6yaMXMG/X9zCxOcDRo9ceRCdbo2ohu4XO1h44PrpaEzKW', 'Activo');

-- ---------------------------------------------------------------------
-- planes, equipos y empleados
-- ---------------------------------------------------------------------
INSERT INTO enlasate.plan_internet (id_plan, nombre_plan, velocidad_mbps, precio_mensual) VALUES
(1, 'Básico 10 MB',      10,  300.00),
(2, 'Residencial 20 MB', 20,  500.00),
(3, 'Comercial 50 MB',   50, 1000.00),
(4, 'Premium 100 MB',   100, 1500.00);

INSERT INTO enlasate.equipo (id_equipo, marca, modelo, costo_empresa, estado_equipo) VALUES
(1,  'TP-Link',  'Archer C50',   850.00, 'Rentado'),
(2,  'TP-Link',  'Archer C6',   1200.00, 'Rentado'),
(3,  'Huawei',   'HG8546M',     1500.00, 'Rentado'),
(4,  'Mercusys', 'MW301R',       600.00, 'Disponible'),
(5,  'Ubiquiti', 'LiteBeam AC', 3200.00, 'Rentado'),
(6,  'TP-Link',  'Deco M4',     2400.00, 'Vendido'),
(7,  'Huawei',   'HG8010H',     1100.00, 'Mantenimiento'),
(8,  'Mercusys', 'MW325R',       700.00, 'Disponible'),
(9,  'TP-Link',  'Archer AX10', 1800.00, 'Vendido'),
(10, 'Huawei',   'EG8145V5',    1600.00, 'Rentado');

INSERT INTO enlasate.empleado (id_empleado, id_persona, id_direccion, puesto) VALUES
(1, 1, 1, 'Técnica instaladora'),
(2, 2, 2, 'Atención a clientes'),
(3, 3, 3, 'Administrador'),
(4, 4, 4, 'Cobranza'),
(5, 5, 5, 'Soporte técnico');

-- ---------------------------------------------------------------------
-- clientes   (id_asesor = el empleado que eligió el cliente)
-- ---------------------------------------------------------------------
INSERT INTO enlasate.cliente (id_cliente, id_persona, id_direccion, id_plan, id_asesor,
                              codigo_activacion, fecha_alta, fecha_instalacion, estado_servicio) VALUES
(1,  6,  6,  2, 1,    NULL,       '2025-03-01', '2025-03-05 10:00:00', 'Activo'),
(2,  7,  7,  1, 2,    NULL,       '2025-05-12', '2025-05-15 11:30:00', 'Activo'),
(3,  8,  8,  3, 1,    NULL,       '2025-06-20', '2025-06-22 09:00:00', 'Activo'),
(4,  9,  9,  1, 2,    NULL,       '2025-08-05', '2025-08-07 16:00:00', 'Moroso'),
(5,  10, 10, 2, 4,    NULL,       '2025-09-14', '2025-09-16 12:00:00', 'Activo'),
(6,  11, 11, 2, 1,    NULL,       '2025-10-10', '2025-10-12 10:30:00', 'Activo'),
(7,  12, 12, 3, 2,    NULL,       '2025-11-02', '2025-11-04 15:00:00', 'Activo'),
(8,  13, 13, 1, 4,    NULL,       '2025-12-01', '2025-12-03 09:30:00', 'Inactivo'),
(9,  14, 14, 3, 1,    NULL,       '2026-01-15', '2026-01-17 11:00:00', 'Activo'),
(10, 15, 15, 2, 2,    NULL,       '2026-02-20', '2026-02-22 14:00:00', 'Activo'),
(11, 16, 16, 3, 1,    NULL,       '2026-03-10', '2026-03-12 10:15:00', 'Activo'),
(12, 17, 17, 1, 4,    NULL,       '2026-04-05', '2026-04-07 13:00:00', 'Activo'),
(13, 18, 18, 2, 2,    NULL,       '2026-05-18', '2026-05-20 09:45:00', 'Activo'),
(14, 19, 19, NULL, 3, 'ENL-9001', '2026-11-20', NULL, 'Pendiente'),
(15, 20, 20, NULL, 3, 'ENL-9002', '2026-11-22', NULL, 'Pendiente'),
(16, 21, 21, NULL, 5, 'ENL-9003', '2026-11-25', NULL, 'Pendiente'),
(17, 22, 22, 4, 3,    NULL,       '2026-06-01', '2026-06-03 10:00:00', 'Activo'),
(18, 23, 23, 4, 3,    NULL,       '2026-07-15', '2026-07-17 11:15:00', 'Activo'),
(19, 24, 24, 1, 1,    NULL,       '2026-08-20', '2026-08-22 12:30:00', 'Activo'),
(20, 25, 25, 2, 2,    NULL,       '2026-09-10', '2026-09-12 08:50:00', 'Activo');

-- ---------------------------------------------------------------------
-- recibos
-- ---------------------------------------------------------------------
INSERT INTO enlasate.recibo (id_recibo, id_cliente, id_empleado, id_plan,
                             mes_correspondiente, fecha_pago, metodo_pago, monto) VALUES
(1,  1,  1, 2, '2026-01', '2026-01-05 10:15:00', 'Tarjeta',       500.00),
(2,  1,  1, 2, '2026-02', '2026-02-05 11:20:00', 'Tarjeta',       500.00),
(3,  1,  2, 2, '2026-03', '2026-03-06 09:05:00', 'Transferencia', 500.00),
(4,  2,  2, 1, '2026-01', '2026-01-08 16:40:00', 'Efectivo',      300.00),
(5,  2,  2, 1, '2026-02', '2026-02-08 17:10:00', 'Efectivo',      300.00),
(6,  2,  2, 1, '2026-03', '2026-03-08 16:20:00', 'Efectivo',      300.00),
(7,  3,  1, 3, '2026-01', '2026-01-10 12:00:00', 'Transferencia',1000.00),
(8,  3,  1, 3, '2026-02', '2026-02-10 12:30:00', 'Transferencia',1000.00),
(9,  3,  1, 3, '2026-03', '2026-03-10 12:15:00', 'Transferencia',1000.00),
(10, 4,  2, 1, '2026-01', '2026-01-12 15:00:00', 'Efectivo',      300.00),
(11, 5,  4, 2, '2026-01', '2026-01-15 13:45:00', 'Deposito',      500.00),
(12, 6,  1, 2, '2026-02', '2026-02-16 10:00:00', 'Tarjeta',       500.00),
(13, 7,  2, 3, '2026-02', '2026-02-18 11:15:00', 'Transferencia',1000.00),
(14, 9,  1, 3, '2026-03', '2026-03-20 09:30:00', 'Tarjeta',      1000.00),
(15, 10, 2, 2, '2026-03', '2026-03-22 16:00:00', 'Efectivo',      500.00),
(16, 11, 1, 3, '2026-04', '2026-04-15 10:10:00', 'Transferencia',1000.00),
(17, 12, 4, 1, '2026-05', '2026-05-10 14:00:00', 'Deposito',      300.00),
(18, 13, 2, 2, '2026-06', '2026-06-20 09:00:00', 'Tarjeta',       500.00),
(19, 1,  1, 2, '2026-04', '2026-04-05 10:05:00', 'Tarjeta',       500.00),
(20, 17, 3, 4, '2026-07', '2026-07-05 10:20:00', 'Transferencia',1500.00),
(21, 18, 3, 4, '2026-08', '2026-08-05 11:40:00', 'Tarjeta',      1500.00),
(22, 19, 1, 1, '2026-09', '2026-09-05 09:15:00', 'Efectivo',      300.00),
(23, 20, 2, 2, '2026-10', '2026-10-05 12:50:00', 'Transferencia', 500.00),
(24, 5,  4, 2, '2026-02', '2026-02-15 13:00:00', 'Deposito',      500.00),
(25, 6,  1, 2, '2026-03', '2026-03-16 10:10:00', 'Tarjeta',       500.00),
(26, 7,  2, 3, '2026-03', '2026-03-18 11:25:00', 'Transferencia',1000.00),
(27, 9,  1, 3, '2026-04', '2026-04-20 09:35:00', 'Tarjeta',      1000.00),
(28, 10, 2, 2, '2026-04', '2026-04-22 16:05:00', 'Efectivo',      500.00),
(29, 11, 1, 3, '2026-05', '2026-05-15 10:12:00', 'Transferencia',1000.00),
(30, 12, 4, 1, '2026-06', '2026-06-10 14:05:00', 'Deposito',      300.00),
(31, 13, 2, 2, '2026-07', '2026-07-20 09:02:00', 'Tarjeta',       500.00),
(32, 17, 3, 4, '2026-08', '2026-08-05 10:22:00', 'Transferencia',1500.00),
(33, 18, 3, 4, '2026-09', '2026-09-05 11:45:00', 'Tarjeta',      1500.00),
(34, 19, 1, 1, '2026-10', '2026-10-05 09:18:00', 'Efectivo',      300.00),
(35, 20, 2, 2, '2026-11', '2026-11-05 12:55:00', 'Transferencia', 500.00),
(36, 1,  1, 2, '2026-05', '2026-05-05 10:08:00', 'Tarjeta',       500.00),
(37, 2,  2, 1, '2026-04', '2026-04-08 16:25:00', 'Efectivo',      300.00),
(38, 3,  1, 3, '2026-04', '2026-04-10 12:18:00', 'Transferencia',1000.00),
(39, 5,  4, 2, '2026-03', '2026-03-15 13:05:00', 'Deposito',      500.00),
(40, 6,  1, 2, '2026-04', '2026-04-16 10:12:00', 'Tarjeta',       500.00);

-- ---------------------------------------------------------------------
-- compras y rentas
-- ---------------------------------------------------------------------
INSERT INTO enlasate.compra (id_compra, id_cliente, id_equipo, fecha_compra, precio_equipo) VALUES
(1, 3,  6, '2025-06-25', 2400.00),
(2, 9,  9, '2026-01-20', 1800.00),
(3, 17, 7, '2026-06-05', 1100.00),
(4, 11, 8, '2026-03-15',  700.00),
(5, 19, 4, '2026-08-25',  600.00);

INSERT INTO enlasate.renta (id_renta, id_cliente, id_equipo, fecha_inicio, fecha_fin, renta_mensual_equipo) VALUES
(1, 1,  1, '2025-03-05', NULL, 100.00),
(2, 2,  2, '2025-05-15', NULL, 120.00),
(3, 5,  3, '2025-09-16', NULL, 150.00),
(4, 10, 10,'2026-02-22', NULL, 140.00),
(5, 12, 5, '2026-04-07', NULL, 200.00);

-- ---------------------------------------------------------------------
-- tickets de soporte
-- ---------------------------------------------------------------------
INSERT INTO enlasate.ticket_soporte (id_ticket, id_cliente, id_empleado, descripcion_falla,
                                     fecha_reporte, estado_ticket, fecha_cierre) VALUES
(1, 1, 5, 'El módem no enciende desde ayer.',         '2026-10-02 09:15:00', 'Cerrado',    '2026-10-03 11:00:00'),
(2, 2, 1, 'Internet muy lento en las noches.',        '2026-10-10 18:30:00', 'Cerrado',    '2026-10-12 09:00:00'),
(3, 3, 5, 'Corte de señal intermitente.',             '2026-10-20 14:00:00', 'En proceso', NULL),
(4, 5, 1, 'No tengo servicio desde el lunes.',        '2026-11-02 08:45:00', 'Cerrado',    '2026-11-03 16:00:00'),
(5, 6, 5, 'El router se reinicia solo.',              '2026-11-10 19:20:00', 'Abierto',    NULL),
(6, 9, NULL, 'Quiero cambiar mi contraseña de WiFi.', '2026-11-15 12:00:00', 'Abierto',    NULL),
(7, 14, NULL, 'Solicito la instalación de mi equipo.','2026-11-21 10:30:00', 'Abierto',    NULL),
(8, 13, 4, 'El recibo que me llegó no coincide.',     '2026-11-24 16:45:00', 'En proceso', NULL);

-- =====================================================================
--  Ajuste de secuencias en los cuatro esquemas
-- =====================================================================
DO $$
DECLARE
    r      RECORD;
    v_seq  TEXT;
    v_max  BIGINT;
BEGIN
    FOR r IN
        SELECT table_schema, table_name, column_name
          FROM information_schema.columns
         WHERE table_schema IN ('catalogo', 'enlasate', 'seguridad', 'auditoria')
           AND is_identity = 'YES'
    LOOP
        v_seq := pg_get_serial_sequence(
                     format('%I.%I', r.table_schema, r.table_name), r.column_name);
        EXECUTE format('SELECT COALESCE(MAX(%I), 0) FROM %I.%I',
                       r.column_name, r.table_schema, r.table_name) INTO v_max;
        PERFORM setval(v_seq, GREATEST(v_max, 1), v_max > 0);
    END LOOP;
END;
$$;

-- =====================================================================
--  Verificación
-- =====================================================================
SELECT 'catalogo.estado'   AS tabla, COUNT(*) FROM catalogo.estado
UNION ALL SELECT 'catalogo.municipio',       COUNT(*) FROM catalogo.municipio
UNION ALL SELECT 'catalogo.colonia',         COUNT(*) FROM catalogo.colonia
UNION ALL SELECT 'enlasate.persona',         COUNT(*) FROM enlasate.persona
UNION ALL SELECT 'enlasate.direccion',       COUNT(*) FROM enlasate.direccion
UNION ALL SELECT 'seguridad.usuario',        COUNT(*) FROM seguridad.usuario
UNION ALL SELECT 'enlasate.empleado',        COUNT(*) FROM enlasate.empleado
UNION ALL SELECT 'enlasate.cliente',         COUNT(*) FROM enlasate.cliente
UNION ALL SELECT 'enlasate.plan_internet',   COUNT(*) FROM enlasate.plan_internet
UNION ALL SELECT 'enlasate.equipo',          COUNT(*) FROM enlasate.equipo
UNION ALL SELECT 'enlasate.recibo',          COUNT(*) FROM enlasate.recibo
UNION ALL SELECT 'enlasate.compra',          COUNT(*) FROM enlasate.compra
UNION ALL SELECT 'enlasate.renta',           COUNT(*) FROM enlasate.renta
UNION ALL SELECT 'enlasate.ticket_soporte',  COUNT(*) FROM enlasate.ticket_soporte
UNION ALL SELECT 'auditoria.auditoria_clientes', COUNT(*) FROM auditoria.auditoria_clientes;
