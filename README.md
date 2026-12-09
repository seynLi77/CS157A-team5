# LockedIn

**_An ATS built for the job seeker's side of the process rather than the recruiter's._**

LockedIn is a career-search and application-tracking web application. Job seekers can browse and search open positions, save and prioritize jobs, submit applications, track application status, and respond to interview invitations. Recruiters can create and manage job postings, review applications, update application statuses, and send interview invitations.

The project uses a three-tier architecture:

```text
Browser / JSP views  ->  Java Servlets  ->  DAO / JDBC  ->  MySQL
```

## Features

### Job seekers

- Create an account, log in, and log out.
- Create and update a profile, including education, location, work experience, skills, and resume link.
- Browse and search open jobs.
- View jobs ranked by matching skills and location.
- Save jobs and assign High, Medium, or Low priority.
- Update or remove saved jobs.
- Submit an application with a resume link and message.
- Track applications and saved jobs from the dashboard.
- View application statuses: `Submitted`, `Interview`, `Accepted`, and `Rejected`.
- View stale applications that have not been updated for the configured period.
- View and respond to interview invitations.

### Recruiters

- Create and update a recruiter profile.
- Create, edit, and delete job postings.
- Set job-posting status to `open`, `closed`, or `pending`.
- Select a job posting from the recruiter dashboard.
- View applicants, contact information, location, resume links, messages, and application dates.
- Update application statuses.
- Send interview invitations containing the date, time, location, and message.
- View interview responses and interview statuses.

The Admin role was removed from the final version of the project.

## Tech Stack

- **Client:** HTML, CSS, JavaScript, and JSP
- **Application:** Java Servlets and JSP on Apache Tomcat 11
- **Database:** MySQL
- **Database access:** JDBC with prepared statements
- **Build tool:** Maven
- **Required Java version:** Java 17

## Architecture

```mermaid
graph LR
    User["User"]
    Client["Client Layer<br/>HTML / CSS / JS / JSP"]
    App["Application Layer<br/>Java Servlets"]
    DAO["Data Access Layer<br/>DAO / JDBC"]
    DB[("Database Layer<br/>MySQL")]

    User --> Client
    Client --> App
    App --> DAO
    DAO --> DB
    DB --> DAO
    DAO --> App
    App --> Client
```

The JSP pages provide the user interface. Servlets receive HTTP requests, validate session and role information, and coordinate application logic. DAO classes execute parameterized SQL queries and map database results to Java objects or maps. The database stores users, profiles, jobs, skills, saved jobs, applications, and interviews.

## Project Structure

```text
CS157A-team5/
├─ src/main/java/com/lockedin/
│  ├─ dao/
│  │  ├─ ApplicationDAO.java       # Job applications
│  │  ├─ DashboardDAO.java         # Dashboards and applicant review
│  │  ├─ InterviewDAO.java         # Interview invitations and responses
│  │  ├─ JobDAO.java               # Open-job queries and search
│  │  ├─ ProfileDAO.java           # Profile queries and updates
│  │  ├─ RecruiterJobDAO.java      # Recruiter job-posting CRUD
│  │  └─ SavedJobDAO.java          # Saved-job CRUD and priorities
│  ├─ servlets/
│  │  ├─ ApplyServlet.java
│  │  ├─ DashboardServlet.java
│  │  ├─ InterviewServlet.java
│  │  ├─ JobsServlet.java
│  │  ├─ ProfileServlet.java
│  │  ├─ RecruiterJobsServlet.java
│  │  └─ SavedJobServlet.java
│  └─ util/
│     ├─ DBConnection.java
│     ├─ HtmlUtil.java
│     └─ SessionUtil.java
├─ src/main/resources/
│  └─ db.properties.example
├─ src/main/webapp/
│  ├─ WEB-INF/views/                # JSP views
│  ├─ assets/                       # Images and logos
│  ├─ css/                          # Stylesheets
│  ├─ js/                           # Client-side JavaScript
│  └─ index.jsp                     # Application entry point
├─ sql/
│  └─ sample.sql                    # Database schema and sample data
├─ pom.xml
└─ README.md
```

## Environment Requirements

- Java 17
- Apache Tomcat 11
- MySQL Server
- Maven
- A web browser

## Setup and Run

### 1. Clone the repository

```bash
git clone https://github.com/seynLi77/CS157A-team5.git
cd CS157A-team5
```

### 2. Set up the database

Run the provided schema and sample-data script:

```bash
mysql -u your_username -p < sql/sample.sql
```

The script creates the `lockedin_db` database, creates the required tables, and inserts sample users, jobs, applications, saved jobs, skills, and interviews.

You can verify the database with:

```sql
USE lockedin_db;
SHOW TABLES;
SELECT * FROM job_posting;
SELECT * FROM application;
SELECT * FROM saved_job;
SELECT * FROM interview;
```

### 3. Configure database credentials

Create a local configuration file from the example:

```bash
cp src/main/resources/db.properties.example \
   src/main/resources/db.properties
```

Then edit `src/main/resources/db.properties`:

```properties
db.url=jdbc:mysql://localhost:3306/lockedin_db
db.user=your_mysql_username
db.password=your_mysql_password
```

The local `db.properties` file contains credentials and should not be committed to GitHub.

### 4. Build the project

```bash
mvn clean package
```

The build creates:

```text
target/LockedIn.war
```

### 5. Deploy to Tomcat

Copy the WAR file into the `webapps` directory of Apache Tomcat 11:

```bash
cp target/LockedIn.war /path/to/apache-tomcat-11/webapps/
```

Start Tomcat:

```bash
/path/to/apache-tomcat-11/bin/startup.sh
```

On Windows, run `startup.bat` from the Tomcat `bin` directory. The application can also be deployed through the Community Server Connectors extension in VS Code.

### 6. Open the application

Visit:

```text
http://localhost:8080/LockedIn/
```

The application loads `index.jsp`, which redirects to `/home`. The home page is then handled by `HomeServlet` and displayed through `home.jsp`.

## Sample Accounts

The sample database includes the following accounts:

| Role | Email | Password |
|---|---|---|
| Recruiter | `maya.chen@example.com` | `DemoPass_001` |
| Recruiter | `daniel.garcia@example.com` | `DemoPass_002` |
| Job seeker | `emma.anderson@example.com` | `DemoPass_101` |
| Job seeker | `mia.jackson@example.com` | `DemoPass_103` |

## Database Status Values

Application statuses:

```text
Submitted
Interview
Accepted
Rejected
```

Interview statuses:

```text
Pending
Scheduled
Declined
Completed
Cancelled
```

## Dependencies

| Dependency | Version | Purpose |
|---|---:|---|
| `jakarta.servlet-api` | 6.0.0 | Servlet API provided by Tomcat |
| `mysql-connector-j` | 8.3.0 | MySQL JDBC driver |

Maven downloads the dependencies automatically during the build.

---

> Developed as a semester project for SJSU's CS 157A Database Management Systems course during Fall 2026.
