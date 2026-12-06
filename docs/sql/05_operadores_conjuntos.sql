-- =====================================================================
--  ENLÁSATE · Operadores de conjuntos
--  Taller de Bases de Datos · Equipo 16
--
--  Rúbrica 4:
--    4.1  UNION / UNION ALL aplicado a un caso real   (3 pts)
--    4.2  INTERSECT aplicado a un caso real           (3 pts)
--    4.3  EXCEPT aplicado a un caso real              (4 pts)
--
--  Ejecutar conectado a la base enlasate:
--      psql -U postgres -d enlasate -f 05_operadores_conjuntos.sql
-- =====================================================================

SET search_path TO catalogo, enlasate, seguridad, auditoria, public;

-- =====================================================================
-- 4.1  UNION  ·  UNION ALL
--      Caso real: todo el equipo (rentado o comprado) de la empresa.
--      UNION ALL conserva los que aparecen en ambas listas;
--      UNION elimina duplicados.
-- =====================================================================

SELECT '=== 4.1a UNION ALL: equipos rentados + equipos vendidos (con repetidos) ===' AS paso;
SELECT 'Renta' AS tipo, r.id_equipo, e.marca, e.modelo, c.id_cliente
  FROM enlasate.renta  r
  JOIN enlasate.equipo e ON e.id_equipo = r.id_equipo
  JOIN enlasate.cliente c ON c.id_cliente = r.id_cliente
UNION ALL
SELECT 'Compra', co.id_equipo, e.marca, e.modelo, co.id_cliente
  FROM enlasate.compra co
  JOIN enlasate.equipo e ON e.id_equipo = co.id_equipo
ORDER BY id_equipo;

SELECT '=== 4.1b UNION: lista única de clientes que tienen algún equipo ===' AS paso;
SELECT c.id_cliente,
       p.nombre || ' ' || p.apellido AS cliente,
       'Con equipo (renta o compra)' AS motivo
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
 WHERE c.id_cliente IN (SELECT id_cliente FROM enlasate.renta)
UNION
SELECT c.id_cliente,
       p.nombre || ' ' || p.apellido,
       'Con equipo (renta o compra)'
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
 WHERE c.id_cliente IN (SELECT id_cliente FROM enlasate.compra)
ORDER BY id_cliente;

-- =====================================================================
-- 4.2  INTERSECT
--      Caso real: clientes que pagaron enero Y febrero de 2026
--      (clientes al corriente en ambos meses).
-- =====================================================================

SELECT '=== 4.2 INTERSECT: clientes que pagaron 2026-01 y 2026-02 ===' AS paso;
SELECT c.id_cliente, p.nombre || ' ' || p.apellido AS cliente
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
  JOIN enlasate.recibo  r ON r.id_cliente = c.id_cliente
 WHERE r.mes_correspondiente = '2026-01'
INTERSECT
SELECT c.id_cliente, p.nombre || ' ' || p.apellido
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
  JOIN enlasate.recibo  r ON r.id_cliente = c.id_cliente
 WHERE r.mes_correspondiente = '2026-02'
ORDER BY id_cliente;

-- Variante: clientes que rentan y además compraron equipo
-- (en los datos de prueba no hay ninguno, por eso se muestra aparte)
SELECT '=== 4.2b INTERSECT: clientes con renta y con compra ===' AS paso;
SELECT id_cliente FROM enlasate.renta
INTERSECT
SELECT id_cliente FROM enlasate.compra
ORDER BY id_cliente;

-- =====================================================================
-- 4.3  EXCEPT
--      Caso real: clientes activos que NO pagaron el mes 2026-11
--      (los morosos). Es el mismo resultado que la función
--      fn_clientes_morosos_mes, útil para comparar las dos formas.
-- =====================================================================

SELECT '=== 4.3 EXCEPT: clientes activos que no pagaron 2026-11 ===' AS paso;
SELECT c.id_cliente, p.nombre || ' ' || p.apellido AS cliente
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
 WHERE c.estado_servicio = 'Activo'
EXCEPT
SELECT c.id_cliente, p.nombre || ' ' || p.apellido
  FROM enlasate.cliente c
  JOIN enlasate.persona p ON p.id_persona = c.id_persona
  JOIN enlasate.recibo  r ON r.id_cliente = c.id_cliente
 WHERE r.mes_correspondiente = '2026-11'
ORDER BY id_cliente;

-- =====================================================================
-- Extra: comparación con la función (deben coincidir)
-- =====================================================================

SELECT '=== Comprobación: EXCEPT vs función de morosos ===' AS paso;
SELECT (SELECT COUNT(*) FROM (
            SELECT c.id_cliente
              FROM enlasate.cliente c
             WHERE c.estado_servicio = 'Activo'
            EXCEPT
            SELECT r.id_cliente
              FROM enlasate.recibo r
             WHERE r.mes_correspondiente = '2026-11') x) AS con_except,
       (SELECT COUNT(*) FROM enlasate.fn_clientes_morosos_mes('2026-11')) AS con_funcion;
