from pathlib import Path
import sqlite3
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
DATA = BASE_DIR / "data" / "processed"
DB = BASE_DIR / "database" / "education_analytics.db"
DB.parent.mkdir(parents=True, exist_ok=True)

files = {
    "Schools": "schools.csv",
    "Student_Assessments": "students.csv",
    "Teacher_Engagement": "teachers.csv",
    "Programme_Activities": "activities.csv",
}
with sqlite3.connect(DB) as conn:
    for table, filename in files.items():
        df = pd.read_csv(DATA / filename)
        df.to_sql(table, conn, if_exists="replace", index=False)
        print(f"{table}: {len(df)} rows loaded")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_students_school ON Student_Assessments(School_ID)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_teachers_school ON Teacher_Engagement(School_ID)")
    conn.execute("CREATE INDEX IF NOT EXISTS idx_activities_school_month ON Programme_Activities(School_ID, Reporting_Month)")
print(f"\\nDatabase rebuilt: {DB}")
