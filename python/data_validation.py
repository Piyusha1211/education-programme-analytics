from pathlib import Path
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
DATA = BASE_DIR / "data" / "processed"
schools = pd.read_csv(DATA / "schools.csv")
students = pd.read_csv(DATA / "students.csv")
teachers = pd.read_csv(DATA / "teachers.csv")
activities = pd.read_csv(DATA / "activities.csv")

valid_school_ids = set(schools["School_ID"].dropna())
checks = {
    "Duplicate School IDs": int(schools["School_ID"].duplicated().sum()),
    "Duplicate Student IDs": int(students["Student_ID"].duplicated().sum()),
    "Duplicate Teacher IDs": int(teachers["Teacher_ID"].duplicated().sum()),
    "Missing Student IDs": int(students["Student_ID"].isna().sum()),
    "Missing Student School IDs": int(students["School_ID"].isna().sum()),
    "Invalid Student School references": int((~students["School_ID"].isin(valid_school_ids)).sum()),
    "Invalid baseline scores": int((students["Baseline_Score"].notna() & ~students["Baseline_Score"].between(0,100)).sum()),
    "Invalid endline scores": int((students["Endline_Score"].notna() & ~students["Endline_Score"].between(0,100)).sum()),
    "Assessments marked No": int((students["Assessment_Completed"] == "No").sum()),
    "Missing activity values": int(activities[["School_ID","Reporting_Month","Activities_Planned","Activities_Completed","Field_Visit_Completed"]].isna().sum().sum()),
    "Duplicate school-month activity records": int(activities.duplicated(["School_ID","Reporting_Month"]).sum()),
}
print("\\n========== DATA VALIDATION REPORT ==========")
for name, value in checks.items():
    print(f"{name}: {value}")
print("\\nRECORD COUNTS")
print(f"Schools: {len(schools)}")
print(f"Students: {len(students)}")
print(f"Teachers: {len(teachers)}")
print(f"Programme activities: {len(activities)}")
