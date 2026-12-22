-- 03. TEACHER ENGAGEMENT ANALYSIS

-- Q1: Overall teacher engagement
SELECT COUNT(*) AS teachers,
       ROUND(AVG(Activities_Completed),2) AS avg_activities_completed,
       ROUND(AVG(Platform_Logins),2) AS avg_platform_logins,
       ROUND(AVG(Posts_Shared),2) AS avg_posts_shared
FROM Teacher_Engagement;

-- Q2: Training participation
SELECT Training_Attended, COUNT(*) AS teachers
FROM Teacher_Engagement
GROUP BY Training_Attended;

-- Q3: Engagement by district
SELECT District, COUNT(*) AS teachers,
       ROUND(AVG(Activities_Completed),2) AS avg_activities,
       ROUND(AVG(Platform_Logins),2) AS avg_logins,
       ROUND(AVG(Posts_Shared),2) AS avg_posts
FROM Teacher_Engagement
GROUP BY District ORDER BY avg_activities DESC;

-- Q4: Teachers with low platform usage (below overall average logins)
SELECT Teacher_ID, Teacher_Name, School_ID, District, Platform_Logins
FROM Teacher_Engagement
WHERE Platform_Logins < (SELECT AVG(Platform_Logins) FROM Teacher_Engagement)
ORDER BY Platform_Logins;

-- Q5: Training rate by district
SELECT District,
       COUNT(*) AS total_teachers,
       SUM(CASE WHEN Training_Attended='Yes' THEN 1 ELSE 0 END) AS trained_teachers,
       ROUND(100.0 * SUM(CASE WHEN Training_Attended='Yes' THEN 1 ELSE 0 END) / COUNT(*),1) AS training_rate_pct
FROM Teacher_Engagement
GROUP BY District ORDER BY training_rate_pct DESC;
