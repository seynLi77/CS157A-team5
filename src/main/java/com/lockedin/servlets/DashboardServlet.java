package com.lockedin.servlets;

import java.io.IOException;
import java.sql.SQLException;

import com.lockedin.dao.DashboardDAO;
import com.lockedin.dao.ProfileDAO;
import com.lockedin.dao.SavedJobDAO;
import com.lockedin.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Handles requests for user dashboard.
 *
 * @author Elaine and Jumana
 */

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private final SavedJobDAO savedJobDAO = new SavedJobDAO();
    private final DashboardDAO dashboardDAO = new DashboardDAO();
    private final ProfileDAO profileDAO = new ProfileDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
                request.getSession(false);

        if (session == null ||
                session.getAttribute("email") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }

        try {
            String email = (String) session.getAttribute("email");

            java.util.Map<String, Object> profile = profileDAO.findProfileByEmail(email);
            request.setAttribute("userRole", profile == null ? null : profile.get("role"));

            request.setAttribute(
                    "firstName",
                    dashboardDAO.getFirstNameByEmail(email));

            Integer jobSeekerId = SessionUtil.getJobSeekerId(
                    email);

            if (profile != null && "recruiter".equals(profile.get("role"))) {
                int recruiterId = (Integer) profile.get("user_id");
                java.util.List<java.util.Map<String, Object>> recruiterJobs =
                        dashboardDAO.getRecruiterJobs(recruiterId);
                request.setAttribute("recruiterJobs", recruiterJobs);

                Integer selectedJobId = parseId(request.getParameter("job_id"));
                if (selectedJobId == null && !recruiterJobs.isEmpty()) {
                    selectedJobId = (Integer) recruiterJobs.get(0).get("job_id");
                }

                if (selectedJobId != null) {
                    request.setAttribute("selectedJobId", selectedJobId);
                    request.setAttribute("recruiterApplications",
                            dashboardDAO.getRecruiterApplications(
                                    recruiterId, selectedJobId));
                }
            }

            if (jobSeekerId != null) {
                request.setAttribute(
                        "savedJobs",
                        savedJobDAO.getSavedJobs(jobSeekerId));

                request.setAttribute(
                        "dashboardRows",
                        dashboardDAO.getJobSeekerDashboard(jobSeekerId));
            }
        } catch (SQLException e) {
            throw new ServletException(
                    "Unable to load dashboard data.", e);
        }

        SessionUtil.moveFlashToRequest(request);

        request.getRequestDispatcher(
                "/WEB-INF/views/dashboard.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = SessionUtil.getEmail(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            java.util.Map<String, Object> profile =
                    profileDAO.findProfileByEmail(email);
            if (profile == null || !"recruiter".equals(profile.get("role"))) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            Integer applicationId = parseId(request.getParameter("application_id"));
            Integer jobId = parseId(request.getParameter("job_id"));
            String status = request.getParameter("status");

            if (applicationId == null || jobId == null || status == null) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            boolean updated = dashboardDAO.updateApplicationStatus(
                    (Integer) profile.get("user_id"), applicationId, status);
            if (!updated) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            SessionUtil.setFlash(request, "Application status updated.", false);
            response.sendRedirect(request.getContextPath()
                    + "/dashboard?job_id=" + jobId);
        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Unable to update application status.", e);
        }
    }

    private Integer parseId(String value) {
        try {
            return value == null ? null : Integer.valueOf(value);
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
