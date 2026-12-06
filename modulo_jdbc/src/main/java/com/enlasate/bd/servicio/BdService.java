package com.enlasate.bd.servicio;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Types;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Acceso a datos con JdbcTemplate.
 *
 * Rúbrica 8.1: conexión JDBC estable (JdbcTemplate / Connection).
 * Rúbrica 8.2: consultas parametrizadas con "?" (evita inyección SQL).
 * Rúbrica 8.3: invocación directa de funciones y procedimientos.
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

    /**
     * Consulta con dos parámetros y búsqueda por texto.
     * El "%" se concatena en SQL, el texto va como parámetro.
     */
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

    public java.math.BigDecimal totalPagado(int idCliente) {
        return jdbcTemplate.queryForObject(
                "SELECT enlasate.fn_total_pagado_cliente(?)",
                java.math.BigDecimal.class, idCliente);
    }

    // -----------------------------------------------------------------
    // 8.3 y 8.4  Procedimiento almacenado con @Transactional
    //
    // El método está anotado con @Transactional: si el procedimiento
    // lanza una excepción (DataAccessException), Spring hace ROLLBACK
    // automáticamente. Por eso la excepción NO se captura aquí, sino
    // en el manejador global: si se capturara dentro, el rollback se
    // perdería.
    // -----------------------------------------------------------------
    @Transactional
    public Integer registrarPago(int idCliente, int idEmpleado, String mes,
                                 String metodo, java.math.BigDecimal monto) {

        SimpleJdbcCall llamada = new SimpleJdbcCall(jdbcTemplate)
                .withSchemaName("enlasate")
                .withProcedureName("sp_registrar_pago")
                .declareParameters(
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_id_cliente", Types.INTEGER),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_id_empleado", Types.INTEGER),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_mes", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_metodo", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_monto", Types.NUMERIC),
                        new org.springframework.jdbc.core.SqlOutParameter(
                                "p_id_recibo", Types.INTEGER)
                );

        Map<String, Object> parametros = new HashMap<>();
        parametros.put("p_id_cliente", idCliente);
        parametros.put("p_id_empleado", idEmpleado);
        parametros.put("p_mes", mes);
        parametros.put("p_metodo", metodo);
        parametros.put("p_monto", monto);

        Map<String, Object> salida = llamada.execute(parametros);
        return (Integer) salida.get("p_id_recibo");
    }

    @Transactional
    public Integer registrarCliente(String nombre, String apellido, String telefono,
                                    String email, int idColonia, String calle,
                                    String numero, int idPlan, int idAsesor) {

        SimpleJdbcCall llamada = new SimpleJdbcCall(jdbcTemplate)
                .withSchemaName("enlasate")
                .withProcedureName("sp_registrar_cliente_completo")
                .declareParameters(
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_nombre", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_apellido", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_telefono", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_email", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_id_colonia", Types.INTEGER),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_calle", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_numero", Types.VARCHAR),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_id_plan", Types.INTEGER),
                        new org.springframework.jdbc.core.SqlParameter(
                                "p_id_asesor", Types.INTEGER),
                        new org.springframework.jdbc.core.SqlOutParameter(
                                "p_id_cliente", Types.INTEGER)
                );

        Map<String, Object> parametros = new HashMap<>();
        parametros.put("p_nombre", nombre);
        parametros.put("p_apellido", apellido);
        parametros.put("p_telefono", telefono);
        parametros.put("p_email", email);
        parametros.put("p_id_colonia", idColonia);
        parametros.put("p_calle", calle);
        parametros.put("p_numero", numero);
        parametros.put("p_id_plan", idPlan);
        parametros.put("p_id_asesor", idAsesor);

        Map<String, Object> salida = llamada.execute(parametros);
        return (Integer) salida.get("p_id_cliente");
    }

    // -----------------------------------------------------------------
    // Consulta con JOIN para mostrar el modelo completo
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
