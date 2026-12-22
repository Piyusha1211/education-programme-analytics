"""Clean the four analytical tables from data/raw/education_dataset.xlsx.

The raw workbook is preserved unchanged. Formula/helper columns and pivot
sheets are excluded from analysis. Assessment_Completed='No' records are
retained; they are not automatically treated as invalid.
"""
from pathlib import Path
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_FILE = BASE_DIR / "data" / "raw" / "education_dataset.xlsx"
OUT = BASE_DIR / "data" / "processed"
OUT.mkdir(parents=True, exist_ok=True)

SHEETS = {
    "schools.csv": ("Schools", ["School_ID", "School_Name", "District", "Block", "Enrollment", "Teachers_Assigned", "Programme_Start_Date"]),
    "students.csv": ("Student_Assessments", ["Student_ID", "School_ID", "District", "Grade", "Baseline_Score", "Endline_Score", "Assessment_Completed"]),
    "teachers.csv": ("Teacher_Engagement", ["Teacher_ID", "School_ID", "District", "Teacher_Name", "Activities_Completed", "Platform_Logins", "Posts_Shared", "Training_Attended"]),
    "activities.csv": ("Programme_Activities", ["School_ID", "District", "Reporting_Month", "Activities_Planned", "Activities_Completed", "Field_Visit_Completed"]),
}

loaded = {}
for filename, (sheet, columns) in SHEETS.items():
    df = pd.read_excel(RAW_FILE, sheet_name=sheet)[columns].copy()
    for col in df.select_dtypes(include="object").columns:
        df[col] = df[col].str.strip()
    if "Programme_Start_Date" in df.columns:
        df["Programme_Start_Date"] = pd.to_datetime(df["Programme_Start_Date"], errors="coerce").dt.strftime("%Y-%m-%d")
    loaded[filename] = df

schools = loaded["schools.csv"]
students = loaded["students.csv"]
teachers = loaded["teachers.csv"]
activities = loaded["activities.csv"]
valid_school_ids = set(schools["School_ID"].dropna())

rejected_mask = (
    students["Student_ID"].isna() | students["School_ID"].isna()
    | ~students["School_ID"].isin(valid_school_ids)
    | (students["Baseline_Score"].notna() & ~students["Baseline_Score"].between(0, 100))
    | (students["Endline_Score"].notna() & ~students["Endline_Score"].between(0, 100))
)
duplicate_logs = {
    "duplicate_schools.csv": schools[schools.duplicated("School_ID", keep="first")],
    "duplicate_students.csv": students[students.duplicated("Student_ID", keep="first")],
    "duplicate_teachers.csv": teachers[teachers.duplicated("Teacher_ID", keep="first")],
    "duplicate_activities.csv": activities[activities.duplicated(["School_ID", "Reporting_Month"], keep="first")],
    "rejected_students.csv": students[rejected_mask],
}

cleaned = {
    "schools.csv": schools.drop_duplicates("School_ID", keep="first"),
    "students.csv": students.loc[~rejected_mask].drop_duplicates("Student_ID", keep="first"),
    "teachers.csv": teachers.drop_duplicates("Teacher_ID", keep="first"),
    "activities.csv": activities.drop_duplicates(["School_ID", "Reporting_Month"], keep="first"),
}
for filename, df in cleaned.items():
    df.to_csv(OUT / filename, index=False)
for filename, df in duplicate_logs.items():
    df.to_csv(OUT / filename, index=False)

summary = pd.DataFrame({
    "Dataset": list(SHEETS.keys()),
    "Source_Records": [len(loaded[f]) for f in SHEETS],
    "Processed_Records": [len(cleaned[f]) for f in SHEETS],
})
summary["Records_Removed"] = summary["Source_Records"] - summary["Processed_Records"]
summary.to_csv(OUT / "cleaning_summary.csv", index=False)
print(summary.to_string(index=False))
print("\\nCleaning completed. Incomplete assessments were retained.")
