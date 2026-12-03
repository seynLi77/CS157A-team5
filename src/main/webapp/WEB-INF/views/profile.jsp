<%--
    Displays the profile page.

    Author: Elaine
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>

<%
    Map<String, Object> profile =
            (Map<String, Object>) request.getAttribute("profile");

    String role = "";
    String currentPath = request.getServletPath();

    if (profile != null &&
            profile.get("role") != null) {

        role = String.valueOf(profile.get("role"));
    }

    String error =
            (String) request.getAttribute("error");

    String success =
            (String) request.getAttribute("success");

    List<Map<String, Object>> skills =
            (List<Map<String, Object>>)
                    request.getAttribute("skills");

    Set<Integer> selectedSkillIds =
            (Set<Integer>)
                    request.getAttribute("selectedSkillIds");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>My Profile — LockedIn</title>

    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/home.css?v=3">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/profile.css?v=7">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/site-ui.css?v=8">

</head>

<body class="profile-page-shell">

<nav class="navbar">

    <div class="wrap nav-content">

        <a class="logo"
           href="<%= request.getContextPath() %>/home">

            <span class="logo-mark">

                <svg width="26"
                     height="26"
                     viewBox="0 0 24 24">

                    <defs>
                        <mask id="profile-keyhole-mask">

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
                          mask="url(#profile-keyhole-mask)"/>

                </svg>

            </span>

            LockedIn

        </a>


        <div class="nav-actions">
            <a href="<%= request.getContextPath() %>/interviews"
               class="btn btn-ghost <%= "/interviews".equals(currentPath) ? "active-nav" : "" %>">
                Interviews
            </a>
            <a href="<%= request.getContextPath() %>/dashboard"
               class="btn btn-ghost <%= "/dashboard".equals(currentPath) ? "active-nav" : "" %>">
                Dashboard
            </a>
            <% if ("recruiter".equals(role)) { %>
                <a href="<%= request.getContextPath() %>/recruiter-jobs"
                   class="btn btn-ghost <%= "/recruiter-jobs".equals(currentPath) ? "active-nav" : "" %>">
                    Manage job postings
                </a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/jobs"
                   class="btn btn-ghost <%= "/jobs".equals(currentPath) ? "active-nav" : "" %>">
                    Browse jobs
                </a>
            <% } %>
            <a href="<%= request.getContextPath() %>/profile"
               class="btn btn-ghost active-nav">
                My Profile
            </a>

            <a href="<%= request.getContextPath() %>/logout"
               class="btn btn-primary">
                Sign out
            </a>

        </div>

    </div>

</nav>


<main class="profile-page">

    <section class="profile-card">

        <div class="profile-heading">

            <h1>
                My Profile
            </h1>

            <p>
                Update your personal information below.
            </p>

        </div>


        <% if (error != null) { %>

            <div class="message error-message">
                <%= error %>
            </div>

        <% } %>


        <% if (success != null) { %>

            <div class="message success-message">
                <%= success %>
            </div>

        <% } %>


        <% if (profile != null) { %>

            <form method="post"
                  action="<%= request.getContextPath() %>/profile">

                <div class="form-section">

                    <h2>
                        Basic Information
                    </h2>


                    <div class="two-column">

                        <div class="form-group">

                            <label for="first_name">
                                First name
                            </label>

                            <input type="text"
                                   id="first_name"
                                   name="first_name"
                                   value="<%= profile.get("first_name") == null
                                           ? ""
                                           : profile.get("first_name") %>"
                                   required>

                        </div>


                        <div class="form-group">

                            <label for="last_name">
                                Last name
                            </label>

                            <input type="text"
                                   id="last_name"
                                   name="last_name"
                                   value="<%= profile.get("last_name") == null
                                           ? ""
                                           : profile.get("last_name") %>"
                                   required>

                        </div>

                    </div>


                    <div class="form-group">

                        <label for="email">
                            Email
                        </label>

                        <input type="email"
                               id="email"
                               value="<%= profile.get("email") == null
                                       ? ""
                                       : profile.get("email") %>"
                               readonly>

                        <small>
                            Email cannot be changed here.
                        </small>

                    </div>


                    <div class="form-group">

                        <label for="password">
                            New password
                        </label>

                        <input type="password"
                               id="password"
                               name="password"
                               placeholder="Leave blank to keep current password">

                        <small>
                            Leave this blank if you do not want to change it.
                        </small>

                    </div>


                    <div class="form-group">

                        <label for="role">
                            Role
                        </label>

                        <input type="text"
                               id="role"
                               value="<%= role %>"
                               readonly>

                    </div>

                </div>


                <% if ("job_seeker".equals(role)) { %>

                    <div class="form-section">

                        <h2>
                            Job Seeker Information
                        </h2>


                        <div class="form-group">

                            <label for="location">
                                Location
                            </label>

                            <input type="text"
                                   id="location"
                                   name="location"
                                   value="<%= profile.get("location") == null
                                           ? ""
                                           : profile.get("location") %>">

                        </div>


                        <div class="form-group">

                            <label for="resume_link">
                                Resume link
                            </label>

                            <input type="text"
                                   id="resume_link"
                                   name="resume_link"
                                   value="<%= profile.get("resume_link") == null
                                           ? ""
                                           : profile.get("resume_link") %>"
                                   placeholder="Paste your resume link">

                        </div>


                        <div class="form-group">

                            <label for="experience">
                                Experience
                            </label>

                            <textarea id="experience"
                                      name="experience"><%= profile.get("experience") == null
                                      ? ""
                                      : profile.get("experience") %></textarea>

                        </div>


                        <div class="form-group">

                            <label for="education">
                                Education
                            </label>

                            <textarea id="education"
                                      name="education"><%= profile.get("education") == null
                                      ? ""
                                      : profile.get("education") %></textarea>

                        </div>


                        <div class="form-group">

                            <label for="skill-search">
                                Skills
                            </label>

                            <div class="skills-picker" id="skills-picker">

                                <div class="skills-picker-input">

                                    <div class="selected-skills" id="selected-skills"></div>

                                    <input id="skill-search"
                                           type="search"
                                           placeholder="Search and add skills"
                                           autocomplete="off">

                                </div>

                                <div class="skills-options" id="skills-options">

                                <% if (skills != null) { %>

                                    <% for (Map<String, Object> skill : skills) {

                                        int skillId =
                                                (Integer)
                                                        skill.get("skill_id");

                                        String skillName =
                                                String.valueOf(
                                                        skill.get("name"));

                                        boolean selected =
                                                selectedSkillIds != null
                                                && selectedSkillIds
                                                .contains(skillId);
                                    %>

                                        <label class="skill-option">

                                            <input type="checkbox"
                                                   name="skill_ids"
                                                   value="<%= skillId %>"
                                                   <%= selected
                                                       ? "checked"
                                                       : "" %>>

                                            <span>
                                                <%= skillName %>
                                            </span>

                                        </label>

                                    <% } %>

                                <% } %>

                                    <p class="skills-no-results" id="skills-no-results" hidden>
                                        No matching skills found.
                                    </p>

                                </div>

                            </div>

                            <small class="form-help">
                                Search for a skill, then select it. You can remove selected skills from the field.
                            </small>

                        </div>

                    </div>

                <% } %>


                <% if ("recruiter".equals(role)) { %>

                    <div class="form-section">

                        <h2>
                            Recruiter Information
                        </h2>


                        <div class="form-group">

                            <label for="company">
                                Company
                            </label>

                            <input type="text"
                                   id="company"
                                   name="company"
                                   value="<%= profile.get("company") == null
                                           ? ""
                                           : profile.get("company") %>"
                                   required>

                        </div>


                        <div class="form-group">

                            <label for="industry">
                                Industry
                            </label>

                            <input type="text"
                                   id="industry"
                                   name="industry"
                                   value="<%= profile.get("industry") == null
                                           ? ""
                                           : profile.get("industry") %>"
                                   required>

                        </div>

                    </div>

                <% } %>



                <button type="submit"
                        class="save-button">
                    Save changes
                </button>

            </form>

        <% } else { %>

            <div class="message error-message">
                Profile information could not be loaded.
            </div>

        <% } %>

    </section>

</main>


<footer>

    <p>
        © 2026 LockedIn.
    </p>

</footer>

<script src="<%= request.getContextPath() %>/js/home.js?v=3"></script>
<script src="<%= request.getContextPath() %>/js/profile.js?v=2"></script>

</body>
</html>
