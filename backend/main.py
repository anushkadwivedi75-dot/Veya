"""VEYA FastAPI Backend — Hormonal Health & Diagnostics Platform.

Provides REST endpoints for authentication, profiles, test records,
symptom journaling, medical reports, unified timeline, and educational content.
Configure PostgreSQL via DATABASE_URL in .env.
"""
from datetime import datetime, timezone
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr
from sqlalchemy import create_engine, Column, String, Float, Boolean, DateTime, Text, Integer, ForeignKey
from sqlalchemy.orm import sessionmaker, declarative_base, Session
import os

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://veya:veya_dev@localhost:5432/veya_db",
)

Base = declarative_base()

# ---------------------------------------------------------------------------
# SQLAlchemy Entities (PostgreSQL-ready)
# ---------------------------------------------------------------------------

class User(Base):
    __tablename__ = "users"
    id = Column(String, primary_key=True, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class UserProfile(Base):
    __tablename__ = "user_profiles"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), unique=True, nullable=False)
    name = Column(String, nullable=False)
    age_group = Column(String, default="25-34")
    preferred_language = Column(String, default="en")
    primary_interest = Column(String, default="general")
    clinician_confirmed_diagnosis = Column(Text, default="")
    updated_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class TestType(Base):
    __tablename__ = "test_types"
    id = Column(String, primary_key=True)
    category = Column(String, nullable=False)
    title = Column(String, nullable=False)
    description = Column(Text, nullable=False)


class Biomarker(Base):
    __tablename__ = "biomarkers"
    id = Column(String, primary_key=True)
    code = Column(String, unique=True, nullable=False)
    name = Column(String, nullable=False)
    default_unit = Column(String, nullable=False)
    reference_note = Column(Text, default="")


class TestRecord(Base):
    __tablename__ = "test_records"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), index=True, nullable=False)
    test_type_id = Column(String, ForeignKey("test_types.id"), nullable=False)
    biomarker_code = Column(String, nullable=False)
    recorded_value = Column(Float, nullable=True)
    unit = Column(String, default="")
    qualitative_label = Column(String, default="")
    is_demo_data = Column(Boolean, default=True)
    notes = Column(Text, default="")
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class SymptomEntry(Base):
    __tablename__ = "symptom_entries"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), index=True, nullable=False)
    domain = Column(String, nullable=False)
    symptom = Column(String, nullable=False)
    severity = Column(Integer, default=2)
    sleep_hours = Column(Float, nullable=True)
    energy_level = Column(Integer, nullable=True)
    mood_label = Column(String, nullable=True)
    notes = Column(Text, default="")
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class MedicalReport(Base):
    __tablename__ = "medical_reports"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), index=True, nullable=False)
    title = Column(String, nullable=False)
    lab_name = Column(String, default="")
    file_type = Column(String, default="PDF")
    storage_key = Column(String, nullable=True)
    ai_summary = Column(Text, default="")
    report_date = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    uploaded_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class ConsultationRecord(Base):
    __tablename__ = "consultation_records"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), index=True, nullable=False)
    clinician_name = Column(String, nullable=False)
    specialty = Column(String, default="Gynecology")
    notes = Column(Text, default="")
    date = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class ConsentRecord(Base):
    __tablename__ = "consent_records"
    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), index=True, nullable=False)
    consent_type = Column(String, nullable=False)
    granted = Column(Boolean, default=False)
    updated_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))


class EducationalArticle(Base):
    __tablename__ = "educational_articles"
    id = Column(String, primary_key=True)
    title = Column(String, nullable=False)
    category = Column(String, nullable=False)
    summary = Column(Text, nullable=False)
    read_time_minutes = Column(Integer, default=4)


# ---------------------------------------------------------------------------
# App & Schemas
# ---------------------------------------------------------------------------

app = FastAPI(
    title="VEYA API",
    version="1.0.0",
    description=(
        "Non-diagnostic hormonal health & at-home strip diagnostics backend. "
        "Prototype readings must be flagged is_demo_data=True until calibrated."
    ),
)

_raw_origins = os.getenv(
    "ALLOWED_ORIGINS",
    "http://localhost:5173,https://veyahealth.in",
)
ALLOWED_ORIGINS = [o.strip() for o in _raw_origins.split(",") if o.strip()]

app.add_middleware(
    CORSMiddleware,
    allow_origins=ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class HealthCheckResponse(BaseModel):
    status: str
    service: str
    medical_disclaimer: str


class RegisterRequest(BaseModel):
    name: str
    email: EmailStr
    password: str


class TestRecordCreate(BaseModel):
    test_type_id: str
    biomarker_code: str
    recorded_value: float | None = None
    unit: str = ""
    qualitative_label: str = "DEMO DATA"
    is_demo_data: bool = True
    notes: str = ""


class SymptomCreate(BaseModel):
    domain: str
    symptom: str
    severity: int
    sleep_hours: float | None = None
    energy_level: int | None = None
    mood_label: str | None = None
    notes: str = ""


@app.get("/health", response_model=HealthCheckResponse)
def health_check():
    return HealthCheckResponse(
        status="ok",
        service="veya-api",
        medical_disclaimer=(
            "VEYA does not diagnose PCOS, perimenopause, or any medical condition."
        ),
    )


@app.post("/api/v1/auth/register", status_code=status.HTTP_201_CREATED)
def register(payload: RegisterRequest):
    if len(payload.password) < 6:
        raise HTTPException(status_code=400, detail="Password must be >= 6 characters")
    return {
        "status": "scaffold",
        "email": payload.email,
        "message": "Wire bcrypt password hashing + JWT issuance + PostgreSQL Session here.",
    }


@app.get("/api/v1/tests")
def list_tests():
    return {
        "items": [],
        "note": "Connect PostgreSQL session via DATABASE_URL to serve persisted records.",
    }


@app.post("/api/v1/tests", status_code=status.HTTP_201_CREATED)
def create_test(payload: TestRecordCreate):
    return {"status": "received", "data": payload.model_dump()}


@app.get("/api/v1/symptoms")
def list_symptoms():
    return {"items": []}


@app.post("/api/v1/symptoms", status_code=status.HTTP_201_CREATED)
def create_symptom(payload: SymptomCreate):
    return {"status": "received", "data": payload.model_dump()}


@app.get("/api/v1/reports")
def list_reports():
    return {"items": []}


@app.get("/api/v1/timeline")
def get_timeline():
    return {"events": []}


@app.get("/api/v1/articles")
def list_articles():
    return {"items": []}
