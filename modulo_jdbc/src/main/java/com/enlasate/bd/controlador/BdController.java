package com.enlasate.bd.controlador;

import com.enlasate.bd.servicio.BdService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * Endpoints que demuestran la rúbrica 8:
 *
 *   GET  /api/bd/ping                     8.1 conexión estable
 *   GET  /api/bd/clientes?estado=&limite= 8.2 consulta parametrizada
 *   GET  /api/bd/buscar?texto=            8.2 consulta parametrizada
 *   GET  /api/bd/morosos?mes=             8.3 función
 *   GET  /api/bd/asesor/{id}              8.3 función
 *   GET  /api/bd/total/{id}               8.3 función
 *   POST /api/bd/pagos                    8.3/8.4 procedimiento + rollback
 *   POST /api/bd/clientes                 8.3 procedimiento
 *   GET  /api/bd/vista?limite=            JOIN de las 15 tablas
 */
@RestController
@RequestMapping("/api/bd")
public class BdController {

    private final BdService servicio;

    public BdController(BdService servicio) {
        this.servicio = servicio;
    }

    @GetMapping("/ping")
    public ResponseEntity<Map<String, Object>> ping() {
        return ResponseEntity.ok(servicio.datosConexion());
    }

    @GetMapping("/clientes")
    public ResponseEntity<List<Map<String, Object>>> clientes(
            @RequestParam(defaultValue = "Activo") String estado,
            @RequestParam(defaultValue = "10") int limite) {
        return ResponseEntity.ok(servicio.clientesPorEstado(estado, limite));
    }

    @GetMapping("/buscar")
    public ResponseEntity<List<Map<String, Object>>> buscar(
            @RequestParam String texto) {
        return ResponseEntity.ok(servicio.buscarCliente(texto));
    }

    @GetMapping("/morosos")
    public ResponseEntity<List<Map<String, Object>>> morosos(
            @RequestParam(defaultValue = "2026-11") String mes) {
        return ResponseEntity.ok(servicio.clientesMorosos(mes));
    }

    @GetMapping("/asesor/{id}")
    public ResponseEntity<List<Map<String, Object>>> asesor(@PathVariable int id) {
        return ResponseEntity.ok(servicio.asesorDeCliente(id));
    }

    @GetMapping("/total/{id}")
    public ResponseEntity<Map<String, Object>> total(@PathVariable int id) {
        BigDecimal total = servicio.totalPagado(id);
        return ResponseEntity.ok(Map.of("idCliente", id, "totalPagado", total));
    }

    @PostMapping("/pagos")
    public ResponseEntity<Map<String, Object>> registrarPago(
            @RequestBody PagoRequest peticion) {

        Integer idRecibo = servicio.registrarPago(
                peticion.idCliente(),
                peticion.idEmpleado(),
                peticion.mes(),
                peticion.metodo(),
                peticion.monto());

        return ResponseEntity.ok(Map.of(
                "mensaje", "Pago registrado",
                "idRecibo", idRecibo));
    }

    @PostMapping("/clientes")
    public ResponseEntity<Map<String, Object>> registrarCliente(
            @RequestBody ClienteRequest peticion) {

        Integer idCliente = servicio.registrarCliente(
                peticion.nombre(), peticion.apellido(), peticion.telefono(),
                peticion.email(), peticion.idColonia(), peticion.calle(),
                peticion.numero(), peticion.idPlan(), peticion.idAsesor());

        return ResponseEntity.ok(Map.of(
                "mensaje", "Cliente registrado",
                "idCliente", idCliente));
    }

    @GetMapping("/vista")
    public ResponseEntity<List<Map<String, Object>>> vista(
            @RequestParam(defaultValue = "10") int limite) {
        return ResponseEntity.ok(servicio.vistaClienteCompleto(limite));
    }

    // -----------------------------------------------------------------
    //  Cuerpos de las peticiones
    // -----------------------------------------------------------------
    public record PagoRequest(int idCliente, int idEmpleado, String mes,
                              String metodo, BigDecimal monto) {
    }

    public record ClienteRequest(String nombre, String apellido, String telefono,
                                 String email, int idColonia, String calle,
                                 String numero, int idPlan, int idAsesor) {
    }
}
