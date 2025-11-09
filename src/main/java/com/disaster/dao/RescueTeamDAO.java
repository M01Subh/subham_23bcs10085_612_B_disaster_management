package com.disaster.dao;

import com.disaster.model.RescueTeam;
import com.disaster.util.DatabaseUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RescueTeamDAO {

    public List<RescueTeam> getAllTeams() {
        List<RescueTeam> teams = new ArrayList<>();
        String sql = "SELECT * FROM rescue_teams ORDER BY id";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                teams.add(extractTeam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return teams;
    }

    public List<RescueTeam> getAvailableTeams() {
        List<RescueTeam> teams = new ArrayList<>();
        String sql = "SELECT * FROM rescue_teams WHERE UPPER(status) = 'IDLE' AND (assigned_disaster_id IS NULL OR assigned_disaster_id = 0) ORDER BY id";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                teams.add(extractTeam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return teams;
    }

    public RescueTeam getTeamById(String id) {
        String sql = "SELECT * FROM rescue_teams WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractTeam(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public RescueTeam getTeamByUserId(String teamId) {
        return getTeamById(teamId);
    }

    public boolean updateTeamStatus(String teamId, String status) {
        String sql = "UPDATE rescue_teams SET status = ? WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setString(2, teamId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean assignTeamToDisaster(String teamId, int disasterId) {
        String sql = "UPDATE rescue_teams SET assigned_disaster_id = ?, status = 'ASSIGNED' WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, disasterId);
            stmt.setString(2, teamId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateTeamLocation(String teamId, double latitude, double longitude, String location) {
        String sql = "UPDATE rescue_teams SET latitude = ?, longitude = ?, location = ? WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setDouble(1, latitude);
            stmt.setDouble(2, longitude);
            stmt.setString(3, location);
            stmt.setString(4, teamId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean completeMissionAndSetIdle(String teamId) {
        String sql = "UPDATE rescue_teams SET status = 'IDLE', assigned_disaster_id = NULL WHERE id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, teamId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private RescueTeam extractTeam(ResultSet rs) throws SQLException {
        RescueTeam team = new RescueTeam();
        team.setId(rs.getString("id"));
        team.setName(rs.getString("name"));
        team.setMembers(rs.getInt("members"));
        team.setLocation(rs.getString("location"));
        team.setLatitude(rs.getDouble("latitude"));
        team.setLongitude(rs.getDouble("longitude"));
        team.setStatus(rs.getString("status"));
        
        int disasterId = rs.getInt("assigned_disaster_id");
        if (!rs.wasNull()) {
            team.setAssignedDisasterId(disasterId);
        }
        
        team.setContact(rs.getString("contact"));
        return team;
    }
}
