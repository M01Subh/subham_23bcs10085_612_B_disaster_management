package com.disaster.servlet;

import com.disaster.dao.DisasterDAO;
import com.disaster.dao.HelpRequestDAO;
import com.disaster.dao.RescueTeamDAO;
import com.disaster.model.Disaster;
import com.disaster.model.HelpRequest;
import com.disaster.model.RescueTeam;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class AdminDashboardServlet extends HttpServlet {
    private DisasterDAO disasterDAO = new DisasterDAO();
    private HelpRequestDAO helpRequestDAO = new HelpRequestDAO();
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
        if (!"admin".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Load dashboard data
        List<Disaster> disasters = disasterDAO.getAllDisasters();
        List<HelpRequest> helpRequests = helpRequestDAO.getAllHelpRequests();
        List<HelpRequest> pendingRequests = helpRequestDAO.getPendingHelpRequests();
        List<RescueTeam> teams = teamDAO.getAllTeams();

        request.setAttribute("disasters", disasters);
        request.setAttribute("helpRequests", helpRequests);
        request.setAttribute("pendingRequests", pendingRequests);
        request.setAttribute("teams", teams);

        request.getRequestDispatcher("/WEB-INF/jsp/admin-dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
