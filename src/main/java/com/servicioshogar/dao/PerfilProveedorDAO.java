package com.servicioshogar.dao;

import com.servicioshogar.config.Conexion;
import java.sql.*;
import java.util.*;

public class PerfilProveedorDAO {

    public List<Map<String, Object>> listar() throws SQLException {
        return listar(null, null);
    }

    public List<Map<String, Object>> listar(String busqueda, String especialidad) throws SQLException {
        List<Map<String, Object>> out = new ArrayList<>();
        String q = busqueda == null ? "" : busqueda.trim();
        String esp = especialidad == null ? "" : especialidad.trim();

        String sql = """
            SELECT pp.id, pp.usuario_id, u.nombre,
                   pp.descripcion, pp.foto_url,
                   pp.experiencia_anios, pp.tarifa_referencial,
                   pp.disponibilidad, pp.verificacion,
                   COALESCE(
                       NULLIF(STRING_AGG(DISTINCT COALESCE(c_perfil.nombre, c_serv.nombre), ', '), ''),
                       'Servicios para el hogar'
                   ) AS categorias,
                   COUNT(DISTINCT r.id) AS total_resenas,
                   CASE WHEN COUNT(DISTINCT r.id) > 0 THEN AVG(r.puntuacion) ELSE pp.puntuacion_demo END AS promedio,
                   CASE WHEN COUNT(DISTINCT r.id) > 0 THEN 'REAL' ELSE 'DEMO' END AS tipo_puntuacion,
                   CASE WHEN COUNT(DISTINCT r.id) > 0 THEN COUNT(DISTINCT r.id) ELSE pp.resenas_demo END AS cantidad_resenas,
                   (SELECT r2.comentario FROM resenas r2 WHERE r2.proveedor_id = pp.id AND r2.comentario IS NOT NULL AND r2.comentario <> '' ORDER BY r2.fecha DESC LIMIT 1) AS ultimo_comentario
            FROM perfiles_proveedor pp
            JOIN usuarios u ON u.id = pp.usuario_id
            LEFT JOIN proveedor_categorias pc ON pc.proveedor_id = pp.id
            LEFT JOIN categorias c_perfil ON c_perfil.id = pc.categoria_id
            LEFT JOIN servicios s ON s.proveedor_id = pp.id AND s.activo = TRUE
            LEFT JOIN categorias c_serv ON c_serv.id = s.categoria_id
            LEFT JOIN resenas r ON r.proveedor_id = pp.id
            WHERE u.estado = 'ACTIVO'
              AND (? = '' OR u.nombre ILIKE ? OR COALESCE(pp.descripcion, '') ILIKE ?)
            GROUP BY pp.id, pp.usuario_id, u.nombre,
                     pp.descripcion, pp.foto_url,
                     pp.experiencia_anios, pp.tarifa_referencial,
                     pp.disponibilidad, pp.verificacion, pp.puntuacion_demo,
                     pp.resenas_demo
            HAVING (? = '' OR COALESCE(STRING_AGG(DISTINCT COALESCE(c_perfil.nombre, c_serv.nombre), ', '), '') ILIKE ?)
            ORDER BY CASE WHEN pp.verificacion = 'APROBADO' THEN 0 ELSE 1 END, promedio DESC, u.nombre
            """;

        try (Connection c = Conexion.obtenerConexion(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1, q);
            p.setString(2, "%" + q + "%");
            p.setString(3, "%" + q + "%");
            p.setString(4, esp);
            p.setString(5, "%" + esp + "%");

            try (ResultSet r = p.executeQuery()) {
                while (r.next()) {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("id", r.getLong("id"));
                    m.put("usuarioId", r.getLong("usuario_id"));
                    m.put("nombre", r.getString("nombre"));
                    m.put("descripcion", r.getString("descripcion"));
                    m.put("fotoUrl", r.getString("foto_url"));
                    m.put("experiencia", r.getInt("experiencia_anios"));
                    m.put("tarifa", r.getBigDecimal("tarifa_referencial"));
                    m.put("disponible", r.getBoolean("disponibilidad"));
                    m.put("verificacion", r.getString("verificacion"));
                    m.put("categorias", r.getString("categorias"));
                    m.put("resenas", r.getInt("cantidad_resenas"));
                    m.put("promedio", r.getDouble("promedio"));
                    m.put("tipoPuntuacion", r.getString("tipo_puntuacion"));
                    m.put("ultimoComentario", r.getString("ultimo_comentario"));
                    out.add(m);
                }
            }
        }
        return out;
    }
}
