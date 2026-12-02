package fr.rencontre.dao;

import fr.rencontre.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class SwipeDAO {

    public void enregistrerSwipe(int swiperId, int swipedId, boolean liked) throws SQLException {
        String sql = "INSERT INTO swipes (user_id_swiper, user_id_swiped, liked) VALUES (?, ?, ?) "
                + "ON CONFLICT (user_id_swiper, user_id_swiped) DO UPDATE SET liked = EXCLUDED.liked, swipe_date = CURRENT_TIMESTAMP";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, swiperId);
            ps.setInt(2, swipedId);
            ps.setBoolean(3, liked);
            ps.executeUpdate();
        }
    }

    /** L'autre nous a-t-il déjà liké ? */
    public boolean aDejaLike(int swiperId, int swipedId) throws SQLException {
        String sql = "SELECT liked FROM swipes WHERE user_id_swiper = ? AND user_id_swiped = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, swiperId);
            ps.setInt(2, swipedId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getBoolean("liked");
                }
            }
        }
        return false;
    }

    /** Liste des user_id_swiper qui ont like l'utilisateur passe en parametre */
    public java.util.List<Integer> findLikesForUser(int userId) throws SQLException {
        String sql = "SELECT user_id_swiper FROM swipes WHERE user_id_swiped = ? AND liked = TRUE ORDER BY swipe_date DESC";
        java.util.List<Integer> list = new java.util.ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getInt("user_id_swiper"));
                }
            }
        }
        return list;
    }
}
