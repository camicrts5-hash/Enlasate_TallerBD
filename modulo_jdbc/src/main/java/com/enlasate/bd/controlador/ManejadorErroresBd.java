package com.enlasate.bd.controlador;

import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Rúbrica 8.4: captura limpia de las excepciones de PostgreSQL
 * (DataAccessException) SIN perder el rollback.
 *
 * La excepción se captura aquí, fuera del método @Transactional, para
 * que Spring ya haya hecho el ROLLBACK antes de responder al cliente.
 */
@RestControllerAdvice
public class ManejadorErroresBd {

    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<Map<String, Object>> manejarErrorBd(DataAccessException ex) {

        Map<String, Object> cuerpo = new LinkedHashMap<>();
        cuerpo.put("error", "Error en la base de datos");
        cuerpo.put("mensaje", limpiarMensaje(ex.getMostSpecificCause().getMessage()));
        cuerpo.put("tipo", ex.getClass().getSimpleName());

        SQLException sql = null;
        if (ex.getCause() instanceof SQLException s) {
            sql = s;
        } else if (ex.getMostSpecificCause() instanceof SQLException s) {
            sql = s;
        }
        if (sql != null) {
            cuerpo.put("sqlState", sql.getSQLState());
        }

        HttpStatus estado;
        if (ex instanceof DuplicateKeyException) {
            estado = HttpStatus.CONFLICT;            // 409
        } else if (ex instanceof DataIntegrityViolationException) {
            estado = HttpStatus.UNPROCESSABLE_ENTITY; // 422
        } else if (sql != null && "42501".equals(sql.getSQLState())) {
            estado = HttpStatus.FORBIDDEN;            // 403 permisos
        } else {
            estado = HttpStatus.BAD_REQUEST;          // 400
        }

        cuerpo.put("http", estado.value());
        cuerpo.put("rollback", "La transacción fue revertida por Spring");

        return ResponseEntity.status(estado).body(cuerpo);
    }

    /** Deja solo la primera línea del mensaje de PostgreSQL (sin el SQL interno). */
    private String limpiarMensaje(String mensaje) {
        if (mensaje == null) {
            return "Error desconocido";
        }
        String limpio = mensaje;
        int corte = limpio.indexOf("\n");
        if (corte > 0) {
            limpio = limpio.substring(0, corte);
        }
        if (limpio.startsWith("ERROR: ")) {
            limpio = limpio.substring(7);
        }
        return limpio.trim();
    }
}
