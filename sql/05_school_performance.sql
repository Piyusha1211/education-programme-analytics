-- 05. SCHOOL-LEVEL PERFORMANCE ANALYSIS

-- Q1: Combine school profile with student learning outcomes
WITH student_results AS (
  SELECT School_ID, COUNT(*) AS paired_students,
         AVG(Baseline_Score) AS avg_baseline,
         AVG(Endline_Score) AS avg_endline,
         AVG(Endline_Score - Baseline_Score) AS avg_improvement
  FROM Student_Assessments
  WHERE Assessment_Completed='Yes'
    AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
  GROUP BY School_ID
)
SELECT s.School_ID, s.School_Name, s.District, s.Enrollment,
       COALESCE(r.paired_students,0) AS paired_students,
       ROUND(r.avg_baseline,2) AS avg_baseline,
       ROUND(r.avg_endline,2) AS avg_endline,
       ROUND(r.avg_improvement,2) AS avg_improvement
FROM Schools s LEFT JOIN student_results r ON s.School_ID=r.School_ID
ORDER BY avg_improvement DESC;

-- Q2: Schools with below-zero average improvement
WITH student_results AS (
  SELECT School_ID, AVG(Endline_Score - Baseline_Score) AS avg_improvement
  FROM Student_Assessments
  WHERE Assessment_Completed='Yes'
    AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
  GROUP BY School_ID
)
SELECT s.School_ID, s.School_Name, s.District,
       ROUND(r.avg_improvement,2) AS avg_improvement
FROM Schools s JOIN student_results r ON s.School_ID=r.School_ID
WHERE r.avg_improvement < 0
ORDER BY avg_improvement;

-- Q3: School-level teacher engagement
SELECT s.School_ID, s.School_Name, s.District,
       COUNT(t.Teacher_ID) AS teachers,
       ROUND(AVG(t.Platform_Logins),2) AS avg_platform_logins,
       ROUND(AVG(t.Activities_Completed),2) AS avg_teacher_activities
FROM Schools s LEFT JOIN Teacher_Engagement t ON s.School_ID=t.School_ID
GROUP BY s.School_ID, s.School_Name, s.District
ORDER BY avg_platform_logins;

-- Q4: School-level programme completion
SELECT s.School_ID, s.School_Name, s.District,
       SUM(a.Activities_Planned) AS planned,
       SUM(a.Activities_Completed) AS completed,
       ROUND(100.0 * SUM(a.Activities_Completed) / NULLIF(SUM(a.Activities_Planned),0),2) AS completion_rate_pct
FROM Schools s LEFT JOIN Programme_Activities a ON s.School_ID=a.School_ID
GROUP BY s.School_ID, s.School_Name, s.District
ORDER BY completion_rate_pct;

-- Q5: Schools needing attention (negative learning improvement OR activity completion below 70%)
WITH learning AS (
  SELECT School_ID, AVG(Endline_Score - Baseline_Score) AS avg_improvement
  FROM Student_Assessments
  WHERE Assessment_Completed='Yes'
    AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
  GROUP BY School_ID
),
delivery AS (
  SELECT School_ID,
         100.0 * SUM(Activities_Completed) / NULLIF(SUM(Activities_Planned),0) AS completion_rate_pct
  FROM Programme_Activities GROUP BY School_ID
)
SELECT s.School_ID, s.School_Name, s.District,
       ROUND(l.avg_improvement,2) AS avg_improvement,
       ROUND(d.completion_rate_pct,2) AS completion_rate_pct
FROM Schools s
LEFT JOIN learning l ON s.School_ID=l.School_ID
LEFT JOIN delivery d ON s.School_ID=d.School_ID
WHERE l.avg_improvement < 0 OR d.completion_rate_pct < 70
ORDER BY l.avg_improvement ASC, d.completion_rate_pct ASC;
