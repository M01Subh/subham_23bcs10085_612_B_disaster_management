package com.disaster.servlet;

import com.disaster.dao.DisasterDAO;
import com.disaster.dao.RescueTeamDAO;
import com.disaster.dao.UserDAO;
import com.disaster.model.Disaster;
import com.disaster.model.User;
import com.disaster.service.SMSService;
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

public class DisasterServlet extends HttpServlet {
    private DisasterDAO disasterDAO = new DisasterDAO();
    private RescueTeamDAO teamDAO = new RescueTeamDAO();
    private UserDAO userDAO = new UserDAO();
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
                List<Disaster> disasters = disasterDAO.getAllDisasters();
                out.print(gson.toJson(disasters));
            } else if ("getActive".equals(action)) {
                List<Disaster> disasters = disasterDAO.getActiveDisasters();
                out.print(gson.toJson(disasters));
            } else if ("getById".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                Disaster disaster = disasterDAO.getDisasterById(id);
                out.print(gson.toJson(disaster));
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
            if ("create".equals(action)) {
                // Create new disaster
                Disaster disaster = new Disaster();
                disaster.setType(request.getParameter("type"));
                disaster.setLocation(request.getParameter("location"));
                disaster.setLatitude(Double.parseDouble(request.getParameter("latitude")));
                disaster.setLongitude(Double.parseDouble(request.getParameter("longitude")));
                disaster.setSeverity(request.getParameter("severity"));
                disaster.setDescription(request.getParameter("description"));
                disaster.setAffectedPeople(Integer.parseInt(request.getParameter("affectedPeople")));
                disaster.setAlertRadiusKm(Integer.parseInt(request.getParameter("alertRadius")));

                boolean created = disasterDAO.createDisaster(disaster);

                if (created) {
                    // Send SMS alerts to nearby users
                    List<User> nearbyUsers = userDAO.getUsersNearLocation(
                        disaster.getLatitude(),
                        disaster.getLongitude(),
                        disaster.getAlertRadiusKm()
                    );

                    int smsSent = SMSService.sendBulkDisasterAlerts(nearbyUsers, disaster);
                    disasterDAO.markSmsSent(disaster.getId());

                    Map<String, Object> result = new HashMap<>();
                    result.put("success", true);
                    result.put("disasterId", disaster.getId());
                    result.put("smsSent", smsSent);
                    result.put("message", "Disaster reported successfully. SMS sent to " + smsSent + " users.");
                    out.print(gson.toJson(result));
                } else {
                    Map<String, String> error = new HashMap<>();
                    error.put("error", "Failed to create disaster");
                    out.print(gson.toJson(error));
                }

            } else if ("assignTeam".equals(action)) {
                int disasterId = Integer.parseInt(request.getParameter("disasterId"));
                String teamId = request.getParameter("teamId");

                boolean updated = disasterDAO.assignTeamToDisaster(disasterId, teamId);
                boolean teamUpdated = teamDAO.assignTeamToDisaster(teamId, disasterId);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated && teamUpdated);
                result.put("message", updated && teamUpdated ? "Team assigned successfully" : "Failed to assign team");
                out.print(gson.toJson(result));

            } else if ("updateStatus".equals(action)) {
                int disasterId = Integer.parseInt(request.getParameter("disasterId"));
                String status = request.getParameter("status");

                boolean updated = disasterDAO.updateDisasterStatus(disasterId, status);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated);
                result.put("message", updated ? "Status updated successfully" : "Failed to update status");
                out.print(gson.toJson(result));

            } else if ("delete".equals(action)) {
                int disasterId = Integer.parseInt(request.getParameter("disasterId"));
                boolean deleted = disasterDAO.deleteDisaster(disasterId);

                Map<String, Object> result = new HashMap<>();
                result.put("success", deleted);
                result.put("message", deleted ? "Disaster deleted successfully" : "Failed to delete disaster");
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
