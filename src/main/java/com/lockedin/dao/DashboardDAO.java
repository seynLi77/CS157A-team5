package com.lockedin.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.lockedin.util.DBConnection;

/**
 * Loads the combined saved-job and application rows for a job seeker.
 *  @author Elaine
 */

public class DashboardDAO {

    public static final String STATUS_SUBMITTED = "Submitted";
    public static final String STATUS_INTERVIEW = "Interview";
    public static final String STATUS_ACCEPTED = "Accepted";
    public static final String STATUS_REJECTED = "Rejected";

    /** Number of days without an update before an application becomes stale. */
    private static final int DEFAULT_STALE_DAYS = 14;

    /** Returns the first name belonging to the authenticated user's email. */
    public String getFirstNameByEmail(String email) throws SQLException {

        String sql =
                "SELECT first_name FROM `user` WHERE email = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, email);

            try (ResultSet rs = statement.executeQuery()) {
                return rs.next() ? rs.getString("first_name") : null;
            }
        }
    }

    /** Returns job postings owned by a recruiter for the dashboard selector. */
    public List<Map<String, Object>> getRecruiterJobs(int recruiterId)
            throws SQLException {

        String sql =
                "SELECT job_id, job_name, job_status " +
                "FROM job_posting WHERE recruiter_id = ? " +
                "ORDER BY job_id DESC";
        List<Map<String, Object>> jobs = new ArrayList<>();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, recruiterId);
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> job = new HashMap<>();
                    job.put("job_id", rs.getInt("job_id"));
                    job.put("job_name", rs.getString("job_name"));
                    job.put("job_status", rs.getString("job_status"));
                    jobs.add(job);
                }
            }
        }
        return jobs;
    }

    /** Returns applications for one of the recruiter's own postings. */
    public List<Map<String, Object>> getRecruiterApplications(
            int recruiterId, int jobId) throws SQLException {

        String sql =
                "SELECT a.application_id, a.status, " +
                "COALESCE(NULLIF(a.resume_link, ''), js.resume_link) AS resume_link, " +
                "a.message, a.submission_date, a.last_updated, " +
                "u.first_name, u.last_name, u.email, js.location, " +
                "jp.job_name " +
                "FROM application a " +
                "JOIN `user` u ON u.user_id = a.job_seeker_id " +
                "JOIN job_seeker js ON js.user_id = a.job_seeker_id " +
                "JOIN job_posting jp ON jp.job_id = a.job_id " +
                "WHERE jp.job_id = ? AND jp.recruiter_id = ? " +
                "ORDER BY a.submission_date DESC, a.application_id DESC";
        List<Map<String, Object>> applications = new ArrayList<>();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, jobId);
            statement.setInt(2, recruiterId);
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> application = new HashMap<>();
                    application.put("application_id", rs.getInt("application_id"));
                    application.put("status", rs.getString("status"));
                    application.put("resume_link", rs.getString("resume_link"));
                    application.put("message", rs.getString("message"));
                    application.put("submission_date", rs.getDate("submission_date"));
                    application.put("last_updated", rs.getDate("last_updated"));
                    application.put("first_name", rs.getString("first_name"));
                    application.put("last_name", rs.getString("last_name"));
                    application.put("email", rs.getString("email"));
                    application.put("location", rs.getString("location"));
                    application.put("job_name", rs.getString("job_name"));
                    applications.add(application);
                }
            }
        }
        return applications;
    }

    /** Updates an application only when it belongs to this recruiter. */
    public boolean updateApplicationStatus(
            int recruiterId, int applicationId, String status)
            throws SQLException {

        if (!STATUS_SUBMITTED.equals(status)
                && !STATUS_INTERVIEW.equals(status)
                && !STATUS_ACCEPTED.equals(status)
                && !STATUS_REJECTED.equals(status)) {
            throw new IllegalArgumentException("Invalid application status.");
        }

        String sql =
                "UPDATE application a " +
                "JOIN job_posting jp ON jp.job_id = a.job_id " +
                "SET a.status = ?, a.last_updated = CURDATE() " +
                "WHERE a.application_id = ? AND jp.recruiter_id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, status);
            statement.setInt(2, applicationId);
            statement.setInt(3, recruiterId);
            return statement.executeUpdate() == 1;
        }
    }

    public List<Map<String, Object>> getJobSeekerDashboard(int jobSeekerId)
            throws SQLException {
        return getJobSeekerDashboard(jobSeekerId, DEFAULT_STALE_DAYS);
    }

    public List<Map<String, Object>> getJobSeekerDashboard(
            int jobSeekerId, int staleDays) throws SQLException {

        String sql =
                "SELECT jp.job_id, jp.job_name, jp.job_location, jp.salary, " +
                "r.company, " +
                "sj.priority, sj.saved_date, " +
                "a.application_id, a.status AS application_status, " +
                "a.submission_date, a.last_updated, " +
                "CASE " +
                "  WHEN a.application_id IS NULL THEN 'Bookmarked' " +
                "  WHEN a.status = 'Submitted' " +
                "       AND DATEDIFF(CURDATE(), " +
                "           COALESCE(a.last_updated, a.submission_date)) >= ? " +
                "    THEN 'Stale' " +
                "  ELSE a.status " +
                "END AS display_status, " +
                "(a.application_id IS NOT NULL) AS applied, " +
                "(sj.job_id IS NOT NULL) AS bookmarked, " +
                "(SELECT i.`date` FROM interview i " +
                "   WHERE i.application_id = a.application_id " +
                "   ORDER BY i.`date`, i.`time` LIMIT 1) AS interview_date, " +
                "(SELECT i.`time` FROM interview i " +
                "   WHERE i.application_id = a.application_id " +
                "   ORDER BY i.`date`, i.`time` LIMIT 1) AS interview_time, " +
                "(SELECT i.location FROM interview i " +
                "   WHERE i.application_id = a.application_id " +
                "   ORDER BY i.`date`, i.`time` LIMIT 1) AS interview_location, " +
                "(SELECT i.status FROM interview i " +
                "   WHERE i.application_id = a.application_id " +
                "   ORDER BY i.`date`, i.`time` LIMIT 1) AS interview_status " +
                "FROM job_posting jp " +
                "JOIN recruiter r ON r.user_id = jp.recruiter_id " +
                "LEFT JOIN saved_job sj " +
                "  ON sj.job_id = jp.job_id " +
                " AND sj.job_seeker_id = ? " +
                "LEFT JOIN application a " +
                "  ON a.job_id = jp.job_id " +
                " AND a.job_seeker_id = ? " +
                "WHERE a.application_id IS NOT NULL " +
                "ORDER BY COALESCE(a.last_updated, sj.saved_date) DESC, " +
                "         jp.job_id DESC";

        List<Map<String, Object>> rows = new ArrayList<>();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, staleDays);
            statement.setInt(2, jobSeekerId);
            statement.setInt(3, jobSeekerId);

            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();

                    row.put("job_id", rs.getInt("job_id"));
                    row.put("job_name", rs.getString("job_name"));
                    row.put("company", rs.getString("company"));
                    row.put("job_location", rs.getString("job_location"));
                    row.put("salary", rs.getBigDecimal("salary"));

                    row.put("priority", rs.getString("priority"));
                    row.put("saved_date", rs.getDate("saved_date"));
                    row.put("bookmarked", rs.getBoolean("bookmarked"));

                    row.put("application_id", rs.getObject("application_id"));
                    row.put("application_status",
                            rs.getString("application_status"));
                    row.put("display_status", rs.getString("display_status"));
                    row.put("submission_date",
                            rs.getDate("submission_date"));
                    row.put("last_updated", rs.getDate("last_updated"));
                    row.put("applied", rs.getBoolean("applied"));

                    row.put("interview_date",
                            rs.getDate("interview_date"));
                    row.put("interview_time",
                            rs.getTime("interview_time"));
                    row.put("interview_location",
                            rs.getString("interview_location"));
                    row.put("interview_status",
                            rs.getString("interview_status"));

                    rows.add(row);
                }
            }
        }

        return rows;
    }
}
