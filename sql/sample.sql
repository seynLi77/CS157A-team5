-- LockedIn database schema and sample data
-- Author: Elaine, Jumana and Gianna
-- Startup seed: rerunning this file replaces the entire lockedin_db schema.

DROP DATABASE IF EXISTS lockedin_db;

CREATE DATABASE lockedin_db;

USE lockedin_db;

-- =========================
-- User and role tables
-- =========================

CREATE TABLE IF NOT EXISTS `user` (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS recruiter (
    user_id INT PRIMARY KEY,
    company VARCHAR(150) NOT NULL,
    industry VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES `user` (user_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS job_seeker (
    user_id INT PRIMARY KEY,
    location VARCHAR(150),
    resume_link VARCHAR(255),
    experience TEXT,
    education VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES `user` (user_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- =========================
-- Job posting tables
-- =========================

CREATE TABLE IF NOT EXISTS job_posting (
    job_id INT PRIMARY KEY AUTO_INCREMENT,
    recruiter_id INT NOT NULL,
    job_status VARCHAR(10) NOT NULL DEFAULT 'open',
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    description TEXT NOT NULL,
    job_name VARCHAR(150) NOT NULL,
    job_type VARCHAR(50) NOT NULL,
    job_location VARCHAR(150) NOT NULL,
    salary DECIMAL(12, 2),
    post_date DATE NOT NULL,
    deadline DATE NOT NULL,
    FOREIGN KEY (recruiter_id) REFERENCES recruiter (user_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS job_requirement (
    job_id INT NOT NULL,
    requirement_number INT NOT NULL,
    description TEXT NOT NULL,
    PRIMARY KEY (job_id, requirement_number),
    FOREIGN KEY (job_id) REFERENCES job_posting (job_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- =========================
-- Skills
-- =========================

CREATE TABLE IF NOT EXISTS skill (
    skill_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS job_seeker_skill (
    job_seeker_id INT NOT NULL,
    skill_id INT NOT NULL,
    PRIMARY KEY (job_seeker_id, skill_id),
    FOREIGN KEY (job_seeker_id) REFERENCES job_seeker (user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skill (skill_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS job_posting_skill (
    job_id INT NOT NULL,
    skill_id INT NOT NULL,
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id) REFERENCES job_posting (job_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skill (skill_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- =========================
-- Application and interview
-- =========================

CREATE TABLE IF NOT EXISTS application (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    job_seeker_id INT NOT NULL,
    job_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    resume_link VARCHAR(255) NOT NULL DEFAULT '',
    message TEXT,
    submission_date DATE NOT NULL,
    last_updated DATE NOT NULL,
    CONSTRAINT chk_application_status CHECK (
        status IN ('Submitted', 'Interview', 'Accepted', 'Rejected')
    ),
    CONSTRAINT uq_application_seeker_job UNIQUE (job_seeker_id, job_id),
    FOREIGN KEY (job_seeker_id) REFERENCES job_seeker (user_id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES job_posting (job_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS saved_job (
    job_seeker_id INT NOT NULL,
    job_id INT NOT NULL,
    priority VARCHAR(10) NOT NULL DEFAULT 'Medium',
    saved_date DATE NOT NULL,
    PRIMARY KEY (job_seeker_id, job_id),
    CONSTRAINT chk_saved_job_priority CHECK (
        priority IN ('High', 'Medium', 'Low')
    ),
    FOREIGN KEY (job_seeker_id) REFERENCES job_seeker (user_id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES job_posting (job_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS interview (
    interview_id INT PRIMARY KEY AUTO_INCREMENT,
    application_id INT NOT NULL,
    recruiter_id INT NOT NULL,
    `date` DATE NOT NULL,
    `time` TIME NOT NULL,
    location VARCHAR(150) NOT NULL,
    message TEXT,
    status VARCHAR(50) NOT NULL,
    CONSTRAINT chk_interview_status CHECK (
        status IN ('Pending', 'Scheduled', 'Declined', 'Completed', 'Cancelled')
    ),
    FOREIGN KEY (application_id) REFERENCES application (application_id) ON DELETE CASCADE,
    FOREIGN KEY (recruiter_id) REFERENCES recruiter (user_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- =========================
-- Sample users
-- =========================

INSERT INTO
    `user` (
        user_id,
        first_name,
        last_name,
        email,
        password
    )
VALUES (
        1,
        'Maya',
        'Chen',
        'maya.chen@example.com',
        'DemoPass_001'
    ),
    (
        2,
        'Daniel',
        'Garcia',
        'daniel.garcia@example.com',
        'DemoPass_002'
    ),
    (
        3,
        'Sophia',
        'Kim',
        'sophia.kim@example.com',
        'DemoPass_003'
    ),
    (
        4,
        'Ethan',
        'Patel',
        'ethan.patel@example.com',
        'DemoPass_004'
    ),
    (
        5,
        'Olivia',
        'Brown',
        'olivia.brown@example.com',
        'DemoPass_005'
    ),
    (
        6,
        'Noah',
        'Wilson',
        'noah.wilson@example.com',
        'DemoPass_006'
    ),
    (
        7,
        'Ava',
        'Davis',
        'ava.davis@example.com',
        'DemoPass_007'
    ),
    (
        8,
        'Liam',
        'Martinez',
        'liam.martinez@example.com',
        'DemoPass_008'
    ),
    (
        9,
        'Isabella',
        'Lee',
        'isabella.lee@example.com',
        'DemoPass_009'
    ),
    (
        10,
        'James',
        'Taylor',
        'james.taylor@example.com',
        'DemoPass_010'
    ),
    (
        101,
        'Emma',
        'Anderson',
        'emma.anderson@example.com',
        'DemoPass_101'
    ),
    (
        102,
        'Lucas',
        'Thomas',
        'lucas.thomas@example.com',
        'DemoPass_102'
    ),
    (
        103,
        'Mia',
        'Jackson',
        'mia.jackson@example.com',
        'DemoPass_103'
    ),
    (
        104,
        'Henry',
        'White',
        'henry.white@example.com',
        'DemoPass_104'
    ),
    (
        105,
        'Sofia',
        'Harris',
        'sofia.harris@example.com',
        'DemoPass_105'
    ),
    (
        106,
        'Benjamin',
        'Martin',
        'benjamin.martin@example.com',
        'DemoPass_106'
    ),
    (
        107,
        'Charlotte',
        'Thompson',
        'charlotte.thompson@example.com',
        'DemoPass_107'
    ),
    (
        108,
        'Alexander',
        'Moore',
        'alexander.moore@example.com',
        'DemoPass_108'
    ),
    (
        109,
        'Amelia',
        'Young',
        'amelia.young@example.com',
        'DemoPass_109'
    ),
    (
        110,
        'Michael',
        'King',
        'michael.king@example.com',
        'DemoPass_110'
    );

-- =========================
-- Sample recruiters
-- =========================

INSERT INTO
    recruiter (user_id, company, industry)
VALUES (1, 'TechNova', 'Software'),
    (2, 'DataBridge', 'Analytics'),
    (3, 'DesignWorks', 'Design'),
    (
        4,
        'CloudPeak',
        'Cloud Computing'
    ),
    (
        5,
        'QualityFirst',
        'Software Testing'
    ),
    (
        6,
        'ProjectHub',
        'Technology Consulting'
    ),
    (
        7,
        'SecureNet',
        'Cybersecurity'
    ),
    (8, 'ApiWorks', 'Software'),
    (
        9,
        'DatabasePro',
        'Information Technology'
    ),
    (
        10,
        'InsightLabs',
        'Business Intelligence'
    );

-- =========================
-- Sample job seekers
-- =========================

INSERT INTO
    job_seeker (
        user_id,
        location,
        resume_link,
        experience,
        education
    )
VALUES (
        101,
        'San Jose, CA',
        'emma_anderson_resume.pdf',
        '1 year internship experience',
        'B.S. Computer Science'
    ),
    (
        102,
        'San Francisco, CA',
        'lucas_thomas_resume.pdf',
        '2 years data analysis experience',
        'B.S. Statistics'
    ),
    (
        103,
        'Oakland, CA',
        'mia_jackson_resume.pdf',
        '3 years UX design experience',
        'B.A. Design'
    ),
    (
        104,
        'Santa Clara, CA',
        'henry_white_resume.pdf',
        '2 years cloud engineering experience',
        'B.S. Information Systems'
    ),
    (
        105,
        'Austin, TX',
        'sofia_harris_resume.pdf',
        '1 year QA experience',
        'B.S. Computer Engineering'
    ),
    (
        106,
        'New York, NY',
        'benjamin_martin_resume.pdf',
        '4 years project management experience',
        'M.S. Technology Management'
    ),
    (
        107,
        'Remote',
        'charlotte_thompson_resume.pdf',
        '2 years security operations experience',
        'B.S. Cybersecurity'
    ),
    (
        108,
        'Seattle, WA',
        'alexander_moore_resume.pdf',
        '3 years backend development experience',
        'B.S. Software Engineering'
    ),
    (
        109,
        'Los Angeles, CA',
        'amelia_young_resume.pdf',
        '5 years database administration experience',
        'B.S. Computer Science'
    ),
    (
        110,
        'Fremont, CA',
        'michael_king_resume.pdf',
        '2 years business intelligence experience',
        'B.S. Business Analytics'
    );

-- =========================
-- Sample skills
-- =========================

INSERT INTO
    skill (skill_id, name)
VALUES (1, 'SQL'),
    (2, 'Python'),
    (3, 'Java'),
    (4, 'JavaScript'),
    (5, 'React'),
    (6, 'AWS'),
    (7, 'Docker'),
    (8, 'Project Management'),
    (9, 'Cybersecurity'),
    (10, 'Data Visualization'),
    (11, 'C++'),
    (12, 'C#'),
    (13, 'Go'),
    (14, 'Ruby'),
    (15, 'HTML'),
    (16, 'CSS'),
    (17, 'Node.js'),
    (18, 'Angular'),
    (19, 'Vue.js'),
    (20, 'Spring Boot'),
    (21, '.NET'),
    (22, 'Django'),
    (23, 'Flask'),
    (24, 'Git'),
    (25, 'Linux'),
    (26, 'Kubernetes'),
    (27, 'Terraform'),
    (28, 'Jenkins'),
    (29, 'Azure'),
    (30, 'Google Cloud Platform'),
    (31, 'PostgreSQL'),
    (32, 'MongoDB'),
    (33, 'REST APIs'),
    (34, 'GraphQL'),
    (35, 'Tableau'),
    (36, 'Power BI'),
    (37, 'Microsoft Excel'),
    (38, 'Machine Learning'),
    (39, 'Deep Learning'),
    (40, 'Data Analysis'),
    (41, 'Statistics'),
    (
        42,
        'Natural Language Processing'
    ),
    (43, 'Computer Vision'),
    (44, 'Unit Testing'),
    (45, 'Agile'),
    (46, 'Scrum'),
    (47, 'Communication'),
    (48, 'Leadership'),
    (49, 'Problem Solving'),
    (50, 'Teamwork');

-- =========================
-- Sample job postings
-- =========================

INSERT INTO
    job_posting (
        job_id,
        recruiter_id,
        job_status,
        is_open,
        description,
        job_name,
        job_type,
        job_location,
        salary,
        post_date,
        deadline
    )
VALUES (
        1001,
        1,
        'open',
        TRUE,
        'Build and maintain web applications with a collaborative engineering team.',
        'Software Engineer Intern',
        'Internship',
        'San Jose, CA',
        72000.00,
        '2026-12-03',
        '2027-01-15'
    ),
    (
        1002,
        2,
        'open',
        TRUE,
        'Analyze business data and create reports for internal stakeholders.',
        'Data Analyst',
        'Full-time',
        'San Francisco, CA',
        88000.00,
        '2026-12-03',
        '2027-02-01'
    ),
    (
        1003,
        3,
        'open',
        TRUE,
        'Create user-centered designs for mobile and web products.',
        'UX/UI Designer',
        'Full-time',
        'Remote',
        95000.00,
        '2026-12-03',
        '2027-01-30'
    ),
    (
        1004,
        4,
        'open',
        TRUE,
        'Manage cloud infrastructure, deployments, and system reliability.',
        'Cloud Engineer',
        'Full-time',
        'Santa Clara, CA',
        120000.00,
        '2026-12-03',
        '2027-02-15'
    ),
    (
        1005,
        5,
        'open',
        TRUE,
        'Write automated tests and improve software quality across product teams.',
        'QA Automation Engineer',
        'Full-time',
        'Austin, TX',
        90000.00,
        '2026-12-03',
        '2027-01-22'
    ),
    (
        1006,
        6,
        'open',
        TRUE,
        'Coordinate Agile software projects across engineering and product teams.',
        'Technical Project Manager',
        'Full-time',
        'New York, NY',
        110000.00,
        '2026-12-03',
        '2027-02-10'
    ),
    (
        1007,
        7,
        'open',
        TRUE,
        'Monitor systems, investigate security events, and respond to threats.',
        'Cybersecurity Analyst',
        'Full-time',
        'Remote',
        105000.00,
        '2026-12-03',
        '2027-03-01'
    ),
    (
        1008,
        8,
        'open',
        TRUE,
        'Design, build, and maintain backend services and REST APIs.',
        'Backend Developer',
        'Full-time',
        'Seattle, WA',
        115000.00,
        '2026-12-03',
        '2027-02-20'
    ),
    (
        1009,
        9,
        'open',
        TRUE,
        'Optimize database performance and support data infrastructure projects.',
        'Database Administrator',
        'Full-time',
        'Los Angeles, CA',
        98000.00,
        '2026-12-03',
        '2027-01-28'
    ),
    (
        1010,
        10,
        'open',
        TRUE,
        'Create dashboards and reports that help teams make better decisions.',
        'Business Intelligence Developer',
        'Contract',
        'Remote',
        75000.00,
        '2026-12-03',
        '2027-02-05'
    );

-- =========================
-- Sample job requirements
-- =========================

INSERT INTO
    job_requirement (
        job_id,
        requirement_number,
        description
    )
VALUES (
        1001,
        1,
        'Bachelor degree in Computer Science or a related field.'
    ),
    (
        1002,
        1,
        'Experience with SQL and data visualization tools.'
    ),
    (
        1003,
        1,
        'Portfolio demonstrating user-centered design work.'
    ),
    (
        1004,
        1,
        'Experience with AWS, Azure, or Google Cloud.'
    ),
    (
        1005,
        1,
        'Experience writing automated software tests.'
    ),
    (
        1006,
        1,
        'Experience managing Agile software projects.'
    ),
    (
        1007,
        1,
        'Knowledge of network security and incident response.'
    ),
    (
        1008,
        1,
        'Experience developing REST APIs.'
    ),
    (
        1009,
        1,
        'Experience with database backup and recovery.'
    ),
    (
        1010,
        1,
        'Experience building dashboards with Power BI or Tableau.'
    );

-- =========================
-- Job seeker skills
-- =========================

INSERT INTO
    job_seeker_skill (job_seeker_id, skill_id)
VALUES (101, 1),
    (101, 2),
    (101, 24),
    (102, 2),
    (102, 10),
    (102, 40),
    (102, 41),
    (103, 5),
    (103, 10),
    (103, 16),
    (104, 6),
    (104, 7),
    (104, 25),
    (105, 3),
    (105, 4),
    (105, 44),
    (106, 8),
    (106, 45),
    (106, 46),
    (107, 9),
    (107, 25),
    (107, 40),
    (108, 2),
    (108, 3),
    (108, 33),
    (109, 1),
    (109, 3),
    (109, 31),
    (110, 1),
    (110, 10),
    (110, 36);

-- =========================
-- Job posting skills
-- =========================

INSERT INTO
    job_posting_skill (job_id, skill_id)
VALUES (1001, 3),
    (1001, 4),
    (1001, 24),
    (1002, 1),
    (1002, 10),
    (1002, 40),
    (1003, 4),
    (1003, 5),
    (1003, 16),
    (1004, 6),
    (1004, 7),
    (1004, 26),
    (1005, 3),
    (1005, 4),
    (1005, 44),
    (1006, 8),
    (1006, 45),
    (1006, 46),
    (1007, 9),
    (1007, 25),
    (1007, 40),
    (1008, 2),
    (1008, 4),
    (1008, 33),
    (1009, 1),
    (1009, 3),
    (1009, 31),
    (1010, 1),
    (1010, 10),
    (1010, 36);

-- =========================
-- Applications
-- =========================

INSERT INTO
    application (
        application_id,
        job_seeker_id,
        job_id,
        status,
        submission_date,
        last_updated
    )
VALUES (
        5001,
        101,
        1001,
        'Submitted',
        '2026-09-11',
        '2026-09-11'
    ),
    (
        5002,
        102,
        1002,
        'Interview',
        '2026-09-12',
        '2026-09-14'
    ),
    (
        5003,
        103,
        1003,
        'Interview',
        '2026-09-13',
        '2026-09-18'
    ),
    (
        5004,
        104,
        1004,
        'Submitted',
        '2026-09-14',
        '2026-09-14'
    ),
    (
        5005,
        105,
        1005,
        'Rejected',
        '2026-09-15',
        '2026-09-20'
    ),
    (
        5006,
        106,
        1006,
        'Interview',
        '2026-09-16',
        '2026-09-22'
    ),
    (
        5007,
        107,
        1007,
        'Interview',
        '2026-09-17',
        '2026-09-19'
    ),
    (
        5008,
        108,
        1008,
        'Submitted',
        '2026-09-18',
        '2026-09-18'
    ),
    (
        5009,
        109,
        1009,
        'Accepted',
        '2026-09-19',
        '2026-09-25'
    ),
    (
        5010,
        110,
        1010,
        'Rejected',
        '2026-09-20',
        '2026-09-29'
    ),
    (
        5011,
        101,
        1002,
        'Interview',
        '2026-12-01',
        '2026-12-02'
    ),
    (
        5012,
        101,
        1003,
        'Accepted',
        '2026-12-01',
        '2026-12-02'
    ),
    (
        5013,
        101,
        1004,
        'Rejected',
        '2026-12-01',
        '2026-12-03'
    ),
    (
        5014,
        101,
        1005,
        'Submitted',
        '2026-12-02',
        '2026-12-02'
    );

-- =========================
-- Saved job
-- =========================

INSERT INTO
    saved_job (
        job_seeker_id,
        job_id,
        priority,
        saved_date
    )
VALUES     (
        101,
        1001,
        'High',
        '2026-12-04'
    ),
    (
        101,
        1002,
        'Medium',
        '2026-12-04'
    ),
    (
        101,
        1003,
        'Low',
        '2026-12-04'
    ),
    (
        101,
        1004,
        'High',
        '2026-12-04'
    ),
    (
        101,
        1005,
        'Medium',
        '2026-12-04'
    ),
    (
        101,
        1006,
        'Low',
        '2026-12-04'
    ),
    (
        101,
        1007,
        'High',
        '2026-12-04'
    ),
    (
        101,
        1008,
        'Medium',
        '2026-12-04'
    ),
    (
        101,
        1009,
        'Low',
        '2026-12-04'
    ),
    (
        101,
        1010,
        'High',
        '2026-12-04'
    ),
    (
        102,
        1001,
        'Medium',
        '2026-09-15'
    );

-- =========================
-- Interviews
-- =========================

INSERT INTO
    interview (
        interview_id,
        application_id,
        recruiter_id,
        `date`,
        `time`,
        location,
        status
    )
VALUES (
        7001,
        5001,
        1,
        '2026-09-21',
        '09:00:00',
        'Zoom',
        'Scheduled'
    ),
    (
        7002,
        5002,
        2,
        '2026-09-22',
        '10:30:00',
        'Zoom',
        'Completed'
    ),
    (
        7003,
        5003,
        3,
        '2026-09-23',
        '13:00:00',
        'San Francisco Office',
        'Completed'
    ),
    (
        7004,
        5004,
        4,
        '2026-09-24',
        '11:00:00',
        'Zoom',
        'Scheduled'
    ),
    (
        7005,
        5005,
        5,
        '2026-09-25',
        '14:00:00',
        'Austin Office',
        'Cancelled'
    ),
    (
        7006,
        5006,
        6,
        '2026-09-26',
        '09:30:00',
        'New York Office',
        'Completed'
    ),
    (
        7007,
        5007,
        7,
        '2026-09-27',
        '15:00:00',
        'Zoom',
        'Scheduled'
    ),
    (
        7008,
        5008,
        8,
        '2026-09-28',
        '10:00:00',
        'Seattle Office',
        'Scheduled'
    ),
    (
        7009,
        5009,
        9,
        '2026-09-29',
        '16:00:00',
        'Los Angeles Office',
        'Completed'
    ),
    (
        7010,
        5010,
        10,
        '2026-09-30',
        '12:00:00',
        'Zoom',
        'Cancelled'
    ),
    (
        7011,
        5011,
        2,
        '2026-12-08',
        '10:00:00',
        'Zoom',
        'Scheduled'
    ),
    (
        7012,
        5012,
        3,
        '2026-12-09',
        '14:00:00',
        'Zoom',
        'Completed'
    );
