package com.disaster.servlet;

import com.disaster.dao.RescueTeamDAO;
import com.disaster.model.RescueTeam;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class RescueTeamServlet extends HttpServlet {
    private RescueTeamDAO teamDAO = new RescueTeamDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            if ("getAll".equals(action)) {
                List<RescueTeam> teams = teamDAO.getAllTeams();
                out.print(gson.toJson(teams));
            } else if ("getAvailable".equals(action)) {
                List<RescueTeam> teams = teamDAO.getAvailableTeams();
                out.print(gson.toJson(teams));
            } else if ("getById".equals(action)) {
                String id = request.getParameter("id");
                RescueTeam team = teamDAO.getTeamById(id);
                out.print(gson.toJson(team));
            } else {
                Map<String, String> error = new HashMap<>();
                error.put("error", "Invalid action");
                out.print(gson.toJson(error));
            }
        } catch (Exception e) {
            Map<String, String> error = new HashMap<>();
            error.put("error", e.getMessage());
            out.print(gson.toJson(error));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            if ("updateStatus".equals(action)) {
                String teamId = request.getParameter("teamId");
                String status = request.getParameter("status");

                boolean updated = teamDAO.updateTeamStatus(teamId, status);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated);
                result.put("message", updated ? "Team status updated successfully" : "Failed to update status");
                out.print(gson.toJson(result));

            } else if ("updateLocation".equals(action)) {
                String teamId = request.getParameter("teamId");
                double latitude = Double.parseDouble(request.getParameter("latitude"));
                double longitude = Double.parseDouble(request.getParameter("longitude"));
                String location = request.getParameter("location");

                boolean updated = teamDAO.updateTeamLocation(teamId, latitude, longitude, location);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated);
                result.put("message", updated ? "Location updated successfully" : "Failed to update location");
                out.print(gson.toJson(result));

            } else if ("completeMission".equals(action)) {
                String teamId = request.getParameter("teamId");

                boolean updated = teamDAO.completeMissionAndSetIdle(teamId);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated);
                result.put("message", updated ? "Mission completed. Team marked as IDLE" : "Failed to complete mission");
                out.print(gson.toJson(result));

            } else {
                Map<String, String> error = new HashMap<>();
                error.put("error", "Invalid action");
                out.print(gson.toJson(error));
            }
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, String> error = new HashMap<>();
            error.put("error", e.getMessage());
            out.print(gson.toJson(error));
        }
    }
}
