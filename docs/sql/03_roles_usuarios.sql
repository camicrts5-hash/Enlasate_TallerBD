-- =====================================================================
--  ENLÁSATE · Roles y usuarios de PostgreSQL
--  Taller de Bases de Datos · Equipo 16
--
--  Rúbrica 3.1: "Al menos 2 roles/usuarios diferenciados
--               (ej. rol_app y rol_auditor)"
--
--  Ejecutar con el usuario postgres:
--      psql -U postgres -d enlasate -f 03_roles_usuarios.sql
--
--  Orden:
--     1. Se crean los ROLES (sin login, solo agrupan privilegios)
--     2. Se crean los USUARIOS (con login y contraseña)
--     3. Se le asigna un rol a cada usuario
--     4. Se revocan los privilegios públicos (REVOKE ... FROM PUBLIC)
--
--  Contraseña para todos los usuarios:  tbd*26
--  El script se puede volver a ejecutar sin errores.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. ROLES
--    Un rol no inicia sesión (NOLOGIN): solo agrupa privilegios.
-- ---------------------------------------------------------------------

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app') THEN
        CREATE ROLE rol_app WITH NOLOGIN;
        RAISE NOTICE 'Rol rol_app creado.';
    ELSE
        RAISE NOTICE 'El rol rol_app ya existía.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_auditor') THEN
        CREATE ROLE rol_auditor WITH NOLOGIN;
        RAISE NOTICE 'Rol rol_auditor creado.';
    ELSE
        RAISE NOTICE 'El rol rol_auditor ya existía.';
    END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- 2. USUARIOS
-- ---------------------------------------------------------------------

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'user_app') THEN
        CREATE USER user_app WITH PASSWORD 'tbd*26';
        RAISE NOTICE 'Usuario user_app creado.';
    ELSE
        ALTER ROLE user_app WITH LOGIN PASSWORD 'tbd*26';
        RAISE NOTICE 'El usuario user_app ya existía: contraseña actualizada.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'user_auditor') THEN
        CREATE USER user_auditor WITH PASSWORD 'tbd*26';
        RAISE NOTICE 'Usuario user_auditor creado.';
    ELSE
        ALTER ROLE user_auditor WITH LOGIN PASSWORD 'tbd*26';
        RAISE NOTICE 'El usuario user_auditor ya existía: contraseña actualizada.';
    END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- 3. ASIGNACIÓN DE ROLES
-- ---------------------------------------------------------------------

GRANT rol_app     TO user_app;
GRANT rol_auditor TO user_auditor;

-- ---------------------------------------------------------------------
-- 4. REVOCACIÓN DE PRIVILEGIOS PÚBLICOS  (Rúbrica 3.2)
--    Por defecto cualquier usuario conectado podría crear objetos en
--    el esquema public. Se elimina ese permiso.
-- ---------------------------------------------------------------------

REVOKE ALL    ON SCHEMA public FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Se usa el nombre de la base ACTUAL, así funciona aunque la base
-- se llame distinto (no depende de que exista "enlasate")
DO $$
BEGIN
    EXECUTE format('REVOKE ALL ON DATABASE %I FROM PUBLIC', current_database());
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO rol_app, rol_auditor',
                   current_database());
    RAISE NOTICE 'Privilegios ajustados en la base: %', current_database();
END;
$$;

-- Solo se revoca en los esquemas que ya existan
DO $$
DECLARE
    v_esquema TEXT;
BEGIN
    FOREACH v_esquema IN ARRAY ARRAY['catalogo', 'enlasate', 'seguridad', 'auditoria']
    LOOP
        IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = v_esquema) THEN
            EXECUTE format('REVOKE ALL ON SCHEMA %I FROM PUBLIC', v_esquema);
        ELSE
            RAISE NOTICE 'El esquema % no existe todavía; ejecuta 01_schema.sql primero.', v_esquema;
        END IF;
    END LOOP;
END;
$$;

-- ---------------------------------------------------------------------
-- 5. COMPROBACIÓN
-- ---------------------------------------------------------------------

SELECT '=== ROLES Y USUARIOS ===' AS paso;
SELECT rolname     AS nombre,
       rolcanlogin AS login,
       rolsuper    AS superusuario,
       rolcreatedb AS crea_bd,
       rolcreaterole AS crea_roles
  FROM pg_roles
 WHERE rolname IN ('rol_app', 'rol_auditor', 'user_app', 'user_auditor')
 ORDER BY rolcanlogin, rolname;

SELECT '=== ROL DE CADA USUARIO ===' AS paso;
SELECT u.rolname AS usuario, m.rolname AS rol
  FROM pg_auth_members am
  JOIN pg_roles u ON u.oid = am.member
  JOIN pg_roles m ON m.oid = am.roleid
 WHERE u.rolname LIKE 'user_%'
 ORDER BY u.rolname;

SELECT '=== PUBLIC YA NO PUEDE CREAR EN NINGUN ESQUEMA ===' AS paso;
SELECT nspname AS esquema,
       has_schema_privilege('public', nspname, 'CREATE') AS public_puede_crear
  FROM pg_namespace
 WHERE nspname IN ('public', 'catalogo', 'enlasate', 'seguridad', 'auditoria')
 ORDER BY nspname;
