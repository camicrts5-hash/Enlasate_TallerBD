# ENCARGADO A KAREN · Documento del proyecto (Taller de Bases de Datos)

Todo lo que sigue está listo. Karen solo tiene que **redactar y armar el documento**.
Los datos técnicos ya están definidos y probados.

- Repositorio: https://github.com/camicrts5-hash/Enlasate_TallerBD
- Scripts SQL: carpeta `docs/sql/` del repositorio
- Diagrama: `docs/sql/../diagrama_15_tablas.png` (misma carpeta de este documento)
- Módulo JDBC: carpeta `modulo_jdbc/` del repositorio

---

## Lo que pide la rúbrica (rubro 1 · 15 puntos)

| Punto | Qué evalua | Puntos |
|---|---|---|
| 1.1 | Planteamiento del problema claro y delimitado | 4 |
| 1.2 | Justificación técnica y operativa del sistema | 4 |
| 1.3 | Objetivo general y objetivos específicos bien redactados | 3 |
| 1.4 | Diagrama ER normalizado (3FN) y **coincidente con las tablas reales** | 4 |

---

## Estructura sugerida del documento

1. Portada
2. Introducción
3. Planteamiento del problema (1.1)
4. Justificación técnica y operativa (1.2)
5. Objetivo general y objetivos específicos (1.3)
6. Alcance del sistema
7. Marco teórico breve (PostgreSQL, normalización, RBAC)
8. Modelo relacional: diagrama de las 15 tablas (1.4)
9. Diccionario de datos
10. Normalización (1FN, 2FN, 3FN)
11. Observaciones de la profesora y cómo se resolvieron
12. Seguridad: roles y usuarios
13. Operadores de conjuntos (UNION, INTERSECT, EXCEPT)
14. Funciones y procedimientos almacenados
15. Disparadores (triggers) y auditoría
16. Transacciones y concurrencia
17. Conexión del backend con PostgreSQL (JDBC)
18. Conclusiones
19. Bibliografía
20. Anexos: scripts SQL completos

---

## 1.1 Planteamiento del problema (material para redactar)

ENLÁSATE es una empresa de internet en Oaxaca que hasta ahora lleva su control
en hojas de cálculo: los clientes, sus planes, los pagos y las fallas reportadas
se anotan en archivos separados. Eso provoca:

- Duplicidad de datos: el mismo cliente aparece con domicilios distintos.
- Pagos que no se pueden auditar: no se sabe quién cobró ni cuándo.
- No hay forma de saber qué clientes deben el mes sin revisar hoja por hoja.
- Cuando alguien borra un cliente, se pierde el historial sin rastro.
- No existe control de quién puede ver o modificar la información.

**Delimitación:** el sistema cubre la gestión de clientes, planes, contratos de
servicio, pagos, equipos en renta o venta, reportes de falla y usuarios con tres
niveles de acceso, para el estado de Oaxaca.

## 1.2 Justificación

**Técnica:** PostgreSQL permite integridad referencial real (llaves foráneas con
`RESTRICT`), restricciones `CHECK`, funciones y procedimientos almacenados,
disparadores y control de acceso por roles. MySQL no se usó porque la profesora
pidió PostgreSQL para esta entrega.

**Operativa:** con la base centralizada, el personal consulta en segundos lo que
antes tomaba revisar hojas de cálculo; el cliente ve su estado de cuenta; y la
empresa tiene evidencia de cada cobro.

## 1.3 Objetivos

**Objetivo general:** diseñar e implementar la base de datos relacional del
sistema ENLÁSATE en PostgreSQL, normalizada a tercera forma normal, con control
de acceso por roles, funciones, procedimientos, disparadores y auditoría.

**Objetivos específicos:**
1. Modelar las 15 tablas que representan el proceso de venta y cobranza del servicio.
2. Normalizar el modelo hasta 3FN para evitar redundancia.
3. Implementar la seguridad con dos roles diferenciados y principio de mínimo privilegio.
4. Desarrollar tres funciones, dos procedimientos y dos disparadores.
5. Documentar las consultas con operadores de conjuntos y transacciones.
6. Conectar el backend en Spring Boot mediante JDBC con el usuario restringido.

---

## 1.4 Las 15 tablas (dictamen final)

### Esquema `catalogo` (3)

| Tabla | Columnas |
|---|---|
| `estado` | id_estado (PK), nombre |
| `municipio` | id_municipio (PK), id_estado (FK), nombre |
| `colonia` | id_colonia (PK), id_municipio (FK), nombre, codigo_postal |

### Esquema `enlasate` (10)

| Tabla | Columnas |
|---|---|
| `persona` | id_persona (PK), nombre, apellido, telefono, email |
| `direccion` | id_direccion (PK), id_colonia (FK), calle, numero, referencia |
| `empleado` | id_empleado (PK), id_persona (FK), id_direccion (FK), puesto |
| `cliente` | id_cliente (PK), id_persona (FK), id_direccion (FK), id_plan (FK), id_asesor (FK), codigo_activacion, fecha_alta, fecha_instalacion, estado_servicio |
| `plan_internet` | id_plan (PK), nombre_plan, velocidad_mbps, precio_mensual |
| `equipo` | id_equipo (PK), marca, modelo, costo_empresa, estado_equipo |
| `recibo` | id_recibo (PK), id_cliente (FK), id_empleado (FK), id_plan (FK), mes_correspondiente, fecha_pago, metodo_pago, monto, estado |
| `compra` | id_compra (PK), id_cliente (FK), id_equipo (FK único), fecha_compra, precio_equipo |
| `renta` | id_renta (PK), id_cliente (FK), id_equipo (FK), fecha_inicio, fecha_fin, renta_mensual_equipo |
| `ticket_soporte` | id_ticket (PK), id_cliente (FK), id_empleado (FK), descripcion_falla, fecha_reporte, estado_ticket |

### Esquema `seguridad` (1)

| Tabla | Columnas |
|---|---|
| `usuario` | id_usuario (PK), id_persona (FK), rol (Admin/Empleado/Cliente), usuario, password, estado_usuario |

### Esquema `auditoria` (1)

| Tabla | Columnas |
|---|---|
| `auditoria_clientes` | id_auditoria (PK), id_cliente, operacion, datos_anteriores, datos_nuevos, usuario_bd, fecha_evento |

---

## Observaciones de la profesora y su solución (esto va en el documento)

La profesora revisó el diagrama entidad-relación y anotó cinco observaciones.
Ninguna era un error: eran relaciones que podían simplificarse.

| # | Observación en el diagrama | Solución aplicada |
|---|---|---|
| 1 | *"¿Es importante? Puede obtenerse por consulta"* sobre la relación **asesora** (Empleado N:M Cliente) | Se eliminó la relación muchos a muchos. El asesor quedó como `cliente.id_asesor` (uno a muchos) y además se expone con la función `fn_asesor_cliente`. |
| 2 | *"¿De dónde viene?"* sobre **Empleado cobra Pago** | Cada `recibo` guarda en `id_empleado` al empleado que cobró. |
| 3 | *"Pago total se cobra, puede ser consulta"* | La tabla no existe: el total se calcula con `SUM(recibo.monto)`, mediante la función `fn_total_pagado_cliente`. |
| 4 | *"¿Qué pasa?"* sobre **Cliente realiza Pago** | El cliente paga a través de su plan: `recibo` apunta a `id_cliente` y a `id_plan`, no hay tabla de pagos suelta. |
| 5 | *"El empleado no tiene domicilio"* | `empleado.id_direccion` referencia la misma tabla `direccion` que usa el cliente. |

---

## Normalización (para la sección 10)

**Primera forma normal (1FN):** todos los atributos son atómicos. El nombre se
separó en `nombre` y `apellido`; el domicilio en calle, número, colonia,
municipio y estado. No hay listas ni campos compuestos.

**Segunda forma normal (2FN):** todas las tablas tienen llave primaria simple.
Los atributos dependen por completo de su llave.

**Tercera forma normal (3FN):** no hay dependencias transitivas.
- El nombre del municipio no se repite en `colonia`: se referencia.
- El nombre del estado no se repite en `municipio`: se referencia.
- El nombre del plan no se repite en `cliente`: se referencia con `id_plan`.
- El asesor no se duplica: se obtiene del cliente y del recibo.
- El total pagado no se almacena: se calcula.

**Por qué se eliminaron `rol` y `notificacion`:**
- `rol` se convirtió en una columna con `CHECK (rol IN ('Admin','Empleado','Cliente'))`,
  porque los roles son un catálogo fijo que no cambia.
- `notificacion` era una bitácora de correos que no forma parte del proceso de
  negocio ni la pide la rúbrica.

---

## Secciones 13 a 17 (material técnico)

**13. Operadores de conjuntos** — en `docs/sql/05_operadores_conjuntos.sql`:
- `UNION` / `UNION ALL`: lista de clientes con equipo rentado o comprado.
- `INTERSECT`: clientes que pagaron enero **y** febrero.
- `EXCEPT`: clientes activos que **no** pagaron el mes (morosos).

**14. Funciones y procedimientos** — en `docs/sql/01_schema.sql` y `06_funciones_extra.sql`:
- `fn_total_pagado_cliente(id)` → monto total pagado.
- `fn_clientes_morosos_mes(mes)` → tabla de clientes que deben ese mes.
- `fn_asesor_cliente(id)` → asesor asignado o derivado de la cobranza.
- `sp_registrar_cliente_completo(...)` → alta de persona + dirección + cliente.
- `sp_registrar_pago(...)` → registra un pago validando cliente, empleado, mes,
  monto, método y duplicados (con `RAISE EXCEPTION`).

**15. Disparadores** —
- `trg_before_validar_recibo` (BEFORE INSERT OR UPDATE): bloquea meses futuros y
  montos mayores al precio del plan.
- `trg_after_audit_cliente` (AFTER UPDATE/DELETE): guarda en
  `auditoria.auditoria_clientes` los datos anteriores y nuevos.
- `trg_before_delete_cliente` (BEFORE DELETE): impide borrar un cliente activo.

**16. Transacciones** — en `docs/sql/07_transacciones.sql`:
- Atomicidad: se hace un cambio válido, falla otro, y el `ROLLBACK` revierte todo.
- `SAVEPOINT`: se conserva lo anterior al punto seguro.
- Aislamiento: guion para dos sesiones comparando `READ COMMITTED` contra
  `REPEATABLE READ`.

**17. JDBC** — en `modulo_jdbc/`:
- Conexión con `user_app` (no con `postgres`).
- Consultas parametrizadas con `?`.
- `SimpleJdbcCall` para invocar `sp_registrar_pago`.
- Manejo de `DataAccessException` con `@RestControllerAdvice` y `@Transactional`.

---

## Seguridad (sección 12)

| Rol PostgreSQL | Puede | No puede |
|---|---|---|
| `rol_app` | SELECT, INSERT, UPDATE, DELETE en catálogo y negocio; SELECT en seguridad; SELECT/INSERT en auditoría | Crear tablas, truncar, borrar la auditoría |
| `rol_auditor` | SELECT en todo | Escribir nada |

| Usuario | Rol | Contraseña |
|---|---|---|
| `user_app` | rol_app | `tbd*26` |
| `user_auditor` | rol_auditor | `tbd*26` |

Además se revocaron los privilegios públicos:
`REVOKE ALL ON SCHEMA public FROM PUBLIC;`

---

## Qué debe subir Karen al repositorio

```
docs/
  documento_final.pdf        ← el documento armado
  diagrama_15_tablas.png     ← la imagen (ya está)
  sql/                       ← los 7 scripts (ya están)
```

Y actualizar el `README.md` con: descripción, tecnologías, instrucciones de
instalación, credenciales, diagrama, URL base de la API y enlaces.

---

## Formato sugerido

- Fuente Arial 11, interlineado 1.5, márgenes de 2.5 cm
- Títulos numerados
- Las tablas del diccionario de datos con 3 columnas: Columna, Tipo, Restricción
- Citar las fuentes en formato APA (PostgreSQL 18, Spring Boot 4, OWASP para inyección SQL)
- Extensión aproximada: 18 a 25 páginas
