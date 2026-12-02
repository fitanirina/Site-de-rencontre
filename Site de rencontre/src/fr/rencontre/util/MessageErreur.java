package fr.rencontre.util;

/**
 * Messages d'erreur lisibles pour l'utilisateur.
 */
public class MessageErreur {

    private MessageErreur() {
    }

    public static String depuisException(Exception e) {
        String msg = e.getMessage();
        if (msg == null) {
            return "Une erreur est survenue.";
        }
        if (msg.contains("authentification") || msg.contains("authentication")) {
            return "Connexion PostgreSQL refusee. Verifiez db.user et db.password dans src/db.properties, "
                    + "puis faites Project > Clean et relancez Tomcat.";
        }
        if (msg.contains("rencontre_db") && (msg.contains("n'existe pas") || msg.contains("does not exist"))) {
            return "La base rencontre_db n'existe pas. Executez sql/schema_only.sql dans pgAdmin.";
        }
        if (msg.contains("Connection refused") || msg.contains("refuse")) {
            return "PostgreSQL n'est pas demarre ou n'ecoute pas sur localhost:5432.";
        }
        return msg;
    }
}
