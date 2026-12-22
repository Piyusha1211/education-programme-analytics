-- 04. PROGRAMME IMPLEMENTATION ANALYSIS

-- Q1: Overall activity completion
SELECT SUM(Activities_Planned) AS planned,
       SUM(Activities_Completed) AS completed,
       ROUND(100.0 * SUM(Activities_Completed) / NULLIF(SUM(Activities_Planned),0),2) AS completion_rate_pct
FROM Programme_Activities;

-- Q2: Completion by district
SELECT District, SUM(Activities_Planned) AS planned,
       SUM(Activities_Completed) AS completed,
       ROUND(100.0 * SUM(Activities_Completed) / NULLIF(SUM(Activities_Planned),0),2) AS completion_rate_pct
FROM Programme_Activities
GROUP BY District ORDER BY completion_rate_pct DESC;

-- Q3: Monthly completion
SELECT Reporting_Month, SUM(Activities_Planned) AS planned,
       SUM(Activities_Completed) AS completed,
       ROUND(100.0 * SUM(Activities_Completed) / NULLIF(SUM(Activities_Planned),0),2) AS completion_rate_pct
FROM Programme_Activities
GROUP BY Reporting_Month ORDER BY Reporting_Month;

-- Q4: Field visit completion rate by district
SELECT District, COUNT(*) AS reporting_records,
       SUM(CASE WHEN Field_Visit_Completed='Yes' THEN 1 ELSE 0 END) AS completed_visits,
       ROUND(100.0 * SUM(CASE WHEN Field_Visit_Completed='Yes' THEN 1 ELSE 0 END) / COUNT(*),2) AS field_visit_rate_pct
FROM Programme_Activities
GROUP BY District ORDER BY field_visit_rate_pct DESC;

-- Q5: School-month records with incomplete activity delivery
SELECT School_ID, District, Reporting_Month, Activities_Planned, Activities_Completed,
       Activities_Planned - Activities_Completed AS activities_not_completed
FROM Programme_Activities
WHERE Activities_Completed < Activities_Planned
ORDER BY activities_not_completed DESC;
