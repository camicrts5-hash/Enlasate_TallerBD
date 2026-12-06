# ENLÁSATE · Conexión JDBC a PostgreSQL

Módulo de Spring Boot que demuestra el **rubro 8** de la rúbrica del
Taller de Bases de Datos: comunicación del backend con la base de datos
`enlasate_db` mediante JDBC.

---

## Requisitos

| Cosa | Versión |
|---|---|
| Java | 21 |
| Spring Boot | 4.2.0 |
| PostgreSQL | 18 |
| Base de datos | `enlasate_db` (ya creada) |

---

## Configuración

El archivo `src/main/resources/application.properties` ya apunta a:

```
jdbc:postgresql://localhost:5432/enlasate_db
usuario: user_app
contraseña: tbd*26
```

> **Rúbrica 3.3:** el backend se conecta con `user_app`, **no** con
> `postgres`. `user_app` solo puede SELECT/INSERT/UPDATE/DELETE, no
> crear ni borrar tablas.

---

## Cómo ejecutarlo

En PowerShell, dentro de la carpeta del proyecto:

```powershell
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot"
.\mvnw.cmd clean package -DskipTests
java -jar target\bd-jdbc-0.0.1-SNAPSHOT.jar
```

Debe aparecer:

```
Tomcat started on port 8090
Started BdJdbcApplication
```

> El puerto es **8090** para no chocar con el backend de ENLÁSATE (8080).

---

## Los 9 endpoints

### 8.1 Conexión estable

```powershell
curl.exe http://localhost:8090/api/bd/ping
```

```json
{
  "base": "enlasate_db",
  "usuario_conectado": "user_app",
  "servidor": "127.0.0.1",
  "puerto": 5432,
  "version": "PostgreSQL 18.6 ...",
  "hora_servidor": "2026-12-06T05:46:00"
}
```

---

### 8.2 Consulta parametrizada con `?`

```powershell
curl.exe "http://localhost:8090/api/bd/clientes?estado=Activo&limite=5"
```

```powershell
curl.exe "http://localhost:8090/api/bd/buscar?texto=Camila"
```

El código usa:

```java
jdbcTemplate.queryForList(sql, estado, limite);
```

El `?` evita la inyección SQL: si alguien manda
`estado='Activo'; DROP TABLE cliente;` lo trata como texto, no como SQL.

**Prueba de que está protegido:**

```powershell
curl.exe "http://localhost:8090/api/bd/clientes?estado=Activo%27%20OR%201=1--"
```

Devuelve lista vacía (no rompe nada), en lugar de devolver todos.

---

### 8.3 Funciones almacenadas desde Java

```powershell
# fn_clientes_morosos_mes
curl.exe "http://localhost:8090/api/bd/morosos?mes=2026-11"

# fn_asesor_cliente
curl.exe http://localhost:8090/api/bd/asesor/1

# fn_total_pagado_cliente
curl.exe http://localhost:8090/api/bd/total/1
```

Respuestas:

```json
[{"id_empleado":1,"asesor":"Erendira Ruíz","puesto":"Técnica instaladora","origen":"Asignado por el cliente"}]
```

```json
{"idCliente":1,"totalPagado":2500.00}
```

---

### 8.3 Procedimiento almacenado (con parámetro de salida)

```powershell
curl.exe -X POST http://localhost:8090/api/bd/pagos `
  -H "Content-Type: application/json" `
  -d '{\"idCliente\":5,\"idEmpleado\":4,\"mes\":\"2026-12\",\"metodo\":\"Efectivo\",\"monto\":500.00}'
```

```json
{"mensaje":"Pago registrado","idRecibo":46}
```

Se invoca con `SimpleJdbcCall`:

```java
SimpleJdbcCall llamada = new SimpleJdbcCall(jdbcTemplate)
        .withSchemaName("enlasate")
        .withProcedureName("sp_registrar_pago")
        .declareParameters(...);
```

---

### 8.4 Manejo de errores sin perder el rollback

**Pago duplicado:**

```powershell
curl.exe -X POST http://localhost:8090/api/bd/pagos `
  -H "Content-Type: application/json" `
  -d '{\"idCliente\":1,\"idEmpleado\":1,\"mes\":\"2026-01\",\"metodo\":\"Efectivo\",\"monto\":500.00}'
```

```json
{
  "error": "Error en la base de datos",
  "mensaje": "ERROR: El cliente 1 ya tiene un recibo del mes 2026-01.",
  "tipo": "DataAccessException",
  "sqlState": "P0001",
  "http": 400,
  "rollback": "La transacción fue revertida por Spring"
}
```

**Mes futuro (lo bloquea el trigger):**

```powershell
curl.exe -X POST http://localhost:8090/api/bd/pagos `
  -H "Content-Type: application/json" `
  -d '{\"idCliente\":5,\"idEmpleado\":4,\"mes\":\"2099-01\",\"metodo\":\"Efectivo\",\"monto\":500.00}'
```

```json
{
  "mensaje": "ERROR: No se puede cobrar el mes 2099-01, es un mes futuro.",
  "http": 400
}
```

**Por qué el rollback funciona:** el método del servicio lleva
`@Transactional` y la excepción **no se captura dentro** de él, sino en
la clase `ManejadorErroresBd` (`@RestControllerAdvice`). Así Spring
recibe la excepción, hace `ROLLBACK` y después se arma la respuesta.

---

### Vista con el modelo completo

```powershell
curl.exe "http://localhost:8090/api/bd/vista?limite=5"
```

Devuelve cliente, plan, colonia, código postal, municipio, estado y asesor.

---

## Mapa con la rúbrica

| Criterio | Dónde está |
|---|---|
| 8.1 Conexión JDBC estable | `BdService.datosConexion()` + `spring-boot-starter-jdbc` |
| 8.2 Consultas parametrizadas `?` | `clientesPorEstado()` y `buscarCliente()` |
| 8.3 Invocación de funciones y procedimientos | `clientesMorosos()`, `asesorDeCliente()`, `registrarPago()` |
| 8.4 Captura de `DataAccessException` con rollback | `ManejadorErroresBd` + `@Transactional` |

---

## Si algo falla

| Error | Causa | Solución |
|---|---|---|
| `Connection refused` | PostgreSQL apagado | Servicios → `postgresql-x64-18` → Iniciar |
| `password authentication failed` | Contraseña distinta | Revisar que `user_app` tenga `tbd*26` |
| `relation does not exist` | Falta correr `01_schema.sql` | Ejecutar los scripts en orden |
| `permission denied for schema` | Falta el `04_privilegios.sql` | Ejecutarlo sobre `enlasate_db` |
| Puerto 8090 ocupado | Otro programa | Cambiar `server.port` |
