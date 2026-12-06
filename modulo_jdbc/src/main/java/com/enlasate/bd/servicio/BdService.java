package com.enlasate.bd.servicio;

import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Types;
import java.util.List;
import java.util.Map;

/**
 * Acceso a datos con JdbcTemplate.
 *
 * Rúbrica 8.1: conexión JDBC estable (JdbcTemplate / Connection).
 * Rúbrica 8.2: consultas parametrizadas con "?" (evita inyección SQL).
 * Rúbrica 8.3: invocación directa de funciones y procedimientos.
 *
 * Nota sobre los procedimientos:
 *   PostgreSQL exige la instrucción CALL para invocar un PROCEDURE.
 *   El atajo JDBC {call ...} lo traduce el driver a SELECT, y PostgreSQL
 *   responde que es un procedimiento (SQLState 42809). Por eso se usa
 *   CallableStatement con "CALL ..." explícito.
 */
@Service
public class BdService {

    private final JdbcTemplate jdbcTemplate;

    public BdService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // -----------------------------------------------------------------
    // 8.1  Datos de la conexión
    // -----------------------------------------------------------------
    public Map<String, Object> datosConexion() {
        return jdbcTemplate.queryForMap("""
                SELECT current_database() AS base,
                       current_user      AS usuario_conectado,
                       inet_server_addr()::text AS servidor,
                       inet_server_port()       AS puerto,
                       version()          AS version,
                       now()              AS hora_servidor
                """);
    }

    // -----------------------------------------------------------------
    // 8.2  Consulta parametrizada con "?"
    // -----------------------------------------------------------------
    public List<Map<String, Object>> clientesPorEstado(String estado, int limite) {
        String sql = """
                SELECT c.id_cliente,
                       p.nombre || ' ' || p.apellido AS cliente,
                       p.telefono,
                       pl.nombre_plan,
                       col.nombre    AS colonia,
                       mun.nombre    AS municipio,
                       c.estado_servicio
                  FROM enlasate.cliente c
                  JOIN enlasate.persona   p   ON p.id_persona      = c.id_persona
                  JOIN enlasate.direccion d   ON d.id_direccion    = c.id_direccion
                  JOIN catalogo.colonia   col ON col.id_colonia    = d.id_colonia
                  JOIN catalogo.municipio mun ON mun.id_municipio  = col.id_municipio
                  LEFT JOIN enlasate.plan_internet pl ON pl.id_plan = c.id_plan
                 WHERE c.estado_servicio = ?
                 ORDER BY c.id_cliente
                 LIMIT ?
                """;
        return jdbcTemplate.queryForList(sql, estado, limite);
    }

    /** Consulta parametrizada con búsqueda por texto. */
    public List<Map<String, Object>> buscarCliente(String texto) {
        String sql = """
                SELECT c.id_cliente,
                       p.nombre || ' ' || p.apellido AS cliente,
                       p.email,
                       c.estado_servicio
                  FROM enlasate.cliente c
                  JOIN enlasate.persona p ON p.id_persona = c.id_persona
                 WHERE p.nombre ILIKE ? OR p.apellido ILIKE ?
                 ORDER BY p.nombre
                """;
        String patron = "%" + texto + "%";
        return jdbcTemplate.queryForList(sql, patron, patron);
    }

    // -----------------------------------------------------------------
    // 8.3  Funciones almacenadas
    // -----------------------------------------------------------------
    public List<Map<String, Object>> clientesMorosos(String mes) {
        return jdbcTemplate.queryForList(
                "SELECT * FROM enlasate.fn_clientes_morosos_mes(?)", mes);
    }

    public List<Map<String, Object>> asesorDeCliente(int idCliente) {
        return jdbcTemplate.queryForList(
                "SELECT * FROM enlasate.fn_asesor_cliente(?)", idCliente);
    }

    public BigDecimal totalPagado(int idCliente) {
        return jdbcTemplate.queryForObject(
                "SELECT enlasate.fn_total_pagado_cliente(?)",
                BigDecimal.class, idCliente);
    }

    // -----------------------------------------------------------------
    // 8.3 y 8.4  Procedimiento almacenado con @Transactional
    //
    // El método lleva @Transactional: si el procedimiento lanza una
    // excepción (DataAccessException), Spring hace ROLLBACK automático.
    // La excepción NO se captura aquí, sino en ManejadorErroresBd.
    // -----------------------------------------------------------------
    @Transactional
    public Integer registrarPago(int idCliente, int idEmpleado, String mes,
                                 String metodo, BigDecimal monto) {

        return jdbcTemplate.execute((ConnectionCallback<Integer>) conexion -> {
            try (CallableStatement llamada = conexion.prepareCall(
                    "CALL enlasate.sp_registrar_pago(?, ?, ?, ?, ?, ?)")) {

                llamada.setInt(1, idCliente);
                llamada.setInt(2, idEmpleado);
                llamada.setString(3, mes);
                llamada.setString(4, metodo);
                llamada.setBigDecimal(5, monto);
                llamada.registerOutParameter(6, Types.INTEGER);

                llamada.execute();
                return llamada.getInt(6);
            }
        });
    }

    @Transactional
    public Integer registrarCliente(String nombre, String apellido, String telefono,
                                    String email, int idColonia, String calle,
                                    String numero, int idPlan, int idAsesor) {

        return jdbcTemplate.execute((ConnectionCallback<Integer>) conexion -> {
            try (CallableStatement llamada = conexion.prepareCall(
                    "CALL enlasate.sp_registrar_cliente_completo(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")) {

                llamada.setString(1, nombre);
                llamada.setString(2, apellido);
                llamada.setString(3, telefono);
                llamada.setString(4, email);
                llamada.setInt(5, idColonia);
                llamada.setString(6, calle);
                llamada.setString(7, numero);
                llamada.setInt(8, idPlan);
                llamada.setInt(9, idAsesor);
                llamada.registerOutParameter(10, Types.INTEGER);

                llamada.execute();
                return llamada.getInt(10);
            }
        });
    }

    // -----------------------------------------------------------------
    // Vista con el modelo completo
    // -----------------------------------------------------------------
    public List<Map<String, Object>> vistaClienteCompleto(int limite) {
        return jdbcTemplate.queryForList("""
                SELECT id_cliente, cliente, nombre_plan, colonia, codigo_postal,
                       municipio, estado, asesor, estado_servicio
                  FROM enlasate.v_cliente_completo
                 ORDER BY id_cliente
                 LIMIT ?
                """, limite);
    }
}
