package com.disaster.servlet;

import com.disaster.dao.UserDAO;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

public class LocationUpdateServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();
    private Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                Map<String, String> error = new HashMap<>();
                error.put("error", "Not authenticated");
                out.print(gson.toJson(error));
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            double latitude = Double.parseDouble(request.getParameter("latitude"));
            double longitude = Double.parseDouble(request.getParameter("longitude"));
            String location = request.getParameter("location");

            boolean updated = userDAO.updateUserLocation(userId, latitude, longitude, location);

            Map<String, Object> result = new HashMap<>();
            result.put("success", updated);
            result.put("message", updated ? "Location updated successfully" : "Failed to update location");
            out.print(gson.toJson(result));

        } catch (Exception e) {
            e.printStackTrace();
            Map<String, String> error = new HashMap<>();
            error.put("error", e.getMessage());
            out.print(gson.toJson(error));
        }
    }
}
