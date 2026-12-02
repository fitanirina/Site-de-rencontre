package fr.rencontre.util;

/**
 * Coordonnees des principales villes de Madagascar (code postal simplifie).
 */
public class GeoUtil {

    public static double[] coordsFromCodePostal(String cp) {
        if (cp == null || cp.trim().isEmpty()) {
            return coordsAntananarivo();
        }
        String code = cp.trim();
        return switch (code) {
            case "101", "102", "103" -> coordsAntananarivo();
            case "201", "202" -> new double[]{-18.1492, 49.4023};  // Toamasina
            case "301", "302" -> new double[]{-21.4536, 47.0858}; // Fianarantsoa
            case "401", "402" -> new double[]{-15.7167, 46.3167}; // Mahajanga
            case "501", "502" -> new double[]{-23.3516, 43.6855};  // Toliara
            case "601", "602" -> new double[]{-12.2806, 49.2917};  // Antsiranana
            case "701" -> new double[]{-19.8333, 48.4167};          // Antsirabe
            case "801" -> new double[]{-24.2000, 47.2333};          // Fort-Dauphin
            default -> {
                try {
                    int n = Integer.parseInt(code.substring(0, Math.min(3, code.length())));
                    double lat = -12.0 - (n % 12) * 0.8;
                    double lon = 43.0 + (n % 10) * 0.6;
                    yield new double[]{lat, lon};
                } catch (NumberFormatException e) {
                    yield coordsAntananarivo();
                }
            }
        };
    }

    private static double[] coordsAntananarivo() {
        return new double[]{-18.8792, 47.5079};
    }

    public static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
        final int R = 6371;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }
}
