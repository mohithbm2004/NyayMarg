from sqlalchemy import Column, String, Integer, Float, Boolean, Date, Text, ForeignKey
from sqlalchemy.orm import relationship
from database import Base

class Court(Base):
    __tablename__ = "courts"

    court_id = Column(String, primary_key=True, index=True)
    court_name = Column(String)
    city = Column(String)
    state = Column(String)
    court_type = Column(String)
    judge_strength = Column(Integer)
    pending_cases = Column(Integer)
    monthly_filing_rate = Column(Integer)
    monthly_disposal_rate = Column(Integer)
    avg_disposal_time_days = Column(Integer)
    infrastructure_score = Column(Float)
    digitization_level = Column(Float)
    backlog_rate = Column(Float)
    utilization_rate = Column(Float)
    efficiency_score = Column(Float)
    backlog_risk_score = Column(Float)
    risk_category = Column(String)

    judges = relationship("Judge", back_populates="court")
    cases = relationship("Case", back_populates="court")


class Judge(Base):
    __tablename__ = "judges"

    judge_id = Column(String, primary_key=True, index=True)
    judge_name = Column(String)
    court_id = Column(String, ForeignKey("courts.court_id"))
    court_name = Column(String)
    state = Column(String)
    specialization = Column(String)
    experience_years = Column(Integer)
    cases_handled = Column(Integer)
    avg_judgment_time_days = Column(Integer)
    reversal_rate = Column(Float)
    bias_index = Column(Float)
    rating_score = Column(Float)

    court = relationship("Court", back_populates="judges")
    cases = relationship("Case", back_populates="judge")


class Case(Base):
    __tablename__ = "cases"

    case_id = Column(String, primary_key=True, index=True)
    case_title = Column(String)
    case_number = Column(String)
    court_id = Column(String, ForeignKey("courts.court_id"))
    court_name = Column(String)
    state = Column(String)
    judge_id = Column(String, ForeignKey("judges.judge_id"))
    case_type = Column(String)
    status = Column(String)
    filing_date = Column(Date)
    hearing_count = Column(Integer)
    complexity_score = Column(Float)
    case_value_lakhs = Column(Float)
    days_pending = Column(Integer)
    public_interest = Column(Boolean)
    law_id = Column(String)
    outcome = Column(Integer)
    case_summary = Column(Text)
    judgment_text = Column(Text)

    court = relationship("Court", back_populates="cases")
    judge = relationship("Judge", back_populates="cases")
