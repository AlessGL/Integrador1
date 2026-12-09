package com.servicioshogar.dao;

import com.servicioshogar.config.Conexion;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

public class MiPerfilDAO {

    public Map<String, Object> obtener(long usuarioId) throws SQLException {
        String sql = "SELECT u.nombre, u.telefono, pp.id AS perfil_id, pp.descripcion, pp.foto_url, "
                + "pp.experiencia_anios, pp.tarifa_referencial, pp.disponibilidad "
                + "FROM usuarios u JOIN perfiles_proveedor pp ON pp.usuario_id=u.id WHERE u.id=? AND u.rol='PROVEEDOR'";
        try (Connection c = Conexion.obtenerConexion(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setLong(1, usuarioId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Map<String, Object> m = new LinkedHashMap<>();
                long perfilId = rs.getLong("perfil_id");
                m.put("perfilId", perfilId);
                m.put("nombre", rs.getString("nombre"));
                m.put("telefono", rs.getString("telefono"));
                m.put("descripcion", rs.getString("descripcion"));
                m.put("fotoUrl", rs.getString("foto_url"));
                m.put("experiencia", rs.getInt("experiencia_anios"));
                m.put("tarifa", rs.getBigDecimal("tarifa_referencial"));
                m.put("disponibilidad", rs.getBoolean("disponibilidad"));
                m.put("oficiosIds", obtenerOficiosSeleccionados(c, perfilId));
                return m;
            }
        }
    }

    public List<Map<String, Object>> listarTodasCategorias() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection c = Conexion.obtenerConexion(); PreparedStatement ps = c.prepareStatement("SELECT id, nombre FROM categorias ORDER BY nombre"); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", rs.getLong("id"));
                m.put("nombre", rs.getString("nombre"));
                list.add(m);
            }
        }
        return list;
    }

    private Set<Long> obtenerOficiosSeleccionados(Connection c, long perfilId) throws SQLException {
        Set<Long> ids = new HashSet<>();
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT categoria_id FROM proveedor_categorias WHERE proveedor_id=?")) {
            ps.setLong(1, perfilId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getLong(1));
                }
            }
        }
        return ids;
    }

    public void guardar(long usuarioId, String nombre, String telefono, String descripcion,
            int experiencia, BigDecimal tarifa, boolean disponibilidad,
            String fotoUrl, String[] categoriaIds) throws SQLException {
        String usuarioSql = "UPDATE usuarios SET nombre=?, telefono=? WHERE id=? AND rol='PROVEEDOR'";
        String perfilSql = """
            INSERT INTO perfiles_proveedor(usuario_id,descripcion,experiencia_anios,tarifa_referencial,disponibilidad,foto_url)
            VALUES(?,?,?,?,?,?)
            ON CONFLICT (usuario_id) DO UPDATE SET
              descripcion=EXCLUDED.descripcion,
              experiencia_anios=EXCLUDED.experiencia_anios,
              tarifa_referencial=EXCLUDED.tarifa_referencial,
              disponibilidad=EXCLUDED.disponibilidad,
              foto_url=COALESCE(EXCLUDED.foto_url, perfiles_proveedor.foto_url)
            RETURNING id
            """;

        try (Connection c = Conexion.obtenerConexion()) {
            c.setAutoCommit(false);
            try {
                try (PreparedStatement u = c.prepareStatement(usuarioSql)) {
                    u.setString(1, nombre);
                    u.setString(2, telefono.isBlank() ? null : telefono);
                    u.setLong(3, usuarioId);
                    if (u.executeUpdate() != 1) {
                        throw new SQLException("No se encontró la cuenta de proveedor.");
                    }
                }

                long perfilId;
                try (PreparedStatement p = c.prepareStatement(perfilSql)) {
                    p.setLong(1, usuarioId);
                    p.setString(2, descripcion);
                    p.setInt(3, experiencia);
                    p.setBigDecimal(4, tarifa);
                    p.setBoolean(5, disponibilidad);
                    p.setString(6, (fotoUrl == null || fotoUrl.isBlank()) ? null : fotoUrl);
                    try (ResultSet rs = p.executeQuery()) {
                        rs.next();
                        perfilId = rs.getLong(1);
                    }
                }

                try (PreparedStatement del = c.prepareStatement(
                        "DELETE FROM proveedor_categorias WHERE proveedor_id=?")) {
                    del.setLong(1, perfilId);
                    del.executeUpdate();
                }

                if (categoriaIds != null && categoriaIds.length > 0) {
                    try (PreparedStatement ins = c.prepareStatement(
                            "INSERT INTO proveedor_categorias(proveedor_id, categoria_id) VALUES(?,?) ON CONFLICT DO NOTHING")) {
                        for (String catIdStr : categoriaIds) {
                            ins.setLong(1, perfilId);
                            ins.setLong(2, Long.parseLong(catIdStr));
                            ins.addBatch();
                        }
                        ins.executeBatch();
                    }
                }

                c.commit();
            } catch (SQLException ex) {
                c.rollback();
                throw ex;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }
}
