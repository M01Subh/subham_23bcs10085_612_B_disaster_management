package com.disaster.servlet;

import com.disaster.dao.DisasterDAO;
import com.disaster.dao.RescueTeamDAO;
import com.disaster.model.Disaster;
import com.disaster.model.RescueTeam;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class RescuePortalServlet extends HttpServlet {
    private DisasterDAO disasterDAO = new DisasterDAO();
    private RescueTeamDAO teamDAO = new RescueTeamDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("userRole");
        if (!"rescue".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String teamId = (String) session.getAttribute("userTeamId");
        
        // Load rescue portal data
        List<Disaster> disasters = disasterDAO.getActiveDisasters();
        RescueTeam team = null;
        Disaster assignedDisaster = null;

        if (teamId != null && !teamId.isEmpty()) {
            team = teamDAO.getTeamById(teamId);
            if (team != null && team.getAssignedDisasterId() != null) {
                assignedDisaster = disasterDAO.getDisasterById(team.getAssignedDisasterId());
            }
        }

        request.setAttribute("disasters", disasters);
        request.setAttribute("team", team);
        request.setAttribute("assignedDisaster", assignedDisaster);

        request.getRequestDispatcher("/WEB-INF/jsp/rescue-portal.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
