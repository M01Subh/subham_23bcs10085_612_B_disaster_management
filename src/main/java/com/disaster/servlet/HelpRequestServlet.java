package com.disaster.servlet;

import com.disaster.dao.HelpRequestDAO;
import com.disaster.model.HelpRequest;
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

public class HelpRequestServlet extends HttpServlet {
    private HelpRequestDAO helpRequestDAO = new HelpRequestDAO();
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
                List<HelpRequest> requests = helpRequestDAO.getAllHelpRequests();
                out.print(gson.toJson(requests));
            } else if ("getPending".equals(action)) {
                List<HelpRequest> requests = helpRequestDAO.getPendingHelpRequests();
                out.print(gson.toJson(requests));
            } else if ("getById".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                HelpRequest request1 = helpRequestDAO.getHelpRequestById(id);
                out.print(gson.toJson(request1));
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
                HelpRequest helpRequest = new HelpRequest();
                helpRequest.setCitizenName(request.getParameter("citizenName"));
                helpRequest.setPhone(request.getParameter("phone"));
                helpRequest.setLocation(request.getParameter("location"));
                helpRequest.setLatitude(Double.parseDouble(request.getParameter("latitude")));
                helpRequest.setLongitude(Double.parseDouble(request.getParameter("longitude")));
                helpRequest.setDescription(request.getParameter("description"));

                boolean created = helpRequestDAO.createHelpRequest(helpRequest);

                Map<String, Object> result = new HashMap<>();
                result.put("success", created);
                result.put("requestId", created ? helpRequest.getId() : null);
                result.put("message", created ? "Help request submitted successfully" : "Failed to submit request");
                out.print(gson.toJson(result));

            } else if ("updateStatus".equals(action)) {
                int requestId = Integer.parseInt(request.getParameter("requestId"));
                String status = request.getParameter("status");

                boolean updated = helpRequestDAO.updateHelpRequestStatus(requestId, status);

                Map<String, Object> result = new HashMap<>();
                result.put("success", updated);
                result.put("message", updated ? "Status updated successfully" : "Failed to update status");
                out.print(gson.toJson(result));

            } else if ("resolve".equals(action)) {
                int requestId = Integer.parseInt(request.getParameter("requestId"));
                boolean resolved = helpRequestDAO.updateHelpRequestStatus(requestId, "Resolved");

                Map<String, Object> result = new HashMap<>();
                result.put("success", resolved);
                result.put("message", resolved ? "Request resolved successfully" : "Failed to resolve request");
                out.print(gson.toJson(result));

            } else if ("delete".equals(action)) {
                int requestId = Integer.parseInt(request.getParameter("requestId"));
                boolean deleted = helpRequestDAO.deleteHelpRequest(requestId);

                Map<String, Object> result = new HashMap<>();
                result.put("success", deleted);
                result.put("message", deleted ? "Request deleted successfully" : "Failed to delete request");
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
