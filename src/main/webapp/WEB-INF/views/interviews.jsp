<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List,java.util.Map,com.lockedin.util.HtmlUtil" %>
<%
String ctx = request.getContextPath();
String currentPath = request.getServletPath();

boolean recruiter =
    Boolean.TRUE.equals(request.getAttribute("isRecruiter"));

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
    <meta name="viewport"
          content="width=device-width, initial-scale=1">
    <title>Interviews | LockedIn</title>

    <link rel="stylesheet" href="<%=ctx%>/css/home.css">

    <style>
        main {
            max-width: 900px;
            margin: 40px auto;
            padding: 20px;
        }

        article, form.invite {
            border: 1px solid #ccc;
            border-radius: 12px;
            padding: 20px;
            margin: 20px 0;
        }

        label {
            display: block;
            margin-top: 12px;
        }

        input, select, textarea {
            display: block;
            width: 100%;
            box-sizing: border-box;
            padding: 10px;
        }

        button {
            padding: 10px;
            margin-top: 12px;
            cursor: pointer;
        }

        .message {
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }

        .notice {
            padding: 12px;
            border: 1px solid #aaa;
        }
    </style>
    <link rel="stylesheet" href="<%=ctx%>/css/site-ui.css?v=6">
</head>
<body class="interviews-page">
<nav class="navbar">
    <div class="wrap">
        <a class="logo" href="<%=ctx%>/home">
            <span class="logo-mark">
                <svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true">
                    <defs><mask id="interviews-keyhole-mask"><rect width="24" height="24" fill="#FFFFFF"/><circle cx="12" cy="16.4" r="1.6" fill="#000000"/><path d="M10.9 19.2H13.1L12.6 22C12.6 22.5 11.4 22.5 11.4 22Z" fill="#000000"/></mask></defs>
                    <path d="M7 9V8C7 4.5 9.5 2 12 2C14.5 2 17 4.5 17 8V9" stroke="#0A66C2" stroke-width="4" stroke-linecap="round" fill="none"/>
                    <rect x="3.5" y="11" width="17" height="12" rx="4" fill="#0A66C2" mask="url(#interviews-keyhole-mask)"/>
                </svg>
            </span>
            LockedIn
        </a>
        <div class="nav-actions">
            <a class="btn btn-ghost active-nav" href="<%=ctx%>/interviews">Interviews</a>
            <a class="btn btn-ghost <%= "/dashboard".equals(currentPath) ? "active-nav" : "" %>" href="<%=ctx%>/dashboard">Dashboard</a>
            <% if (recruiter) { %>
                <a class="btn btn-ghost <%= "/recruiter-jobs".equals(currentPath) ? "active-nav" : "" %>" href="<%=ctx%>/recruiter-jobs">Manage job postings</a>
            <% } else { %>
                <a class="btn btn-ghost" href="<%=ctx%>/jobs">Browse jobs</a>
            <% } %>
            <a class="btn btn-ghost" href="<%=ctx%>/profile">My Profile</a>
            <a class="btn btn-primary" href="<%=ctx%>/logout">Sign out</a>
        </div>
    </div>
</nav>
<main>
    <h1>Interview invitations</h1>

    <p>
        All interview times use the application's server time zone.
    </p>

    <%
    for (String key :
            new String[]{"flashSuccess", "flashError"}) {
        if (request.getAttribute(key) != null) {
    %>
        <p class="notice" role="status">
            <%=HtmlUtil.escape(request.getAttribute(key))%>
        </p>
    <% }} %>

    <% if (recruiter) { %>
        <h2>Send an invitation</h2>

        <% if (applicants.isEmpty()) { %>
            <p>
                No applicants yet. Candidates must apply
                to one of your jobs first.
            </p>
        <% } else { %>

            <form class="invite"
                  method="post"
                  action="<%=ctx%>/interviews">

                <input type="hidden"
                       name="token"
                       value="<%=HtmlUtil.escape(session.getAttribute("interviewToken"))%>">

                <input type="hidden"
                       name="action"
                       value="invite">

                <label for="applicant">Candidate and job</label>

                <select id="applicant"
                        name="application_id"
                        required>

                    <% for (Map<String,Object> a : applicants) { %>
                        <option value="<%=HtmlUtil.escape(a.get("application_id"))%>"
                                <%=String.valueOf(a.get("application_id")).equals(selectedApplicationId) ? "selected" : ""%>>
                            <%=HtmlUtil.escape(a.get("first_name"))%>
                            <%=HtmlUtil.escape(a.get("last_name"))%>
                            —
                            <%=HtmlUtil.escape(a.get("job_name"))%>
                        </option>
                    <% } %>
                </select>

                <label for="interview-date-display">Interview date</label>
                <div id="interview-date-picker" class="date-picker">
                    <input id="interview-date-display" type="text" inputmode="numeric" autocomplete="off" placeholder="MM / DD / YYYY">
                    <input id="interview-date" type="hidden" required>
                    <button id="interview-date-toggle" class="date-toggle" type="button" aria-label="Open interview date calendar">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="3"></rect><path d="M7 3v4M17 3v4M3 10h18"></path></svg>
                    </button>
                    <div id="interview-calendar" class="calendar-popover" hidden></div>
                </div>
                <label for="interview-time">Interview time</label>
                <input id="interview-time"
                       type="text"
                       inputmode="numeric"
                       placeholder="HH:MM"
                       pattern="(?:[01][0-9]|2[0-3]):[0-5][0-9]"
                       title="Enter time in 24-hour HH:MM format"
                       required>
                <input id="when" name="when" type="hidden" required>
                <span id="interview-date-feedback" class="validation-message" aria-live="polite"></span>

                <label for="location">
                    Location or meeting details
                </label>
                <input id="location"
                       name="location"
                       maxlength="150"
                       required>

                <label for="message">Message (optional)</label>
                <textarea id="message"
                          name="message"
                          maxlength="5000"
                          rows="4"></textarea>

                <button type="submit">Send invitation</button>
            </form>

    <% }} %>

    <h2>
        <%=recruiter
            ? "Sent invitations and responses"
            : "Your invitations"%>
    </h2>

    <% if (invitations.isEmpty()) { %>
        <p>No interview invitations yet.</p>
    <% } %>

    <% for (Map<String,Object> i : invitations) { %>
        <article>
            <h3>
                <%=HtmlUtil.escape(i.get("job_name"))%>
                —
                <%=HtmlUtil.escape(i.get("company"))%>
            </h3>

            <% if (recruiter) { %>
                <p>
                    Candidate:
                    <%=HtmlUtil.escape(i.get("first_name"))%>
                    <%=HtmlUtil.escape(i.get("last_name"))%>
                </p>
            <% } %>

            <p>
                Date: <%=HtmlUtil.escape(i.get("date"))%>
                | Time: <%=HtmlUtil.escape(i.get("time"))%>
            </p>

            <p>
                Location: <%=HtmlUtil.escape(i.get("location"))%>
            </p>

            <p class="message"><%=HtmlUtil.escape(i.get("message"))%></p>

            <p>
                Status:
                <strong>
                    <%=HtmlUtil.escape(i.get("status"))%>
                </strong>
            </p>

            <% if (!recruiter
                    && "Pending".equals(i.get("status"))) { %>

                <form method="post"
                      action="<%=ctx%>/interviews">

                    <input type="hidden"
                           name="token"
                           value="<%=HtmlUtil.escape(session.getAttribute("interviewToken"))%>">

                    <input type="hidden"
                           name="action"
                           value="respond">

                    <input type="hidden"
                           name="interview_id"
                           value="<%=HtmlUtil.escape(i.get("interview_id"))%>">

                    <button name="status" value="Accepted">
                        Accept
                    </button>

                    <button name="status" value="Declined">
                        Decline
                    </button>
                </form>

            <% } %>
        </article>
    <% } %>
</main>
<footer><p>© 2026 LockedIn.</p></footer>
<script src="<%=ctx%>/js/interviews.js?v=1"></script>
</body>
</html>
