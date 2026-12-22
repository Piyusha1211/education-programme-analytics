-- 01. DATABASE EXPLORATION
-- Run each query separately in DB Browser for SQLite.

-- Q1: List tables
SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;

-- Q2: Record counts
SELECT 'Schools' AS table_name, COUNT(*) AS total_records FROM Schools
UNION ALL SELECT 'Student_Assessments', COUNT(*) FROM Student_Assessments
UNION ALL SELECT 'Teacher_Engagement', COUNT(*) FROM Teacher_Engagement
UNION ALL SELECT 'Programme_Activities', COUNT(*) FROM Programme_Activities;

-- Q3: District coverage
SELECT District, COUNT(*) AS schools
FROM Schools GROUP BY District ORDER BY schools DESC;

-- Q4: Enrolment and teacher allocation by district
SELECT District, SUM(Enrollment) AS total_enrolment,
       SUM(Teachers_Assigned) AS teachers_assigned
FROM Schools GROUP BY District ORDER BY total_enrolment DESC;

-- Q5: Check source-to-processed table shape
SELECT * FROM Schools LIMIT 10;
SELECT * FROM Student_Assessments LIMIT 10;
SELECT * FROM Teacher_Engagement LIMIT 10;
SELECT * FROM Programme_Activities LIMIT 10;
