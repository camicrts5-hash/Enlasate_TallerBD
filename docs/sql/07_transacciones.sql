-- =====================================================================
--  ENLÁSATE · Transacciones y concurrencia
--  Taller de Bases de Datos · Equipo 16
--
--  Rúbrica 7:
--    7.1  Atomicidad: COMMIT / ROLLBACK ante error de un trigger  (4 pts)
--    7.2  Demostración de SAVEPOINT (ROLLBACK TO SAVEPOINT)       (3 pts)
--    7.3  Demostración en 2 sesiones de niveles de aislamiento    (3 pts)
--
--  Ejecutar conectado a la base enlasate:
--      psql -U postgres -d enlasate -f 07_transacciones.sql
-- =====================================================================

SET search_path TO catalogo, enlasate, seguridad, auditoria, public;

-- =====================================================================
-- 7.1  ATOMICIDAD
--      Se hace un cambio válido y luego uno que viola el trigger.
--      El error se captura para no abortar la sesión: el cambio
--      válido sigue ahí hasta que se decide con COMMIT o ROLLBACK.
-- =====================================================================

SELECT '=== 7.1a Estado ANTES de la transacción ===' AS paso;
SELECT c.id_cliente, c.estado_servicio
  FROM enlasate.cliente c
 WHERE c.id_cliente = 12;

BEGIN;

    -- Paso 1: cambio válido
    UPDATE enlasate.cliente
       SET estado_servicio = 'Moroso'
     WHERE id_cliente = 12;

    SELECT '--- paso 1 aplicado (aún sin confirmar) ---' AS paso;
    SELECT c.id_cliente, c.estado_servicio
      FROM enlasate.cliente c
     WHERE c.id_cliente = 12;

    -- Paso 2: intento que el trigger rechaza
    DO $$
    BEGIN
        INSERT INTO enlasate.recibo
            (id_cliente, id_empleado, id_plan, mes_correspondiente, metodo_pago, monto)
        VALUES (12, 4, 1, '2099-12', 'Efectivo', 300.00);
    EXCEPTION
        WHEN raise_exception THEN
            RAISE NOTICE 'El trigger bloqueó la operación: %', SQLERRM;
    END;
    $$;

    SELECT '--- el paso 1 sigue aplicado dentro de la transacción ---' AS paso;
    SELECT c.id_cliente, c.estado_servicio
      FROM enlasate.cliente c
     WHERE c.id_cliente = 12;

ROLLBACK;

SELECT '=== 7.1b Después del ROLLBACK el cliente debe seguir Activo ===' AS paso;
SELECT c.id_cliente, c.estado_servicio
  FROM enlasate.cliente c
 WHERE c.id_cliente = 12;

SELECT '=== 7.1c Confirmación con COMMIT (el cambio ahora sí queda) ===' AS paso;
BEGIN;
    UPDATE enlasate.cliente SET estado_servicio = 'Moroso' WHERE id_cliente = 12;
COMMIT;

SELECT c.id_cliente, c.estado_servicio
  FROM enlasate.cliente c
 WHERE c.id_cliente = 12;

-- Se deja como estaba para no alterar los datos de prueba
UPDATE enlasate.cliente SET estado_servicio = 'Activo' WHERE id_cliente = 12;

-- =====================================================================
-- 7.2  SAVEPOINT
--      Se crea una dirección, se marca un punto seguro, se intenta un
--      alta que falla (teléfono mal formado) y se regresa al punto:
--      lo anterior al savepoint se conserva.
-- =====================================================================

SELECT '=== 7.2 SAVEPOINT: se conserva lo anterior al punto seguro ===' AS paso;
BEGIN;

    -- Alta correcta
    INSERT INTO enlasate.direccion (id_colonia, calle, numero)
    VALUES (1, 'Calle Savepoint 2', '20');

    SAVEPOINT punto_seguro;

    -- Alta que falla por el CHECK del teléfono (se captura la excepción)
    DO $$
    BEGIN
        INSERT INTO enlasate.persona (nombre, apellido, telefono, email)
        VALUES ('Error', 'Prueba', '123', 'error.savepoint@correo.com');
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'Fallo esperado: el teléfono debe tener 10 dígitos.';
    END;
    $$;

    ROLLBACK TO SAVEPOINT punto_seguro;

    SELECT '--- la dirección creada antes del savepoint se conserva ---' AS paso;
    SELECT d.id_direccion, d.calle, d.numero
      FROM enlasate.direccion d
     WHERE d.calle = 'Calle Savepoint 2';

ROLLBACK;

SELECT '=== 7.2b Después del ROLLBACK la dirección ya no existe ===' AS paso;
SELECT COUNT(*) AS direcciones_savepoint
  FROM enlasate.direccion
 WHERE calle = 'Calle Savepoint 2';

-- =====================================================================
-- 7.3  NIVELES DE AISLAMIENTO EN DOS SESIONES
--
--  Estas pruebas se hacen en DOS terminales.
--
--  ---------------------------------------------------------------
--  PRUEBA A · READ COMMITTED (nivel por defecto)
--  ---------------------------------------------------------------
--  Terminal 1:
--      psql -U postgres -d enlasate
--      BEGIN ISOLATION LEVEL READ COMMITTED;
--      SELECT estado_servicio FROM enlasate.cliente WHERE id_cliente = 13;
--
--  Terminal 2:
--      UPDATE enlasate.cliente SET estado_servicio = 'Moroso'
--       WHERE id_cliente = 13;
--      COMMIT;
--
--  Terminal 1 (sin cerrar la transacción):
--      SELECT estado_servicio FROM enlasate.cliente WHERE id_cliente = 13;
--      -- READ COMMITTED SÍ ve el cambio: 'Moroso'
--      ROLLBACK;
--
--  ---------------------------------------------------------------
--  PRUEBA B · REPEATABLE READ
--  ---------------------------------------------------------------
--  Terminal 1:
--      UPDATE enlasate.cliente SET estado_servicio = 'Activo'
--       WHERE id_cliente = 13;
--      BEGIN ISOLATION LEVEL REPEATABLE READ;
--      SELECT estado_servicio FROM enlasate.cliente WHERE id_cliente = 13;
--      -- dice 'Activo'
--
--  Terminal 2:
--      UPDATE enlasate.cliente SET estado_servicio = 'Moroso'
--       WHERE id_cliente = 13;
--      COMMIT;
--
--  Terminal 1 (sin cerrar la transacción):
--      SELECT estado_servicio FROM enlasate.cliente WHERE id_cliente = 13;
--      -- REPEATABLE READ NO ve el cambio: sigue diciendo 'Activo'
--      ROLLBACK;
--
--  Conclusión: READ COMMITTED lee la última versión confirmada en cada
--  consulta; REPEATABLE READ mantiene la misma fotografía durante toda
--  la transacción.
-- =====================================================================

SELECT '=== 7.3 Nivel de aislamiento de esta sesión ===' AS paso;
SHOW transaction_isolation;

SELECT '=== 7.3 Niveles disponibles en el servidor ===' AS paso;
SELECT name AS parametro, setting AS valor_actual
  FROM pg_settings
 WHERE name IN ('default_transaction_isolation', 'transaction_isolation');
