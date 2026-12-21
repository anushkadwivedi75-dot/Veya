# VEYA Backend (FastAPI + PostgreSQL Scaffold)

This directory contains the structured FastAPI + SQLAlchemy backend architecture for **VEYA**.

## Entities modeled in `main.py`
- `User`, `UserProfile`, `ConsentRecord`
- `TestType`, `Biomarker`, `TestRecord`
- `SymptomEntry`, `MedicalReport`, `ConsultationRecord`
- `EducationalArticle`

## Local Setup (when Python 3.11+ & PostgreSQL are installed)
```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
set DATABASE_URL=postgresql://veya:veya_dev@localhost:5432/veya_db
uvicorn main:app --reload --port 8000
```

Interactive OpenAPI docs will be available at `http://localhost:8000/docs`.

> **Note:** The Flutter app runs completely standalone using local repository persistence and explicit `DEMO DATA` until you connect this backend URL, OCR credentials, OpenCV calibration pipeline, or optional Firebase Cloud Messaging configuration.
