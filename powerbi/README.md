# Power BI build guide

## Data sources
Import the four CSV files from `data/processed/`:
- schools.csv
- students.csv
- teachers.csv
- activities.csv

## Relationships
Create one-to-many, single-direction relationships:
- Schools[School_ID] -> students[School_ID]
- Schools[School_ID] -> teachers[School_ID]
- Schools[School_ID] -> activities[School_ID]

## Suggested measures (adjust table names to the names used on import)
```dax
Total Schools = DISTINCTCOUNT(schools[School_ID])
Total Students = DISTINCTCOUNT(students[Student_ID])
Total Teachers = DISTINCTCOUNT(teachers[Teacher_ID])

Completed Paired Assessments =
CALCULATE(
    DISTINCTCOUNT(students[Student_ID]),
    students[Assessment_Completed] = "Yes",
    NOT ISBLANK(students[Baseline_Score]),
    NOT ISBLANK(students[Endline_Score])
)

Average Baseline =
CALCULATE(
    AVERAGE(students[Baseline_Score]),
    students[Assessment_Completed] = "Yes",
    NOT ISBLANK(students[Endline_Score])
)

Average Endline =
CALCULATE(
    AVERAGE(students[Endline_Score]),
    students[Assessment_Completed] = "Yes",
    NOT ISBLANK(students[Baseline_Score])
)

Average Improvement = [Average Endline] - [Average Baseline]

Programme Completion Rate =
DIVIDE(
    SUM(activities[Activities_Completed]),
    SUM(activities[Activities_Planned])
)
```

Format `Programme Completion Rate` as Percentage. Do not multiply by 100 in the measure when using percentage formatting.

## Suggested pages
1. Programme overview: schools, students, teachers, activity completion.
2. Student outcomes: baseline vs endline by district and grade; improvement distribution.
3. Teacher engagement: logins, activities, posts, training attendance.
4. Programme delivery: monthly completion and field visits.
5. School performance: school-level learning improvement and delivery completion.

## Important modelling note
Grade and assessment status are student-level fields. They should not be assumed to filter teacher and activity measures meaningfully. Review visual interactions and use separate pages or disable irrelevant cross-filtering where necessary.

No `.pbix` file is included in this project archive. Save the completed Power BI report here as `education_dashboard.pbix`.
