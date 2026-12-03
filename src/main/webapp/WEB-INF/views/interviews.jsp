<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List,java.util.Map,com.lockedin.util.HtmlUtil" %>
<%
    String ctx = request.getContextPath();
    boolean recruiter = Boolean.TRUE.equals(request.getAttribute("isRecruiter"));
    List<Map<String,Object>> invitations =
            (List<Map<String,Object>>) request.getAttribute("invitations");
    List<Map<String,Object>> applicants =
            (List<Map<String,Object>>) request.getAttribute("applicants");
    String selectedApplicationId =
            (String) request.getAttribute("selectedApplicationId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Interviews — LockedIn</title>
    <link rel="stylesheet" href="<%=ctx%>/css/home.css">
    <link rel="stylesheet" href="<%=ctx%>/css/jobs.css?v=6">
    <style>
        body.interviews-page {
            font-family: Arial, Helvetica, sans-serif;
        }
        body.interviews-page h1,
        body.interviews-page h2,
        body.interviews-page h3 {
            font-family: Arial, Helvetica, sans-serif;
        }
        body.interviews-page .logo-mark {
            width: 28px;
            height: 28px;
            background: url("<%=ctx%>/assets/lockedin-logo.png") center / contain no-repeat;
            font-size: 0;
        }
        body.interviews-page .logo-mark svg {
            display: none;
        }
        body {
            background: #ffffff;
            color: #172033;
        }
        .navbar {
            background: #ffffff;
            border-bottom: 1px solid #e5eaf0;
        }
        .navbar .logo { color: #172033; }
        .navbar .btn-ghost {
            color: #172033;
            border-color: #b8c2cc;
        }
        .navbar .btn-ghost:hover {
            border-color: #172033;
            background: #f4f7fa;
        }
        .navbar.scrolled {
            background: rgba(255, 255, 255, .96);
            box-shadow: 0 6px 16px rgba(30, 55, 80, .12), 0 2px 6px rgba(30, 55, 80, .08);
        }
        .interview-page { padding-top: 110px; }
        .interview-page .empty,
        .interview-page .table-secondary { color: #718096; }
        .interview-header { margin-bottom: 28px; }
        .interview-header h1 { margin-bottom: 8px; }
        .interview-header p { color: #718096; margin: 0; }
        .interview-section { margin-top: 34px; }
        .interview-section:first-of-type { margin-top: 0; }
        .interview-form-card, .interview-card {
            background: #f8fafc; border: 1px solid #d8e0e9;
            border-radius: 8px;
        }
        .interview-form-card { padding: 24px; }
        .interview-form-card h2, .interview-section h2 {
            font-family: var(--font-header); font-size: 22px;
            color: #172033; font-weight: 600; margin: 0 0 16px;
        }
        .interview-form-grid {
            display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px;
        }
        .interview-field { display: flex; flex-direction: column; gap: 6px; }
        .interview-field-wide { grid-column: 1 / -1; }
        .interview-field label { color: #172033; font-size: 14px; font-weight: 600; }
        .interview-field input, .interview-field select, .interview-field textarea {
            box-sizing: border-box; width: 100%; padding: 11px 13px;
            background: #ffffff; color: #172033;
            border: 1px solid #d8e0e9; border-radius: 8px;
            font: inherit; font-size: 14px; outline: none;
            transition: border-color .15s, box-shadow .15s;
        }
        .interview-field textarea { min-height: 100px; resize: vertical; }
        .interview-field input:focus, .interview-field select:focus,
        .interview-field textarea:focus {
            border-color: #0A66C2;
            box-shadow: 0 0 0 3px rgba(10, 102, 194, .12);
        }
        .interview-form-actions { display: flex; justify-content: flex-end; margin-top: 20px; }
        .interview-card { padding: 22px 24px; margin-bottom: 14px; }
        .interview-card h3 {
            font-family: var(--font-header); font-size: 19px; font-weight: 600; margin: 0 0 12px;
        }
        .interview-card p { margin: 8px 0; color: #4a5568; }
        .interview-card strong { color: #172033; }
        .interview-message { white-space: pre-wrap; overflow-wrap: anywhere; padding-top: 8px; }
        .interview-card form { margin-top: 16px; display: flex; gap: 8px; }
        .interview-card form .btn-danger {
            background: transparent; color: #F0876B; border-color: #F0876B;
        }
        .interview-card form .btn-danger:hover { background: rgba(240, 135, 107, .1); }
        .interview-card .pill-status {
            background: rgba(10, 102, 194, .1);
            color: #0A66C2;
        }
        footer { color: #718096; }
        @media (max-width: 700px) {
            .interview-form-grid { grid-template-columns: 1fr; }
            .interview-field-wide { grid-column: auto; }
            .interview-card, .interview-form-card { padding: 18px; }
        }
    </style>
    <link rel="stylesheet" href="<%=ctx%>/css/site-ui.css?v=6">
</head>
<body class="interviews-page">
<nav class="navbar">
    <div class="wrap">
        <a class="logo" href="<%=ctx%>/home">
            <span class="logo-mark" aria-hidden="true"></span>
            LockedIn
        </a>
        <div class="nav-actions">
            <a class="btn btn-ghost" href="<%=ctx%>/dashboard">Dashboard</a>
            <% if (recruiter) { %>
                <a class="btn btn-ghost" href="<%=ctx%>/recruiter-jobs">Manage job postings</a>
            <% } else { %>
                <a class="btn btn-ghost" href="<%=ctx%>/jobs">Browse jobs</a>
            <% } %>
            <a class="btn btn-ghost" href="<%=ctx%>/profile">My Profile</a>
            <a class="btn btn-primary" href="<%=ctx%>/logout">Sign out</a>
        </div>
    </div>
</nav>

<main class="page interview-page">
    <div class="wrap">
        <div class="interview-header">
            <h1 class="page-title">Interviews</h1>
            <p>Manage interview invitations and keep track of upcoming conversations.</p>
        </div>

        <% if (request.getAttribute("flashSuccess") != null) { %>
            <div class="flash flash-success" role="status">
                <%=HtmlUtil.escape(request.getAttribute("flashSuccess"))%>
            </div>
        <% } %>
        <% if (request.getAttribute("flashError") != null) { %>
            <div class="flash flash-error" role="alert">
                <%=HtmlUtil.escape(request.getAttribute("flashError"))%>
            </div>
        <% } %>

        <% if (recruiter) { %>
            <section class="interview-section">
                <div class="interview-form-card">
                    <h2>Send an interview invitation</h2>
                    <% if (applicants == null || applicants.isEmpty()) { %>
                        <p class="empty">No applicants yet. Candidates must apply to one of your jobs first.</p>
                    <% } else { %>
                        <form method="post" action="<%=ctx%>/interviews">
                            <input type="hidden" name="token" value="<%=HtmlUtil.escape(session.getAttribute("interviewToken"))%>">
                            <input type="hidden" name="action" value="invite">
                            <div class="interview-form-grid">
                                <div class="interview-field interview-field-wide">
                                    <label for="applicant">Candidate and job</label>
                                    <select id="applicant" name="application_id" required>
                                        <% for (Map<String,Object> a : applicants) { %>
                                            <option value="<%=HtmlUtil.escape(a.get("application_id"))%>"
                                                    <%=String.valueOf(a.get("application_id")).equals(selectedApplicationId) ? "selected" : ""%>>
                                                <%=HtmlUtil.escape(a.get("first_name"))%>
                                                <%=HtmlUtil.escape(a.get("last_name"))%>
                                                — <%=HtmlUtil.escape(a.get("job_name"))%>
                                            </option>
                                        <% } %>
                                    </select>
                                </div>
                                <div class="interview-field">
                                    <label for="when">Interview date and time</label>
                                    <input id="when" name="when" type="datetime-local" required>
                                </div>
                                <div class="interview-field">
                                    <label for="location">Location or meeting details</label>
                                    <input id="location" name="location" maxlength="150" required>
                                </div>
                                <div class="interview-field interview-field-wide">
                                    <label for="message">Message <span class="table-secondary">(optional)</span></label>
                                    <textarea id="message" name="message" maxlength="5000" rows="4"></textarea>
                                </div>
                            </div>
                            <div class="interview-form-actions">
                                <button class="btn btn-primary" type="submit">Send invitation</button>
                            </div>
                        </form>
                    <% } %>
                </div>
            </section>
        <% } %>

        <section class="interview-section">
            <h2><%=recruiter ? "Sent invitations and responses" : "Your invitations"%></h2>
            <% if (invitations == null || invitations.isEmpty()) { %>
                <p class="empty">No interview invitations yet.</p>
            <% } else { %>
                <% for (Map<String,Object> i : invitations) { %>
                    <article class="interview-card">
                        <h3>
                            <%=HtmlUtil.escape(i.get("job_name"))%>
                            <span class="table-secondary">— <%=HtmlUtil.escape(i.get("company"))%></span>
                        </h3>
                        <% if (recruiter) { %>
                            <p>Candidate: <strong><%=HtmlUtil.escape(i.get("first_name"))%>
                                <%=HtmlUtil.escape(i.get("last_name"))%></strong></p>
                        <% } %>
                        <p>Date: <strong><%=HtmlUtil.escape(i.get("date"))%></strong>
                            &nbsp;|&nbsp; Time: <strong><%=HtmlUtil.escape(i.get("time"))%></strong></p>
                        <p>Location: <strong><%=HtmlUtil.escape(i.get("location"))%></strong></p>
                        <p class="interview-message"><%=HtmlUtil.escape(i.get("message"))%></p>
                        <p>Status: <span class="pill pill-status"><%=HtmlUtil.escape(i.get("status"))%></span></p>
                        <% if (!recruiter && "Pending".equals(i.get("status"))) { %>
                            <form method="post" action="<%=ctx%>/interviews">
                                <input type="hidden" name="token" value="<%=HtmlUtil.escape(session.getAttribute("interviewToken"))%>">
                                <input type="hidden" name="action" value="respond">
                                <input type="hidden" name="interview_id" value="<%=HtmlUtil.escape(i.get("interview_id"))%>">
                                <button class="btn btn-primary" name="status" value="Scheduled">Accept</button>
                                <button class="btn btn-danger" name="status" value="Declined">Decline</button>
                            </form>
                        <% } %>
                    </article>
                <% } %>
            <% } %>
        </section>
    </div>
</main>

<footer>
    <div class="wrap"><p>© 2026 LockedIn. A student project — CS157A Team 5.</p></div>
</footer>
</body>
</html>
