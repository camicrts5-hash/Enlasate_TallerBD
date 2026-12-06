-- =====================================================================
--  ENLÃSATE Â· Funciones, procedimientos y disparadores adicionales
--  Taller de Bases de Datos Â· Equipo 16
--
--  Completa la rÃºbrica:
--    5.4  Procedimiento almacenado 2 con validaciones y excepciones (3 pts)
--    6.1  Trigger BEFORE INSERT/UPDATE que valida una regla de negocio
--         y bloquea con RAISE EXCEPTION                      (5 pts)
--    6.2  Trigger AFTER UPDATE/DELETE de auditorÃ­a           (ya existe)
--
--  Ejecutar DESPUÃ‰S de 01_schema.sql:
--      psql -U postgres -d enlasate -f 06_funciones_extra.sql
-- =====================================================================

SET search_path TO catalogo, enlasate, seguridad, auditoria, public;

-- =====================================================================
-- 5.4  PROCEDIMIENTO 2: registrar un pago con validaciones
--      Valida cliente, empleado, plan, mes, monto y duplicados.
--      Devuelve el id del recibo creado.
-- =====================================================================

CREATE OR REPLACE PROCEDURE enlasate.sp_registrar_pago(
    p_id_cliente  INTEGER,
    p_id_empleado INTEGER,
    p_mes         VARCHAR,
    p_metodo      VARCHAR,
    p_monto       NUMERIC,
    INOUT p_id_recibo INTEGER DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_plan      INTEGER;
    v_estado       VARCHAR(12);
    v_existe       INTEGER;
BEGIN
    -- 1. El cliente debe existir
    SELECT c.id_plan, c.estado_servicio
      INTO v_id_plan, v_estado
      FROM enlasate.cliente c
     WHERE c.id_cliente = p_id_cliente;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El cliente % no existe.', p_id_cliente
            USING HINT = 'Verifica el id del cliente antes de registrar el pago.';
    END IF;

    -- 2. El cliente debe tener plan y servicio activo
    IF v_id_plan IS NULL THEN
        RAISE EXCEPTION 'El cliente % no tiene un plan asignado.', p_id_cliente;
    END IF;

    IF v_estado <> 'Activo' THEN
        RAISE EXCEPTION 'El cliente % estÃ¡ en estado %, no se puede cobrar.',
            p_id_cliente, v_estado;
    END IF;

    -- 3. El empleado que cobra debe existir
    IF NOT EXISTS (SELECT 1 FROM enlasate.empleado WHERE id_empleado = p_id_empleado) THEN
        RAISE EXCEPTION 'El empleado % no existe.', p_id_empleado;
    END IF;

    -- 4. El mes debe tener formato AAAA-MM
    IF p_mes !~ '^[0-9]{4}-(0[1-9]|1[0-2])$' THEN
        RAISE EXCEPTION 'El mes "%" no tiene el formato AAAA-MM.', p_mes;
    END IF;

    -- 5. El monto debe ser mayor que cero
    IF p_monto IS NULL OR p_monto <= 0 THEN
        RAISE EXCEPTION 'El monto debe ser mayor que cero (recibido: %).', p_monto;
    END IF;

    -- 6. El mÃ©todo de pago debe ser vÃ¡lido
    IF p_metodo NOT IN ('Efectivo', 'Transferencia', 'Tarjeta', 'Deposito') THEN
        RAISE EXCEPTION 'MÃ©todo de pago invÃ¡lido: %.', p_metodo;
    END IF;

    -- 7. No debe existir ya un recibo de ese mes para el cliente
    SELECT COUNT(*) INTO v_existe
      FROM enlasate.recibo r
     WHERE r.id_cliente = p_id_cliente
       AND r.mes_correspondiente = p_mes;

    IF v_existe > 0 THEN
        RAISE EXCEPTION 'El cliente % ya tiene un recibo del mes %.',
            p_id_cliente, p_mes
            USING HINT = 'Consulta el recibo existente antes de volver a cobrar.';
    END IF;

    -- 8. Registrar el pago
    INSERT INTO enlasate.recibo (id_cliente, id_empleado, id_plan,
                                 mes_correspondiente, metodo_pago, monto)
    VALUES (p_id_cliente, p_id_empleado, v_id_plan, p_mes, p_metodo, p_monto)
    RETURNING id_recibo INTO p_id_recibo;

END;
$$;

COMMENT ON PROCEDURE enlasate.sp_registrar_pago(INTEGER, INTEGER, VARCHAR, VARCHAR, NUMERIC, INTEGER)
    IS 'Registra un pago validando cliente, empleado, mes, monto y duplicados.';

-- =====================================================================
-- 6.1  TRIGGER BEFORE INSERT/UPDATE
--      Regla de negocio: no se puede cobrar un mes futuro
--      ni un recibo con monto mayor al precio del plan + 20%.
-- =====================================================================

CREATE OR REPLACE FUNCTION enlasate.trg_fn_validar_recibo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_precio NUMERIC(10,2);
    v_hoy    VARCHAR(7) := to_char(CURRENT_DATE, 'YYYY-MM');
BEGIN
    -- No se permite registrar pagos de meses futuros
    IF NEW.mes_correspondiente > v_hoy THEN
        RAISE EXCEPTION 'No se puede cobrar el mes %, es un mes futuro.',
            NEW.mes_correspondiente;
    END IF;

    -- El monto no puede exceder el precio del plan en mÃ¡s de 20%
    SELECT p.precio_mensual INTO v_precio
      FROM enlasate.plan_internet p
     WHERE p.id_plan = NEW.id_plan;

    IF v_precio IS NOT NULL AND NEW.monto > v_precio * 1.20 THEN
        RAISE EXCEPTION 'El monto % excede el precio del plan (%).',
            NEW.monto, v_precio
            USING HINT = 'Verifica el monto cobrado.';
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_before_validar_recibo ON enlasate.recibo;

CREATE TRIGGER trg_before_validar_recibo
    BEFORE INSERT OR UPDATE ON enlasate.recibo
    FOR EACH ROW EXECUTE FUNCTION enlasate.trg_fn_validar_recibo();

-- =====================================================================
--  PRUEBAS
--  Se limpian los datos de prueba para que el script sea repetible
--  y cada validación se captura para mostrar un mensaje controlado.
-- =====================================================================

DELETE FROM enlasate.recibo
 WHERE id_cliente = 5 AND mes_correspondiente = '2026-06';

SELECT '=== 5.4 Pago válido: cliente 5, empleado 4, mes 2026-06 ===' AS paso;
DO $$
DECLARE v_id INTEGER;
BEGIN
    CALL enlasate.sp_registrar_pago(5, 4, '2026-06', 'Efectivo', 500.00, v_id);
    RAISE NOTICE 'Pago registrado con id_recibo = %', v_id;
END;
$$;

SELECT '=== 5.4 Pago duplicado del mismo mes (debe rechazarse) ===' AS paso;
DO $$
DECLARE v_id INTEGER;
BEGIN
    CALL enlasate.sp_registrar_pago(5, 4, '2026-06', 'Efectivo', 500.00, v_id);
    RAISE NOTICE 'ERROR: permitió un pago duplicado';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado correctamente: %', SQLERRM;
END;
$$;

SELECT '=== 5.4 Mes con formato inválido (debe rechazarse) ===' AS paso;
DO $$
DECLARE v_id INTEGER;
BEGIN
    CALL enlasate.sp_registrar_pago(5, 4, 'junio', 'Efectivo', 500.00, v_id);
    RAISE NOTICE 'ERROR: permitió un mes inválido';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado correctamente: %', SQLERRM;
END;
$$;

SELECT '=== 5.4 Monto negativo (debe rechazarse) ===' AS paso;
DO $$
DECLARE v_id INTEGER;
BEGIN
    CALL enlasate.sp_registrar_pago(5, 4, '2026-07', 'Efectivo', -100.00, v_id);
    RAISE NOTICE 'ERROR: permitió un monto negativo';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Rechazado correctamente: %', SQLERRM;
END;
$$;

SELECT '=== 6.1 Trigger: mes futuro (debe bloquear) ===' AS paso;
DO $$
BEGIN
    INSERT INTO enlasate.recibo (id_cliente, id_empleado, id_plan,
                                 mes_correspondiente, metodo_pago, monto)
    VALUES (5, 4, 2, '2099-01', 'Efectivo', 500.00);
    RAISE NOTICE 'ERROR: permitió un mes futuro';
EXCEPTION WHEN raise_exception THEN
    RAISE NOTICE 'Bloqueado por el trigger: %', SQLERRM;
END;
$$;

SELECT '=== 6.1 Trigger: monto mayor al plan (debe bloquear) ===' AS paso;
DO $$
BEGIN
    INSERT INTO enlasate.recibo (id_cliente, id_empleado, id_plan,
                                 mes_correspondiente, metodo_pago, monto)
    VALUES (5, 4, 2, '2026-07', 'Efectivo', 99999.00);
    RAISE NOTICE 'ERROR: permitió un monto excesivo';
EXCEPTION WHEN raise_exception THEN
    RAISE NOTICE 'Bloqueado por el trigger: %', SQLERRM;
END;
$$;

SELECT '=== Resultado final de las pruebas ===' AS paso;
SELECT COUNT(*) AS recibos_cliente_5
  FROM enlasate.recibo
 WHERE id_cliente = 5;