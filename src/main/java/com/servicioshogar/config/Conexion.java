package com.servicioshogar.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class Conexion {

    private static final String HOST = "aws-2-us-east-1.pooler." + "supabase.com";
    private static final String URL = "jdbc:postgresql://" + HOST + ":5432/postgres?sslmode=require";

    private static final String USUARIO = "postgres.gprayxxqaaathzlcxnns";
    private static final String CLAVE = "Cursointegrador098";

    private Conexion() {}

    public static Connection obtenerConexion() throws SQLException {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "No se encontró PostgreSQL JDBC Driver.", e
            );
        }

        return DriverManager.getConnection(URL, USUARIO, CLAVE);
    }
}
