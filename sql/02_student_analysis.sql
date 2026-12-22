-- 02. STUDENT PERFORMANCE ANALYSIS

-- Q1: Assessment completion status
SELECT Assessment_Completed, COUNT(*) AS students
FROM Student_Assessments
GROUP BY Assessment_Completed;

-- Q2: Paired-score summary (completed records with both scores)
SELECT COUNT(*) AS paired_students,
       ROUND(AVG(Baseline_Score),2) AS avg_baseline,
       ROUND(AVG(Endline_Score),2) AS avg_endline,
       ROUND(AVG(Endline_Score - Baseline_Score),2) AS avg_improvement
FROM Student_Assessments
WHERE Assessment_Completed = 'Yes'
  AND Baseline_Score IS NOT NULL
  AND Endline_Score IS NOT NULL;

-- Q3: District-wise learning outcomes
SELECT District, COUNT(*) AS paired_students,
       ROUND(AVG(Baseline_Score),2) AS avg_baseline,
       ROUND(AVG(Endline_Score),2) AS avg_endline,
       ROUND(AVG(Endline_Score - Baseline_Score),2) AS avg_improvement
FROM Student_Assessments
WHERE Assessment_Completed = 'Yes'
  AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
GROUP BY District ORDER BY avg_improvement DESC;

-- Q4: Grade-wise learning outcomes
SELECT Grade, COUNT(*) AS paired_students,
       ROUND(AVG(Baseline_Score),2) AS avg_baseline,
       ROUND(AVG(Endline_Score),2) AS avg_endline,
       ROUND(AVG(Endline_Score - Baseline_Score),2) AS avg_improvement
FROM Student_Assessments
WHERE Assessment_Completed = 'Yes'
  AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
GROUP BY Grade ORDER BY Grade;

-- Q5: Students whose scores declined
SELECT Student_ID, School_ID, District, Grade, Baseline_Score, Endline_Score,
       Endline_Score - Baseline_Score AS score_change
FROM Student_Assessments
WHERE Assessment_Completed = 'Yes'
  AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
  AND Endline_Score < Baseline_Score
ORDER BY score_change;

-- Q6: Learning improvement bands
WITH paired AS (
  SELECT Student_ID, Endline_Score - Baseline_Score AS improvement
  FROM Student_Assessments
  WHERE Assessment_Completed='Yes'
    AND Baseline_Score IS NOT NULL AND Endline_Score IS NOT NULL
)
SELECT CASE
         WHEN improvement < 0 THEN 'Declined'
         WHEN improvement = 0 THEN 'No change'
         WHEN improvement <= 10 THEN 'Improved 1-10 points'
         ELSE 'Improved more than 10 points'
       END AS improvement_band,
       COUNT(*) AS students
FROM paired GROUP BY improvement_band
ORDER BY students DESC;
