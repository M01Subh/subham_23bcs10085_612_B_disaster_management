package com.disaster.dao;

import com.disaster.model.User;
import com.disaster.util.DatabaseUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public User authenticateUser(String phone, String password) {
        String sql = "SELECT * FROM users WHERE phone = ? AND password = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, phone);
            stmt.setString(2, password);
            
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return extractUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateUserLocation(int userId, double latitude, double longitude, String location) {
        String sql = "UPDATE users SET latitude = ?, longitude = ?, location = ? WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setDouble(1, latitude);
            stmt.setDouble(2, longitude);
            stmt.setString(3, location);
            stmt.setInt(4, userId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<User> getUsersNearLocation(double latitude, double longitude, int radiusKm) {
        List<User> users = new ArrayList<>();
        String sql = "SELECT *, " +
                    "(6371 * acos(cos(radians(?)) * cos(radians(latitude)) * " +
                    "cos(radians(longitude) - radians(?)) + sin(radians(?)) * " +
                    "sin(radians(latitude)))) AS distance " +
                    "FROM users " +
                    "WHERE receive_alerts = TRUE AND latitude IS NOT NULL AND longitude IS NOT NULL " +
                    "HAVING distance <= ? " +
                    "ORDER BY distance";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setDouble(1, latitude);
            stmt.setDouble(2, longitude);
            stmt.setDouble(3, latitude);
            stmt.setInt(4, radiusKm);
            
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                users.add(extractUser(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public boolean createUser(User user) {
        String sql = "INSERT INTO users (name, phone, password, role, email, latitude, longitude, location, receive_alerts) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, user.getName());
            stmt.setString(2, user.getPhone());
            stmt.setString(3, user.getPassword());
            stmt.setString(4, user.getRole());
            stmt.setString(5, user.getEmail());
            stmt.setDouble(6, user.getLatitude());
            stmt.setDouble(7, user.getLongitude());
            stmt.setString(8, user.getLocation());
            stmt.setBoolean(9, user.isReceiveAlerts());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private User extractUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setName(rs.getString("name"));
        user.setPhone(rs.getString("phone"));
        user.setPassword(rs.getString("password"));
        user.setRole(rs.getString("role"));
        user.setEmail(rs.getString("email"));
        user.setTeamId(rs.getString("team_id"));
        user.setLatitude(rs.getDouble("latitude"));
        user.setLongitude(rs.getDouble("longitude"));
        user.setLocation(rs.getString("location"));
        user.setReceiveAlerts(rs.getBoolean("receive_alerts"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        return user;
    }
}
