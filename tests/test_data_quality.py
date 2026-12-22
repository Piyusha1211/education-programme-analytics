from pathlib import Path
import pandas as pd

BASE = Path(__file__).resolve().parent.parent
DATA = BASE / "data" / "processed"
schools = pd.read_csv(DATA / "schools.csv")
students = pd.read_csv(DATA / "students.csv")
teachers = pd.read_csv(DATA / "teachers.csv")
activities = pd.read_csv(DATA / "activities.csv")

def test_expected_table_sizes():
    assert len(schools) == 100
    assert len(students) == 2000
    assert len(teachers) == 200
    assert len(activities) == 300

def test_primary_keys_are_unique():
    assert schools["School_ID"].is_unique
    assert students["Student_ID"].is_unique
    assert teachers["Teacher_ID"].is_unique

def test_student_school_references_are_valid():
    assert students["School_ID"].notna().all()
    assert students["School_ID"].isin(set(schools["School_ID"])).all()

def test_student_scores_are_between_zero_and_100():
    assert students["Baseline_Score"].between(0, 100).all()
    assert students["Endline_Score"].between(0, 100).all()

def test_teacher_school_references_are_valid():
    assert teachers["School_ID"].isin(set(schools["School_ID"])).all()

def test_activity_school_references_are_valid():
    assert activities["School_ID"].isin(set(schools["School_ID"])).all()

def test_school_month_activity_key_is_unique():
    assert not activities.duplicated(["School_ID", "Reporting_Month"]).any()

def test_incomplete_assessments_are_retained():
    assert (students["Assessment_Completed"] == "No").sum() == 112
