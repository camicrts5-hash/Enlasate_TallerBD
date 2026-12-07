# ENLÁSATE

Sistema de gestión administrativa y operativa para un proveedor de servicios de internet (WISP/ISP) en Oaxaca. Desarrollado para la asignatura de **Taller de Bases de Datos** (Instituto Tecnológico de Oaxaca).

**Integrantes**
- Hernández González Karen Yanis
- Ruíz Jiménez Erandi Camila

**Docente:** Velázquez Hernández Maricarmen Montserrat
**Horario:** 12:00-13:00 P.M.
---

## Arquitectura y tecnologías

- **Base de datos (Taller de BD):** PostgreSQL 18 (`enlasate_db`, 15 tablas en 4 esquemas).
- **Módulo JDBC:** Java 21, Spring Boot 4, `JdbcTemplate` y `CallableStatement` (puerto `8090`).
- **Aplicación web:** Backend en Spring Boot + Spring Security (JWT / OAuth2), Frontend en React 19 + Vite y pruebas de endpoints en Bruno.
- **Despliegue:** https://enlasate.online (`https://enlasate.online/api`)

---

## Modelo Entidad-Relación
![Diagrama de las 15 tablas](docs/3.png)

## Diagrama Relacional
![Diagrama de las 15 tablas](docs/diagrama_15_tablas.png)

La base de datos está normalizada hasta 3FN y dividida en cuatro esquemas:

- `catalogo`: `estado`, `municipio`, `colonia` (con código postal).
- `enlasate`: `persona`, `direccion`, `empleado`, `cliente`, `plan_internet`, `equipo`, `recibo`, `compra`, `renta`, `ticket_soporte`.
- `seguridad`: `usuario`.
- `auditoria`: `auditoria_clientes`.

---

## Instalación de la base de datos

1. Crear la base de datos en PostgreSQL:
```bash
sudo -u postgres createdb enlasate_db
```

2. Ejecutar los scripts de la carpeta `docs/sql/` en orden:

```bash
sudo -u postgres psql -d enlasate_db -f docs/sql/01_schema.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/02_seed.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/03_roles_usuarios.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/04_privilegios.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/05_operadores_conjuntos.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/06_funciones_extra.sql
sudo -u postgres psql -d enlasate_db -f docs/sql/07_transacciones.sql
```

### Roles y credenciales de PostgreSQL

El backend no utiliza el superusuario `postgres`. Se conecta mediante `user_app` bajo el principio de mínimo privilegio y con los permisos del esquema `public` revocados:

| Usuario | Rol | Contraseña | Permisos |
| :--- | :--- | :--- | :--- |
| `user_app` | `rol_app` | `tbd*26` | Lectura y escritura en `catalogo` y `enlasate`; lectura en `seguridad`; lectura e inserción en `auditoria`. |
| `user_auditor` | `rol_auditor` | `tbd*26` | Solo lectura (`SELECT`) en todos los esquemas. |

---

## Ejecución del módulo JDBC

1. Copiar `modulo_jdbc/src/main/resources/application.properties.example` a `application.properties` y verificar los datos de conexión (`jdbc:postgresql://localhost:5432/enlasate_db` con `user_app`).
2. Compilar y ejecutar:

```bash
cd modulo_jdbc
./mvnw clean package -DskipTests
java -jar target/bd-jdbc-0.0.1-SNAPSHOT.jar
```

El servicio escucha en `http://localhost:8090`.

### Endpoints principales (`/api/bd`)

| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `GET` | `/api/bd/ping` | Devuelve la base activa, puerto y usuario conectado (`user_app`). |
| `GET` | `/api/bd/clientes?estado=Activo&limite=5` | Consulta parametrizada (`?`) de clientes por estado. |
| `GET` | `/api/bd/buscar?texto=Camila` | Búsqueda parametrizada (`ILIKE ?`) por nombre o apellido. |
| `GET` | `/api/bd/morosos?mes=2026-11` | Ejecuta `enlasate.fn_clientes_morosos_mes(?)`. |
| `GET` | `/api/bd/asesor/{id}` | Ejecuta `enlasate.fn_asesor_cliente(?)`. |
| `GET` | `/api/bd/total/{id}` | Ejecuta `enlasate.fn_total_pagado_cliente(?)`. |
| `POST` | `/api/bd/pagos` | Invoca `CALL enlasate.sp_registrar_pago(...)` vía `CallableStatement`. |
| `POST` | `/api/bd/clientes` | Invoca `CALL enlasate.sp_registrar_cliente_completo(...)`. |
| `GET` | `/api/bd/vista?limite=5` | Consulta la vista `enlasate.v_cliente_completo`. |

---

## Estructura del proyecto

```text
Enlasate_TallerBD/
├── docs/
│   ├── sql/                     # Scripts DDL, DML, roles, funciones, triggers y transacciones
│   ├── diagrama_15_tablas.png   # Diagrama relacional
│   └── documento_final.pdf      # Documentación formal del proyecto
├── modulo_jdbc/                 # Servicio Spring Boot con conexión JDBC a PostgreSQL
├── backend/                     # API REST principal de la aplicación web
├── frontend/                    # Interfaz de usuario en React
└── bruno/                       # Colección de peticiones para pruebas de API
```

---

## Documentación y enlaces

- Repositorio: [https://github.com/camicrts5-hash/Enlasate_TallerBD](https://github.com/camicrts5-hash/Enlasate_TallerBD)
- Documentación de Taller de Bases de Datos: [`README_TALLER_BD.md`](README_TALLER_BD.md) y `docs/documento_final.pdf`
