package com.disaster.servlet;

import com.disaster.dao.DisasterDAO;
import com.disaster.dao.HelpRequestDAO;
import com.disaster.model.Disaster;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class CitizenPortalServlet extends HttpServlet {
    private DisasterDAO disasterDAO = new DisasterDAO();
    private HelpRequestDAO helpRequestDAO = new HelpRequestDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("userRole");
        if (!"citizen".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Load citizen portal data
        List<Disaster> activeDisasters = disasterDAO.getActiveDisasters();

        request.setAttribute("disasters", activeDisasters);

        request.getRequestDispatcher("/WEB-INF/jsp/citizen-portal.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
