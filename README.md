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
![Modelo Entidad-Relación de las 15 tablas](docs/3.png)

## Diagrama Relacional
![Diagrama Relacional de las 15 tablas](docs/diagrama_15_tablas.png)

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
