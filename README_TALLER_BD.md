# ENLÁSATE · Taller de Bases de Datos

Proyecto final del **Equipo 16** para la materia **Taller de Bases de Datos**.
Base de datos relacional en **PostgreSQL** para una empresa proveedora de
internet (WISP/ISP) en Oaxaca, más un módulo de **Spring Boot** que demuestra
la conexión JDBC.

> Para la documentación de la aplicación web (Programación Web), ver [`README.md`](README.md).

**Integrantes**
- Hernández González Karen Yanis
- Ruíz Jiménez Erandi Camila

**Docente:** Velázquez Hernández Maricarmen Montserrat

---

## Diagrama del modelo relacional

![Diagrama de las 15 tablas](docs/diagrama_15_tablas.png)

---

## Documento formal

El documento completo (planteamiento del problema, justificación, objetivos,
normalización, diccionario de datos y evidencias) está en:

**[`docs/documento_final.pdf`](docs/documento_final.pdf)**

---

## Contenido del repositorio

| Carpeta | Qué contiene |
|---|---|
| `docs/sql/` | **Los 7 scripts SQL** de la base de datos |
| `docs/diagrama_15_tablas.png` | Diagrama del modelo relacional |
| `docs/documento_final.pdf` | Documento formal del proyecto |
| `docs/INSTRUCTIVO_DOCUMENTO.md` | Guía usada para redactar el documento |
| `modulo_jdbc/` | Módulo Spring Boot con la conexión JDBC (rubro 8) |
| `backend/` | Backend de la aplicación |
| `frontend/` | Interfaz en React |
| `bruno/` | Colección de pruebas de API |

---

## Base de datos

**Motor:** PostgreSQL 18 · **Base:** `enlasate_db` · **15 tablas en 4 esquemas**

| Esquema | Tablas |
|---|---|
| `catalogo` | estado, municipio, colonia |
| `enlasate` | persona, direccion, empleado, cliente, plan_internet, equipo, recibo, compra, renta, ticket_soporte |
| `seguridad` | usuario |
| `auditoria` | auditoria_clientes |

### Cómo crear la base desde cero

```bash
sudo -u postgres createdb enlasate_db

sudo -u postgres psql -d enlasate_db -f docs/sql/01_schema.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/02_seed.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/03_roles_usuarios.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/04_privilegios.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/05_operadores_conjuntos.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/06_funciones_extra.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/07_transacciones.sql
```

| Script | Contenido |
|---|---|
| `01_schema.sql` | 4 esquemas, 15 tablas, 2 vistas, 3 funciones, 2 procedimientos y 2 triggers |
| `02_seed.sql` | Datos de prueba (4 a 40 registros por tabla) |
| `03_roles_usuarios.sql` | Roles y usuarios de PostgreSQL |
| `04_privilegios.sql` | GRANT/REVOKE por esquema, tabla, secuencia y función |
| `05_operadores_conjuntos.sql` | UNION, INTERSECT y EXCEPT |
| `06_funciones_extra.sql` | Procedimiento con validaciones y trigger de reglas de negocio |
| `07_transacciones.sql` | Atomicidad, SAVEPOINT y niveles de aislamiento |

---

## Usuarios y roles

| Usuario | Rol | Contraseña | Uso |
|---|---|---|---|
| `user_app` | `rol_app` | `tbd*26` | Conexión de la aplicación |
| `user_auditor` | `rol_auditor` | `tbd*26` | Consultas de solo lectura |

La aplicación **no** se conecta con el superusuario `postgres`.

| Rol | Permisos |
|---|---|
| `rol_app` | SELECT, INSERT, UPDATE, DELETE en catálogo y negocio; SELECT en seguridad; SELECT/INSERT en auditoría |
| `rol_auditor` | Solo SELECT en todos los esquemas |

Además se revocaron los privilegios públicos:

```sql
REVOKE ALL ON SCHEMA public FROM PUBLIC;
```

---

## Objetos programables

| Objeto | Tipo | Qué hace |
|---|---|---|
| `fn_total_pagado_cliente(id)` | función | Suma los recibos de un cliente |
| `fn_clientes_morosos_mes(mes)` | función | Clientes activos sin recibo de ese mes |
| `fn_asesor_cliente(id)` | función | Asesor asignado o derivado de la cobranza |
| `sp_registrar_cliente_completo(...)` | procedimiento | Alta de persona + dirección + cliente |
| `sp_registrar_pago(...)` | procedimiento | Registra un pago con siete validaciones |
| `trg_before_validar_recibo` | trigger | Bloquea meses futuros y montos fuera de tarifa |
| `trg_after_audit_cliente` | trigger | Bitácora de cambios y bajas de clientes |
| `trg_before_delete_cliente` | trigger | Impide borrar un cliente activo |

---

## Módulo JDBC (rubro 8)

Demuestra la conexión de Spring Boot con PostgreSQL sin usar el superusuario.

```powershell
cd modulo_jdbc
.\mvnw clean package -DskipTests
java -jar target\bd-jdbc-0.0.1-SNAPSHOT.jar
```

Arranca en el puerto **8090**.

| Método | Ruta | Qué demuestra |
|---|---|---|
| GET | `/api/bd/ping` | Conexión estable y usuario conectado |
| GET | `/api/bd/clientes?estado=Activo&limite=5` | Consulta parametrizada con `?` |
| GET | `/api/bd/buscar?texto=Camila` | Consulta parametrizada |
| GET | `/api/bd/morosos?mes=2026-11` | Función `fn_clientes_morosos_mes` |
| GET | `/api/bd/asesor/1` | Función `fn_asesor_cliente` |
| GET | `/api/bd/total/1` | Función `fn_total_pagado_cliente` |
| POST | `/api/bd/pagos` | Procedimiento `sp_registrar_pago` con `CALL` |
| POST | `/api/bd/clientes` | Procedimiento `sp_registrar_cliente_completo` |

Los errores de PostgreSQL se capturan con `DataAccessException` en un
`@RestControllerAdvice`, y el `@Transactional` garantiza el rollback.

---

## Configuración de la conexión

El archivo `application.properties` no se sube al repositorio. Se usa
`application.properties.example` como plantilla:

```
spring.datasource.url=jdbc:postgresql://localhost:5432/enlasate_db
spring.datasource.username=user_app
spring.datasource.password=tbd*26
```

---

## Enlaces

- Repositorio: https://github.com/camicrts5-hash/Enlasate_TallerBD
- Documento formal: `docs/documento_final.pdf`
- Diagrama: `docs/diagrama_15_tablas.png`
