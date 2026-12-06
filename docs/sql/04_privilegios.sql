-- =====================================================================
--  ENLÁSATE · Privilegios por rol (RBAC · mínimo privilegio)
--  Taller de Bases de Datos · Equipo 16
--
--  Ejecutar DESPUÉS de 01_schema.sql y 03_roles_usuarios.sql:
--      psql -U postgres -d enlasate -f 04_privilegios.sql
-- =====================================================================

-- =====================================================================
-- 1. PRIVILEGIOS SOBRE LOS ESQUEMAS
-- =====================================================================

-- La aplicación y el auditor solo pueden entrar (USAGE), no crear nada
GRANT USAGE ON SCHEMA catalogo, enlasate, seguridad, auditoria TO rol_app;
GRANT USAGE ON SCHEMA catalogo, enlasate, seguridad, auditoria TO rol_auditor;

-- =====================================================================
-- 2. PRIVILEGIOS SOBRE TABLAS (mínimo privilegio)
-- =====================================================================

-- rol_app: lee, inserta, actualiza y borra en catálogo y negocio
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA catalogo TO rol_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA enlasate TO rol_app;

-- En seguridad (usuarios y roles) solo consulta: no puede darse permisos
GRANT SELECT ON ALL TABLES IN SCHEMA seguridad TO rol_app;

-- En auditoría solo consulta y registra; nunca borra la bitácora
GRANT SELECT, INSERT ON auditoria.auditoria_clientes TO rol_app;

-- rol_auditor: únicamente lectura en todo
GRANT SELECT ON ALL TABLES IN SCHEMA catalogo  TO rol_auditor;
GRANT SELECT ON ALL TABLES IN SCHEMA enlasate  TO rol_auditor;
GRANT SELECT ON ALL TABLES IN SCHEMA seguridad TO rol_auditor;
GRANT SELECT ON ALL TABLES IN SCHEMA auditoria TO rol_auditor;

-- =====================================================================
-- 3. PRIVILEGIOS SOBRE SECUENCIAS
--    Sin USAGE no puede insertar: los ID son IDENTITY (secuencias).
-- =====================================================================

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA catalogo  TO rol_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA enlasate  TO rol_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA seguridad TO rol_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA auditoria TO rol_app;

GRANT SELECT ON ALL SEQUENCES IN SCHEMA catalogo  TO rol_auditor;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA enlasate  TO rol_auditor;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA seguridad TO rol_auditor;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA auditoria TO rol_auditor;

-- =====================================================================
-- 4. PRIVILEGIOS SOBRE VISTAS
-- =====================================================================

GRANT SELECT ON enlasate.v_cliente_completo TO rol_app, rol_auditor;
GRANT SELECT ON enlasate.v_pago_por_cliente TO rol_app, rol_auditor;

-- =====================================================================
-- 5. PRIVILEGIOS SOBRE FUNCIONES Y PROCEDIMIENTOS
-- =====================================================================

GRANT EXECUTE ON FUNCTION enlasate.fn_total_pagado_cliente(INTEGER) TO rol_app, rol_auditor;
GRANT EXECUTE ON FUNCTION enlasate.fn_asesor_cliente(INTEGER)       TO rol_app, rol_auditor;
GRANT EXECUTE ON FUNCTION enlasate.fn_clientes_morosos_mes(VARCHAR) TO rol_app, rol_auditor;
GRANT EXECUTE ON PROCEDURE enlasate.sp_registrar_cliente_completo(
    VARCHAR, VARCHAR, VARCHAR, VARCHAR, INTEGER, VARCHAR, VARCHAR, INTEGER, INTEGER, INTEGER)
    TO rol_app;

-- =====================================================================
-- 6. REVOCACIÓN EXPLÍCITA DEL PÚBLICO (Rúbrica 3.2)
-- =====================================================================

REVOKE ALL ON ALL TABLES    IN SCHEMA catalogo,  enlasate, seguridad, auditoria FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA catalogo,  enlasate, seguridad, auditoria FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA enlasate FROM PUBLIC;

-- =====================================================================
-- 7. PRIVILEGIOS POR DEFECTO (objetos futuros)
-- =====================================================================

ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO rol_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA enlasate  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO rol_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA seguridad GRANT SELECT ON TABLES TO rol_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo  GRANT SELECT ON TABLES TO rol_auditor;
ALTER DEFAULT PRIVILEGES IN SCHEMA enlasate  GRANT SELECT ON TABLES TO rol_auditor;
ALTER DEFAULT PRIVILEGES IN SCHEMA seguridad GRANT SELECT ON TABLES TO rol_auditor;
ALTER DEFAULT PRIVILEGES IN SCHEMA auditoria GRANT SELECT ON TABLES TO rol_auditor;

ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo  GRANT USAGE, SELECT ON SEQUENCES TO rol_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA enlasate  GRANT USAGE, SELECT ON SEQUENCES TO rol_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA seguridad GRANT USAGE, SELECT ON SEQUENCES TO rol_app;

-- =====================================================================
-- 8. MATRIZ DE PERMISOS
-- =====================================================================

--  ROL           | ESQUEMAS | TABLAS (catálogo y negocio)     | SEGURIDAD | AUDITORÍA        | SECUENCIAS
--  --------------|----------|---------------------------------|-----------|------------------|-----------
--  rol_app       | USAGE    | SELECT, INSERT, UPDATE, DELETE  | SELECT    | SELECT, INSERT   | USAGE, SELECT
--  rol_auditor   | USAGE    | SELECT                          | SELECT    | SELECT           | SELECT
--  PUBLIC        | SIN ACCESO (revocado)                                                        |
--
--  USUARIO        | ROL ASIGNADO
--  ---------------|---------------
--  user_app       | rol_app
--  user_auditor   | rol_auditor
