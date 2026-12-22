# Education Programme Performance & Impact Analysis

## Project purpose
A portfolio project demonstrating a data analyst workflow: data inspection, cleaning, validation, SQL analysis, and Power BI reporting for a hypothetical government-school education programme.

> **Data disclosure:** The workbook contains synthetic practice data. It is not actual Open Links Foundation, Vinoba programme, government, school, teacher, or student data. All findings are illustrative and must not be represented as actual programme outcomes.

## Current dataset
- Schools: 100
- Student assessment records: 2000
- Teacher records: 200
- Programme activity records: 300
- Districts: 5

The workbook's four analytical sheets are `Schools`, `Student_Assessments`, `Teacher_Engagement`, and `Programme_Activities`. The `Data_Quality_Report` sheet is retained in the raw workbook. Formula/helper columns and pivot-style sheets (`Sheet1`, `Sheet2`) are not loaded into the analytical tables.

## Folder structure
```text
Education_Programme_Analytics/
├── data/
│   ├── raw/education_dataset.xlsx
│   └── processed/
├── database/education_analytics.db
├── python/
├── sql/
├── powerbi/
├── reports/
├── tests/
├── README.md
└── requirements.txt
```

## Setup (Windows PowerShell)
```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

## Rebuild the project data
Run from the project root:
```powershell
python python/data_cleaning.py
python python/data_validation.py
python python/load_database.py
pytest -v
```

## SQL analysis
Open `database/education_analytics.db` in DB Browser for SQLite. Use the Execute SQL tab and run queries from:
- `sql/01_exploration.sql`
- `sql/02_student_analysis.sql`
- `sql/03_teacher_analysis.sql`
- `sql/04_programme_analysis.sql`
- `sql/05_school_performance.sql`

Run one query at a time in DB Browser. Some SQL files contain multiple statements separated by semicolons.

## Assessment handling
There are 112 student records marked `Assessment_Completed = No`. These records are retained for completeness and transparency. The paired baseline/endline analysis includes only records marked `Yes` with both scores present. A populated score does not override the completion status.

## Power BI
Import the four processed CSV files or connect to the SQLite database. Create a one-to-many relationship from `Schools[School_ID]` to each fact table's `School_ID`. See `powerbi/README.md` for suggested measures and visuals. A `.pbix` file is not included; create and save it in Power BI Desktop.

## Limitations
This is a synthetic learning project. Descriptive associations do not establish programme impact or causality. Confirm field definitions and reporting rules before making operational recommendations.
