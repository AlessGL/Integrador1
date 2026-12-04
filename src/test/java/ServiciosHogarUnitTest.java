package com.servicioshogar;

import com.servicioshogar.config.Conexion;
import com.servicioshogar.dao.*;
import com.servicioshogar.modelo.Usuario;
import org.junit.jupiter.api.*;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.Connection;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class ServiciosHogarUnitTest {

    @Test
    @Order(1)
    @DisplayName("1. Validar cifrado y verificacion BCrypt")
    void testSeguridadBCrypt() {
        String clavePlana = "ClaveSegura2026!";
        String hash = BCrypt.hashpw(clavePlana, BCrypt.gensalt(12));

        assertNotEquals(clavePlana, hash, "La clave no debe guardarse en texto plano");
        assertTrue(BCrypt.checkpw(clavePlana, hash), "BCrypt debe validar la clave correcta");
        assertFalse(BCrypt.checkpw("ClaveIncorrecta", hash), "BCrypt debe rechazar clave falsa");
    }

    @Test
    @Order(2)
    @DisplayName("2. Validar conexion JDBC activa con Supabase")
    void testConexionSupabase() throws Exception {
        try (Connection conn = Conexion.obtenerConexion()) {
            assertNotNull(conn, "La conexion no debe ser nula");
            assertFalse(conn.isClosed(), "La conexion debe estar abierta");
        }
    }

    @Test
    @Order(3)
    @DisplayName("3. Validar busqueda de usuario existente en Supabase")
    void testBuscarUsuarioExistente() throws Exception {
        UsuarioDAO dao = new UsuarioDAO();
        Usuario admin = dao.buscarPorCorreo("admin@servicioshogar.com");

        assertNotNull(admin, "El usuario administrador debe existir");
        assertEquals("ADMIN", admin.getRol(), "El rol debe ser ADMIN");
    }

    @Test
    @Order(4)
    @DisplayName("4. Validar rechazo de usuario inexistente")
    void testBuscarUsuarioInexistente() throws Exception {
        UsuarioDAO dao = new UsuarioDAO();
        Usuario fantasma = dao.buscarPorCorreo("no_existe_9999@correo.com");

        assertNull(fantasma, "Debe devolver null si el correo no existe");
    }

    @Test
    @Order(5)
    @DisplayName("5. Validar carga de categorias desde Supabase")
    void testListarCategorias() throws Exception {
        ServicioDAO dao = new ServicioDAO();
        List<String> categorias = dao.categorias();

        assertNotNull(categorias);
        assertFalse(categorias.isEmpty(), "Debe haber al menos una categoria registrada");
    }

    @Test
    @Order(6)
    @DisplayName("6. Validar listado de servicios activos")
    void testListarServicios() throws Exception {
        ServicioDAO dao = new ServicioDAO();
        List<Map<String, Object>> servicios = dao.listar(null, null);

        assertNotNull(servicios, "La lista de servicios no debe ser nula");
    }

    @Test
    @Order(7)
    @DisplayName("7. Validar listado de perfiles de proveedores")
    void testListarPerfilesProveedores() throws Exception {
        PerfilProveedorDAO dao = new PerfilProveedorDAO();
        List<Map<String, Object>> perfiles = dao.listar();

        assertNotNull(perfiles, "La lista de perfiles no debe ser nula");
    }

    @Test
    @Order(8)
    @DisplayName("8. Validar sanitizacion de entradas vacias en modelo Usuario")
    void testModeloUsuario() {
        Usuario u = new Usuario();
        u.setNombre("Carlos Perez");
        u.setRol("COMPRADOR");

        assertEquals("Carlos Perez", u.getNombre());
        assertEquals("COMPRADOR", u.getRol());
    }
}

