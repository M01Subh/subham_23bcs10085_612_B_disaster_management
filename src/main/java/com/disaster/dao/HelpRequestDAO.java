package com.disaster.dao;

import com.disaster.model.HelpRequest;
import com.disaster.util.DatabaseUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class HelpRequestDAO {

    public List<HelpRequest> getAllHelpRequests() {
        List<HelpRequest> requests = new ArrayList<>();
        String sql = "SELECT * FROM help_requests ORDER BY timestamp DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                requests.add(extractHelpRequest(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return requests;
    }

    public List<HelpRequest> getPendingHelpRequests() {
        List<HelpRequest> requests = new ArrayList<>();
        String sql = "SELECT * FROM help_requests WHERE status = 'Pending' ORDER BY timestamp DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                requests.add(extractHelpRequest(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return requests;
    }

    public HelpRequest getHelpRequestById(int id) {
        String sql = "SELECT * FROM help_requests WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractHelpRequest(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean createHelpRequest(HelpRequest request) {
        String sql = "INSERT INTO help_requests (citizen_name, phone, location, latitude, longitude, description, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, 'Pending')";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, request.getCitizenName());
            stmt.setString(2, request.getPhone());
            stmt.setString(3, request.getLocation());
            stmt.setDouble(4, request.getLatitude());
            stmt.setDouble(5, request.getLongitude());
            stmt.setString(6, request.getDescription());
            
            int affectedRows = stmt.executeUpdate();
            if (affectedRows > 0) {
                ResultSet rs = stmt.getGeneratedKeys();
                if (rs.next()) {
                    request.setId(rs.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateHelpRequestStatus(int requestId, String status) {
        String sql = "UPDATE help_requests SET status = ? WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, requestId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteHelpRequest(int requestId) {
        String sql = "DELETE FROM help_requests WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, requestId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private HelpRequest extractHelpRequest(ResultSet rs) throws SQLException {
        HelpRequest request = new HelpRequest();
        request.setId(rs.getInt("id"));
        request.setCitizenName(rs.getString("citizen_name"));
        request.setPhone(rs.getString("phone"));
        request.setLocation(rs.getString("location"));
        request.setLatitude(rs.getDouble("latitude"));
        request.setLongitude(rs.getDouble("longitude"));
        request.setDescription(rs.getString("description"));
        request.setStatus(rs.getString("status"));
        request.setTimestamp(rs.getTimestamp("timestamp"));
        return request;
    }
}
