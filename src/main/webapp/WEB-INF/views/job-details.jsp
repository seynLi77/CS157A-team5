<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map,com.lockedin.util.HtmlUtil" %>
<%
    Map<String,Object> job = (Map<String,Object>) request.getAttribute("job");
    boolean canApply = Boolean.TRUE.equals(request.getAttribute("canApply"));
    boolean recruiter = "recruiter".equals(request.getAttribute("userRole"));
    String ctx = request.getContextPath();
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%=HtmlUtil.escape(job.get("job_name"))%> — LockedIn</title>
    <link rel="stylesheet" href="<%=ctx%>/css/home.css?v=3"><link rel="stylesheet" href="<%=ctx%>/css/jobs.css?v=3"><link rel="stylesheet" href="<%=ctx%>/css/recruiter-jobs.css?v=3">
    <link rel="stylesheet" href="<%=ctx%>/css/site-ui.css?v=1">
</head>
<body class="recruiter-page">
<nav class="navbar">
    <div class="wrap">
        <a class="logo" href="<%=ctx%>/home">
            <span class="logo-mark">
                <svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true">
                    <defs><mask id="job-detail-keyhole-mask"><rect width="24" height="24" fill="#FFFFFF"/><circle cx="12" cy="16.4" r="1.6" fill="#000000"/><path d="M10.9 19.2H13.1L12.6 22C12.6 22.5 11.4 22.5 11.4 22Z" fill="#000000"/></mask></defs>
                    <path d="M7 9V8C7 4.5 9.5 2 12 2C14.5 2 17 4.5 17 8V9" stroke="#0A66C2" stroke-width="4" stroke-linecap="round" fill="none"/>
                    <rect x="3.5" y="11" width="17" height="12" rx="4" fill="#0A66C2" mask="url(#job-detail-keyhole-mask)"/>
                </svg>
            </span>
            LockedIn
        </a>
        <div class="nav-actions">
            <% if (recruiter) { %>
                <a class="btn btn-ghost" href="<%=ctx%>/interviews">Interviews</a>
                <a class="btn btn-ghost" href="<%=ctx%>/dashboard">Dashboard</a>
                <a class="btn btn-ghost active-nav" href="<%=ctx%>/recruiter-jobs">Manage job postings</a>
                <a class="btn btn-ghost" href="<%=ctx%>/profile">My Profile</a>
            <% } else { %>
                <a class="btn btn-ghost" href="<%=ctx%>/interviews">Interviews</a>
                <a class="btn btn-ghost" href="<%=ctx%>/dashboard">Dashboard</a>
                <a class="btn btn-ghost active-nav" href="<%=ctx%>/jobs">Browse jobs</a>
                <a class="btn btn-ghost" href="<%=ctx%>/profile">My Profile</a>
            <% } %>
            <a class="btn btn-primary" href="<%=ctx%>/logout">Sign out</a>
        </div>
    </div>
</nav>
<main class="page recruiter-content"><div class="wrap narrow">
    <a class="btn btn-ghost back-link" href="<%=ctx%><%=recruiter ? "/recruiter-jobs" : "/jobs"%>">Back</a>
    <article class="job-detail-card">
        <div class="detail-top"><div><p class="eyebrow">JOB POSTING</p><h1><%=HtmlUtil.escape(job.get("job_name"))%></h1><p class="company-name"><%=HtmlUtil.escape(job.get("company"))%></p></div><span class="pill status-<%=job.get("job_status")%>"><%=HtmlUtil.escape(job.get("job_status"))%></span></div>
        <div class="detail-meta"><span><%=HtmlUtil.escape(job.get("job_type"))%></span><span><%=HtmlUtil.escape(job.get("job_location"))%></span><span><%=job.get("salary") == null ? "Pay not listed" : "$" + job.get("salary")%></span><span>Apply by <%=job.get("deadline")%></span></div>
        <section class="detail-section"><h2>About the role</h2><p class="detail-copy"><%=HtmlUtil.escape(job.get("description"))%></p></section>
        <section class="detail-section"><h2>Desired skills</h2><div class="skill-list"><% for(String skill : String.valueOf(job.get("skills")).split(",")) { if(!skill.trim().isEmpty()) { %><span class="skill-chip"><%=HtmlUtil.escape(skill.trim())%></span><% }} %></div></section>
        <section class="detail-section"><h2>Qualifications</h2><ul><% for(String requirement : String.valueOf(job.get("qualifications")).split("\\R")) { if(!requirement.trim().isEmpty()) { %><li><%=HtmlUtil.escape(requirement.trim())%></li><% }} %></ul></section>
        <% if(canApply) { %><div class="detail-actions"><a class="btn btn-primary" href="<%=ctx%>/apply?job_id=<%=job.get("job_id")%>">Apply to this job</a></div><% } %>
    </article>
</div></main><footer><p>© 2026 LockedIn.</p></footer>
</body></html>
