package com.disaster.dao;

import com.disaster.model.Disaster;
import com.disaster.util.DatabaseUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DisasterDAO {

    public List<Disaster> getAllDisasters() {
        List<Disaster> disasters = new ArrayList<>();
        String sql = "SELECT * FROM disasters ORDER BY reported_at DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                disasters.add(extractDisaster(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return disasters;
    }

    public List<Disaster> getActiveDisasters() {
        List<Disaster> disasters = new ArrayList<>();
        String sql = "SELECT * FROM disasters WHERE status != 'Resolved' ORDER BY reported_at DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                disasters.add(extractDisaster(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return disasters;
    }

    public Disaster getDisasterById(int id) {
        String sql = "SELECT * FROM disasters WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractDisaster(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean createDisaster(Disaster disaster) {
        String sql = "INSERT INTO disasters (type, location, latitude, longitude, severity, status, description, " +
                    "affected_people, alert_radius_km) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, disaster.getType());
            stmt.setString(2, disaster.getLocation());
            stmt.setDouble(3, disaster.getLatitude());
            stmt.setDouble(4, disaster.getLongitude());
            stmt.setString(5, disaster.getSeverity());
            stmt.setString(6, "Active");
            stmt.setString(7, disaster.getDescription());
            stmt.setInt(8, disaster.getAffectedPeople());
            stmt.setInt(9, disaster.getAlertRadiusKm());
            
            int affectedRows = stmt.executeUpdate();
            if (affectedRows > 0) {
                ResultSet rs = stmt.getGeneratedKeys();
                if (rs.next()) {
                    disaster.setId(rs.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean assignTeamToDisaster(int disasterId, String teamId) {
        String sql = "UPDATE disasters SET assigned_team_id = ?, status = 'Team Assigned' WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, teamId);
            stmt.setInt(2, disasterId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateDisasterStatus(int disasterId, String status) {
        String sql = "UPDATE disasters SET status = ? WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, disasterId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean markSmsSent(int disasterId) {
        String sql = "UPDATE disasters SET sms_sent = TRUE WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, disasterId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteDisaster(int disasterId) {
        String sql = "DELETE FROM disasters WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, disasterId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Disaster extractDisaster(ResultSet rs) throws SQLException {
        Disaster disaster = new Disaster();
        disaster.setId(rs.getInt("id"));
        disaster.setType(rs.getString("type"));
        disaster.setLocation(rs.getString("location"));
        disaster.setLatitude(rs.getDouble("latitude"));
        disaster.setLongitude(rs.getDouble("longitude"));
        disaster.setSeverity(rs.getString("severity"));
        disaster.setStatus(rs.getString("status"));
        disaster.setDescription(rs.getString("description"));
        disaster.setAffectedPeople(rs.getInt("affected_people"));
        disaster.setAlertRadiusKm(rs.getInt("alert_radius_km"));
        disaster.setReportedAt(rs.getTimestamp("reported_at"));
        disaster.setAssignedTeamId(rs.getString("assigned_team_id"));
        disaster.setSmsSent(rs.getBoolean("sms_sent"));
        return disaster;
    }
}
