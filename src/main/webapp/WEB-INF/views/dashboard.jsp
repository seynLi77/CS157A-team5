<%--
    Displays the user's dashboard.

    Author: Elaine and Jumana 
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.lockedin.dao.SavedJobDAO" %>
<%@ page import="com.lockedin.util.HtmlUtil" %>

<%
    List<Map<String, Object>> savedJobs =
            (List<Map<String, Object>>) request.getAttribute("savedJobs");

    List<Map<String, Object>> dashboardRows =
            (List<Map<String, Object>>) request.getAttribute("dashboardRows");

    String firstName = (String) request.getAttribute("firstName");
    String userRole = (String) request.getAttribute("userRole");

    List<Map<String, Object>> recruiterJobs =
            (List<Map<String, Object>>) request.getAttribute("recruiterJobs");
    List<Map<String, Object>> recruiterApplications =
            (List<Map<String, Object>>) request.getAttribute("recruiterApplications");
    Object selectedJobId = request.getAttribute("selectedJobId");
    String currentPath = request.getServletPath();

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Dashboard — LockedIn</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/home.css">
    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/jobs.css?v=6">

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/site-ui.css?v=8">

    <style>
        /* Recruiter controls use the same field treatment as recruiter-jobs.jsp. */
        .recruiter-dashboard-page .dashboard-job-picker {
            display: grid;
            grid-template-columns: minmax(0, 520px);
            gap: 8px;
            margin: 0 0 26px;
        }

        .recruiter-dashboard-page .dashboard-job-picker label {
            color: var(--text);
            font-size: 14px;
            font-weight: 600;
        }

        .recruiter-dashboard-page .dashboard-job-picker select {
            box-sizing: border-box;
            width: 100%;
            padding: 11px 13px;
            background: rgba(5, 16, 31, .82);
            color: var(--text);
            border: 1px solid rgba(112, 181, 249, .28);
            border-radius: 8px;
            font: inherit;
            font-size: 14px;
            outline: none;
            transition: border-color .15s, box-shadow .15s;
        }

        .recruiter-dashboard-page .dashboard-job-picker select:focus {
            border-color: var(--blue-light);
            box-shadow: 0 0 0 3px rgba(112, 181, 249, .13);
        }

        @media (max-width: 600px) {
            .recruiter-dashboard-page .dashboard-job-picker {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body class="dashboard-page">

<nav class="navbar">

    <div class="wrap">

        <a class="logo" href="<%= request.getContextPath() %>/home">

            <span class="logo-mark">

                <svg width="26"
                     height="26"
                     viewBox="0 0 24 24">

                    <defs>
                        <mask id="dashboard-keyhole-mask">

                            <rect x="0"
                                  y="0"
                                  width="24"
                                  height="24"
                                  fill="#FFFFFF"/>

                            <circle cx="12"
                                    cy="16.4"
                                    r="1.6"
                                    fill="#000000"/>

                            <path d="M10.9 19.2H13.1L12.6 22.0
                                     C12.6 22.5 11.4 22.5 11.4 22.0Z"
                                  fill="#000000"/>

                        </mask>
                    </defs>

                    <path d="M7 9V8C7 4.5 9.5 2 12 2
                             C14.5 2 17 4.5 17 8V9"
                          stroke="#0A66C2"
                          stroke-width="4"
                          stroke-linecap="round"
                          fill="none"/>

                    <rect x="3.5"
                          y="11"
                          width="17"
                          height="12"
                          rx="4"
                          fill="#0A66C2"
                          mask="url(#dashboard-keyhole-mask)"/>

                </svg>

            </span>

            LockedIn

        </a>


        <div class="nav-actions">
            <% if (!"recruiter".equals(userRole)) { %>
                <a class="btn btn-ghost <%= "/interviews".equals(currentPath) ? "active-nav" : "" %>"
                   href="<%=request.getContextPath()%>/interviews">
                    Interviews
                </a>
                <a class="btn btn-ghost active-nav"
                   href="<%=request.getContextPath()%>/dashboard">
                    Dashboard
                </a>
            <% } %>

            <% if (savedJobs != null) { %>
            <a href="<%= request.getContextPath() %>/jobs"
               class="btn btn-ghost <%= "/jobs".equals(currentPath) ? "active-nav" : "" %>">
                Browse jobs
            </a>
            <% } %>

            <% if ("recruiter".equals(userRole)) { %>
            <a href="<%= request.getContextPath() %>/interviews"
               class="btn btn-ghost <%= "/interviews".equals(currentPath) ? "active-nav" : "" %>">
                Interviews
            </a>
            <a href="<%= request.getContextPath() %>/dashboard"
               class="btn btn-ghost active-nav">
                Dashboard
            </a>
            <a href="<%= request.getContextPath() %>/recruiter-jobs"
               class="btn btn-ghost <%= "/recruiter-jobs".equals(currentPath) ? "active-nav" : "" %>">
                Manage job postings
            </a>
            <% } %>

            <a href="<%= request.getContextPath() %>/profile"
               class="btn btn-ghost <%= "/profile".equals(currentPath) ? "active-nav" : "" %>">
                My Profile
            </a>

            <a href="<%= request.getContextPath() %>/logout"
               class="btn btn-primary">
                Sign out
            </a>

        </div>

    </div>

</nav>


<% if ("recruiter".equals(userRole)) { %>

<main class="page dashboard-page recruiter-dashboard-page">
    <div class="wrap">
        <h1 class="page-title">
            <%= firstName == null || firstName.trim().isEmpty()
                    ? "Your dashboard"
                    : HtmlUtil.escape(firstName) + "'s dashboard" %>
        </h1>

        <% if (request.getAttribute("flashSuccess") != null) { %>
            <div class="flash flash-success">
                <%= HtmlUtil.escape(request.getAttribute("flashSuccess")) %>
            </div>
        <% } %>

        <% if (request.getAttribute("flashError") != null) { %>
            <div class="flash flash-error">
                <%= HtmlUtil.escape(request.getAttribute("flashError")) %>
            </div>
        <% } %>

        <h2 class="section-title">Applications</h2>

        <% if (recruiterJobs == null || recruiterJobs.isEmpty()) { %>
            <p class="empty">
                You have not posted any jobs yet.
                <a class="inline-link" href="<%= ctx %>/recruiter-jobs">Post a job</a>
            </p>
        <% } else { %>
            <form method="get" action="<%= ctx %>/dashboard" class="dashboard-job-picker">
                <label for="dashboard-job">Select a job posting</label>
                <select id="dashboard-job" name="job_id" onchange="this.form.submit()">
                    <% for (Map<String, Object> job : recruiterJobs) { %>
                        <option value="<%= job.get("job_id") %>"
                                <%= String.valueOf(job.get("job_id")).equals(String.valueOf(selectedJobId)) ? "selected" : "" %>>
                            <%= HtmlUtil.escape(job.get("job_name")) %>
                            (<%= HtmlUtil.escape(job.get("job_status")) %>)
                        </option>
                    <% } %>
                </select>
                <noscript><button class="btn btn-ghost btn-small" type="submit">View applications</button></noscript>
            </form>

            <% if (recruiterApplications == null || recruiterApplications.isEmpty()) { %>
                <p class="empty">No applications have been received for this job yet.</p>
            <% } else { %>
                <div class="table-scroll">
                    <table class="data-table recruiter-applications-table">
                        <thead>
                            <tr>
                                <th>Applicant</th>
                                <th>Contact</th>
                                <th>Location</th>
                                <th>Application</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (Map<String, Object> recruiterApplication : recruiterApplications) {
                               String applicationStatus = (String) recruiterApplication.get("status");
                               String displayedStatus = applicationStatus;
                               String statusClass = "Accepted".equals(displayedStatus)
                                       ? "application-status-accepted"
                                       : "Rejected".equals(displayedStatus)
                                       ? "application-status-rejected"
                                       : "Interview".equals(displayedStatus)
                                       ? "application-status-interviewing"
                                       : "application-status-review";
                        %>
                            <tr>
                                <td>
                                        <strong><%= HtmlUtil.escape(recruiterApplication.get("first_name")) %>
                                        <%= HtmlUtil.escape(recruiterApplication.get("last_name")) %></strong>
                                    <br><span class="table-secondary">
                                        Applied <%= HtmlUtil.escape(recruiterApplication.get("submission_date")) %>
                                    </span>
                                </td>
                                <td>
                                    <%= HtmlUtil.escape(recruiterApplication.get("email")) %>
                                    <% String resumeLink = recruiterApplication.get("resume_link") == null
                                            ? ""
                                            : String.valueOf(recruiterApplication.get("resume_link")).trim(); %>
                                    <% if (!resumeLink.isEmpty()) { %>
                                        <br><a class="btn btn-ghost btn-small resume-link"
                                               href="<%= HtmlUtil.escape(resumeLink) %>"
                                               target="_blank" rel="noopener">Resume</a>
                                    <% } else { %>
                                        <br><span class="btn btn-ghost btn-small resume-link is-disabled">Resume</span>
                                    <% } %>
                                </td>
                                <td><%= HtmlUtil.escape(recruiterApplication.get("location")) %></td>
                                <td>
                                    <span class="pill application-status-pill <%=statusClass%>"><%= HtmlUtil.escape(displayedStatus) %></span>
                                    <% if (recruiterApplication.get("message") != null
                                            && !String.valueOf(recruiterApplication.get("message")).trim().isEmpty()) { %>
                                        <button type="button" class="message-trigger" data-message-target="application-message-<%=recruiterApplication.get("application_id")%>">View message</button>
                                        <dialog id="application-message-<%=recruiterApplication.get("application_id")%>" class="message-modal">
                                            <div class="message-modal-header"><strong>Applicant message</strong><button type="button" class="message-modal-close" data-close-message>Close</button></div>
                                            <p><%= HtmlUtil.escape(recruiterApplication.get("message")) %></p>
                                        </dialog>
                                    <% } %>
                                </td>
                                <td class="application-actions">
                                    <form method="post" action="<%= ctx %>/dashboard">
                                        <input type="hidden" name="application_id" value="<%= recruiterApplication.get("application_id") %>">
                                        <input type="hidden" name="job_id" value="<%= selectedJobId %>">
                                        <select name="status" class="application-status-select" aria-label="Application status">
                                            <option value="Submitted" <%= "Submitted".equals(displayedStatus) ? "selected" : "" %>>Submitted</option>
                                            <option value="Interview" <%= "Interview".equals(displayedStatus) ? "selected" : "" %>>Interview</option>
                                            <option value="Accepted" <%= "Accepted".equals(displayedStatus) ? "selected" : "" %>>Accepted</option>
                                            <option value="Rejected" <%= "Rejected".equals(displayedStatus) ? "selected" : "" %>>Rejected</option>
                                        </select>
                                        <button class="btn btn-ghost btn-small" type="submit">Update</button>
                                    </form>
                                    <% if (!"Rejected".equals(displayedStatus)
                                            && !"Accepted".equals(displayedStatus)) { %>
                                        <a class="btn btn-primary btn-small"
                                           href="<%= ctx %>/interviews?application_id=<%= recruiterApplication.get("application_id") %>">
                                            Send interview
                                        </a>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        <% } %>
    </div>
</main>

<% } else if (savedJobs != null) { %>

<main class="page dashboard-page">

    <div class="wrap">

        <h1 class="page-title">
            <%= firstName == null || firstName.trim().isEmpty()
                    ? "Your dashboard"
                    : HtmlUtil.escape(firstName) + "'s dashboard" %>
        </h1>

        <% if (request.getAttribute("flashSuccess") != null) { %>
            <div class="flash flash-success">
                <%= HtmlUtil.escape(request.getAttribute("flashSuccess")) %>
            </div>
        <% } %>

        <% if (request.getAttribute("flashError") != null) { %>
            <div class="flash flash-error">
                <%= HtmlUtil.escape(request.getAttribute("flashError")) %>
            </div>
        <% } %>

        <section>

        <h2 class="section-title">Saved jobs</h2>

        <% if (savedJobs.isEmpty()) { %>

            <p class="empty">
                You haven't saved any jobs yet.
                <a class="inline-link" href="<%= ctx %>/jobs">Browse open jobs</a>
            </p>

        <% } else { %>

        <div class="table-scroll">
        <table class="data-table">

            <thead>
                <tr>
                    <th>Job</th>
                    <th>Company</th>
                    <th>Location</th>
                    <th>Priority</th>
                    <th></th>
                </tr>
            </thead>

            <tbody>

            <% for (Map<String, Object> job : savedJobs) {
                   String priority = (String) job.get("priority");
                   boolean applied = (Boolean) job.get("applied");
                   boolean open = (Boolean) job.get("is_open");
            %>

                <tr>
                    <td>
                        <strong><%= HtmlUtil.escape(job.get("job_name")) %></strong>
                        <% if (!open) { %>
                            <span class="pill pill-closed">Closed</span>
                        <% } %>
                    </td>

                    <td><%= HtmlUtil.escape(job.get("company")) %></td>

                    <td><%= HtmlUtil.escape(job.get("job_location")) %></td>

                    <td>
                        <form method="post" action="<%= ctx %>/saved-jobs"
                              class="inline-form">
                            <input type="hidden" name="action" value="priority">
                            <input type="hidden" name="job_id"
                                   value="<%= job.get("job_id") %>">

                            <select name="priority"
                                    class="priority-select priority-<%= priority.toLowerCase() %>"
                                    aria-label="Priority"
                                    onchange="this.form.submit()">
                                <% for (String p : SavedJobDAO.PRIORITIES) { %>
                                    <option value="<%= p %>"
                                        <%= p.equals(priority) ? "selected" : "" %>>
                                        <%= p %>
                                    </option>
                                <% } %>
                            </select>

                            <noscript>
                                <button type="submit" class="btn btn-ghost btn-small">
                                    Update
                                </button>
                            </noscript>
                        </form>
                    </td>

                    <td class="row-actions">

                        <% if (applied) { %>
                            <span class="pill pill-applied">Applied</span>
                        <% } else if (open) { %>
                            <a class="btn btn-primary btn-small"
                               href="<%= ctx %>/apply?job_id=<%= job.get("job_id") %>">
                                Apply
                            </a>
                        <% } %>

                        <form method="post" action="<%= ctx %>/saved-jobs"
                              class="inline-form">
                            <input type="hidden" name="action" value="remove">
                            <input type="hidden" name="job_id"
                                   value="<%= job.get("job_id") %>">
                            <button type="submit"
                                    class="btn btn-ghost btn-small">
                                Remove
                            </button>
                        </form>

                    </td>
                </tr>

            <% } %>

            </tbody>
        </table>
        </div>

        <% } %>

        </section>

        <section>

        <h2 class="section-title">Your applications</h2>

        <% if (dashboardRows == null || dashboardRows.isEmpty()) { %>

            <p class="empty">You haven't applied to any jobs yet.</p>

        <% } else { %>

        <div class="table-scroll">
        <table class="data-table">

            <thead>
                <tr>
                    <th>Job</th>
                    <th>Company</th>
                    <th>Location</th>
                    <th>Salary</th>
                    <th>Applied on</th>
                    <th>Status</th>
                    <th>Interview date</th>
                    <th>Interview time</th>
                    <th>Interview location</th>
                    <th>Interview status</th>
                </tr>
            </thead>

            <tbody>
            <% for (Map<String, Object> app : dashboardRows) {
                   Object displayStatus = app.get("display_status");
                   Object submissionDate = app.get("submission_date");
                   Object interviewDate = app.get("interview_date");
                   Object interviewTime = app.get("interview_time");
                   Object interviewLocation = app.get("interview_location");
                   Object interviewStatus = app.get("interview_status");
                   String statusText = String.valueOf(displayStatus);
                   String statusClass = "Accepted".equalsIgnoreCase(statusText)
                           ? "application-status-accepted"
                           : "Rejected".equalsIgnoreCase(statusText)
                               ? "application-status-rejected"
                               : "Interview".equalsIgnoreCase(statusText)
                                   ? "application-status-interviewing"
                                   : "application-status-review";
            %>
                <tr>
                    <td><strong><%= HtmlUtil.escape(app.get("job_name")) %></strong></td>
                    <td><%= HtmlUtil.escape(app.get("company")) %></td>
                    <td><%= HtmlUtil.escape(app.get("job_location")) %></td>
                    <td><%= app.get("salary") == null ? "—" : app.get("salary") %></td>
                    <td><%= submissionDate == null ? "—" : submissionDate %></td>
                    <td><span class="pill pill-status <%= statusClass %>"><%= HtmlUtil.escape(displayStatus) %></span></td>
                    <td><%= interviewDate == null ? "—" : interviewDate %></td>
                    <td><%= interviewTime == null ? "—" : interviewTime %></td>
                    <td><%= interviewLocation == null ? "—" : HtmlUtil.escape(interviewLocation) %></td>
                    <td><%= interviewStatus == null ? "—" : HtmlUtil.escape(interviewStatus) %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
        </div>

        <% } %>

        </section>

    </div>

</main>

<% } else { %>

<main>

    <section class="section dashboard-section">

        <div class="wrap">

            <div class="dashboard-copy">

                <h2>
                    Your dashboard
                </h2>

                <p>
                    Track your applications, discover new opportunities,
                    and manage your job search in one place.
                </p>

                <a href="<%= request.getContextPath() %>/profile"
                   class="btn btn-primary">
                    View your profile
                </a>

            </div>


            <div class="dashboard-mock">

                <div class="dashboard-mock-header">
                    <span></span>
                    <span></span>
                    <span></span>
                </div>


                <div class="mock-row">

                    <div>
                        <div class="title">
                            Dashboard content
                        </div>

                        <div class="company">
                            Your applications and job recommendations
                            will appear here.
                        </div>
                    </div>

                    <div>
                        <span class="mock-pill interviewing">
                            Coming soon
                        </span>
                    </div>

                    <div class="mock-days">
                        LockedIn
                    </div>

                </div>


                <div class="mock-row">

                    <div>
                        <div class="title">
                            Keep your profile updated
                        </div>

                        <div class="company">
                            Complete your profile to improve your
                            job search experience.
                        </div>
                    </div>

                    <div>
                        <span class="mock-pill review">
                            Profile
                        </span>
                    </div>

                    <div class="mock-days">

                        <a href="<%= request.getContextPath() %>/profile">
                            View
                        </a>

                    </div>

                </div>

            </div>

        </div>

    </section>

</main>

<% } %>

<script src="<%= request.getContextPath() %>/js/home.js"></script>
<script src="<%= request.getContextPath() %>/js/dashboard.js?v=1"></script>


<footer>

    <div class="wrap">

        <p>
            © 2026 LockedIn.
        </p>

    </div>

</footer>

</body>
</html>
