package fr.rencontre.dao;

import fr.rencontre.model.Interest;
import fr.rencontre.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InterestDAO {

    public List<Interest> findAll() throws SQLException {
        List<Interest> list = new ArrayList<>();
        String sql = "SELECT id, label FROM interests ORDER BY id";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Interest(rs.getInt("id"), rs.getString("label")));
            }
        }
        return list;
    }
}
