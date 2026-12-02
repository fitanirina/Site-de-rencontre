package fr.rencontre.dao;

import fr.rencontre.model.User;
import fr.rencontre.util.DBConnection;
import fr.rencontre.util.GeoUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class UserDAO {

    public User findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        }
        return null;
    }

    public User findById(int id) throws SQLException {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = mapUser(rs);
                    loadInterests(u);
                    return u;
                }
            }
        }
        return null;
    }

    public void insert(User u) throws SQLException {
        double[] coords = GeoUtil.coordsFromCodePostal("101");
        String sql = "INSERT INTO users (email, mot_de_passe, nom, age, genre, ville, code_postal, "
                + "latitude, longitude, contact, bio) "
                + "VALUES (?, ?, ?, 18, 'autre', 'Antananarivo', '101', ?, ?, '', '')";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, u.getEmail());
            ps.setString(2, u.getMotDePasse());
            ps.setString(3, u.getNom());
            ps.setDouble(4, coords[0]);
            ps.setDouble(5, coords[1]);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    u.setId(keys.getInt(1));
                }
            }
        }
    }

    public void updateProfil(User u) throws SQLException {
        double[] coords = GeoUtil.coordsFromCodePostal(u.getCodePostal());
        u.setLatitude(coords[0]);
        u.setLongitude(coords[1]);

        String genresPref = String.join(",", u.getGenresPref());
        String contact = u.getContact() != null ? u.getContact().trim() : "";
        String bio = u.getBio() != null ? u.getBio().trim() : "";

        String sql = "UPDATE users SET nom=?, age=?, genre=?, ville=?, code_postal=?, "
                + "latitude=?, longitude=?, genres_pref=?, age_min_pref=?, age_max_pref=?, "
                + "contact=?, bio=?, profil_complete=TRUE WHERE id=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, u.getNom());
            ps.setInt(2, u.getAge());
            ps.setString(3, u.getGenre());
            ps.setString(4, u.getVille());
            ps.setString(5, u.getCodePostal());
            ps.setDouble(6, u.getLatitude());
            ps.setDouble(7, u.getLongitude());
            ps.setString(8, genresPref);
            ps.setInt(9, u.getAgeMinPref());
            ps.setInt(10, u.getAgeMaxPref());
            ps.setString(11, contact);
            ps.setString(12, bio);
            ps.setInt(13, u.getId());
            ps.executeUpdate();
        }
        saveInterests(u.getId(), u.getInterestIds(), u.getInterestPrefIds());
    }

    /**
     * Candidats non encore swipes, filtres par age (SQL).
     * Le tri par score et filtre distance se font dans le servlet.
     */
    public List<User> findCandidatsFiltres(int userId, int ageMin, int ageMax) throws SQLException {
        String sql = "SELECT u.* FROM users u "
                + "WHERE u.profil_complete = TRUE AND u.id <> ? "
                + "AND u.age >= ? AND u.age <= ? "
                + "AND u.id NOT IN (SELECT user_id_swiped FROM swipes WHERE user_id_swiper = ?) "
                + "ORDER BY u.nom";
        List<User> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, ageMin);
            ps.setInt(3, ageMax);
            ps.setInt(4, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    User u = mapUser(rs);
                    loadInterests(u);
                    list.add(u);
                }
            }
        }
        return list;
    }

    public List<User> findMutualMatches(int userId) throws SQLException {
        String sql = "SELECT u.* FROM users u "
                + "WHERE u.id IN ( "
                + "  SELECT s1.user_id_swiped FROM swipes s1 "
                + "  WHERE s1.user_id_swiper = ? AND s1.liked = TRUE "
                + "  AND EXISTS ( "
                + "    SELECT 1 FROM swipes s2 "
                + "    WHERE s2.user_id_swiper = s1.user_id_swiped "
                + "    AND s2.user_id_swiped = ? AND s2.liked = TRUE "
                + "  ) "
                + ") ORDER BY u.nom";
        List<User> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    User u = mapUser(rs);
                    loadInterests(u);
                    list.add(u);
                }
            }
        }
        return list;
    }

    private void saveInterests(int userId, List<Integer> interests, List<Integer> prefs) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            try (PreparedStatement del1 = c.prepareStatement("DELETE FROM user_interests WHERE user_id=?")) {
                del1.setInt(1, userId);
                del1.executeUpdate();
            }
            try (PreparedStatement del2 = c.prepareStatement("DELETE FROM user_interest_prefs WHERE user_id=?")) {
                del2.setInt(1, userId);
                del2.executeUpdate();
            }
            String insInt = "INSERT INTO user_interests (user_id, interest_id) VALUES (?, ?)";
            try (PreparedStatement ps = c.prepareStatement(insInt)) {
                for (int iid : interests) {
                    ps.setInt(1, userId);
                    ps.setInt(2, iid);
                    ps.addBatch();
                }
                ps.executeBatch();
            }
            String insPref = "INSERT INTO user_interest_prefs (user_id, interest_id) VALUES (?, ?)";
            try (PreparedStatement ps = c.prepareStatement(insPref)) {
                for (int iid : prefs) {
                    ps.setInt(1, userId);
                    ps.setInt(2, iid);
                    ps.addBatch();
                }
                ps.executeBatch();
            }
        }
    }

    /** Met a jour uniquement les interets en base (utilise par le tableau de bord) */
    public void updateInterests(int userId, List<Integer> interests, List<Integer> prefs) throws SQLException {
        saveInterests(userId, interests != null ? interests : new ArrayList<>(), prefs != null ? prefs : new ArrayList<>());
    }

    /** Met a jour uniquement les preferences (genres et tranche d'age) */
    public void updatePreferences(int userId, List<String> genresPref, int ageMin, int ageMax) throws SQLException {
        String genresPrefStr = genresPref != null ? String.join(",", genresPref) : "homme,femme,autre";
        String sql = "UPDATE users SET genres_pref = ?, age_min_pref = ?, age_max_pref = ? WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, genresPrefStr);
            ps.setInt(2, ageMin);
            ps.setInt(3, ageMax);
            ps.setInt(4, userId);
            ps.executeUpdate();
        }
    }

    private void loadInterests(User u) throws SQLException {
        u.setInterestIds(new ArrayList<>());
        u.setInterestPrefIds(new ArrayList<>());
        u.setInterestLabels(new ArrayList<>());

        try (Connection c = DBConnection.getConnection()) {
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT interest_id FROM user_interests WHERE user_id = ?")) {
                ps.setInt(1, u.getId());
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        u.getInterestIds().add(rs.getInt("interest_id"));
                    }
                }
            }
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT i.label FROM interests i JOIN user_interests ui ON i.id = ui.interest_id WHERE ui.user_id = ?")) {
                ps.setInt(1, u.getId());
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        u.getInterestLabels().add(rs.getString("label"));
                    }
                }
            }
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT interest_id FROM user_interest_prefs WHERE user_id = ?")) {
                ps.setInt(1, u.getId());
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        u.getInterestPrefIds().add(rs.getInt("interest_id"));
                    }
                }
            }
        }
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setEmail(rs.getString("email"));
        u.setMotDePasse(rs.getString("mot_de_passe"));
        u.setNom(rs.getString("nom"));
        u.setAge(rs.getInt("age"));
        u.setGenre(rs.getString("genre"));
        u.setVille(rs.getString("ville"));
        u.setCodePostal(rs.getString("code_postal"));
        u.setLatitude(rs.getDouble("latitude"));
        u.setLongitude(rs.getDouble("longitude"));
        u.setContact(getColumnSafe(rs, "contact"));
        u.setBio(getColumnSafe(rs, "bio"));
        String gp = rs.getString("genres_pref");
        if (gp != null && !gp.isEmpty()) {
            u.setGenresPref(Arrays.asList(gp.split(",")));
        }
        u.setAgeMinPref(rs.getInt("age_min_pref"));
        u.setAgeMaxPref(rs.getInt("age_max_pref"));
        u.setProfilComplete(rs.getBoolean("profil_complete"));
        return u;
    }

  private String getColumnSafe(ResultSet rs, String col) {
    try {
      return rs.getString(col);
    } catch (SQLException e) {
      return "";
    }
  }
}
