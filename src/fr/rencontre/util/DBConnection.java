package fr.rencontre.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Connexion à PostgreSQL.
 * Paramètres dans src/db.properties (db.url, db.user, db.password).
 */
public class DBConnection {

    private static final String FICHIER_CONFIG = "db.properties";
    private static String url;
    private static String user;
    private static String password;

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException(
                    "Driver PostgreSQL introuvable. Ajoutez postgresql-*.jar dans WebContent/WEB-INF/lib", e);
        }
        chargerConfiguration();
    }

    private static void chargerConfiguration() {
        Properties props = new Properties();
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream(FICHIER_CONFIG)) {
            if (in != null) {
                props.load(in);
            }
        } catch (Exception e) {
            System.err.println("Attention : impossible de lire db.properties : " + e.getMessage());
        }

        url = props.getProperty("db.url", "jdbc:postgresql://localhost:5432/rencontre_db");
        user = props.getProperty("db.user", "postgres");
        password = props.getProperty("db.password", "postgres");
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }
}
