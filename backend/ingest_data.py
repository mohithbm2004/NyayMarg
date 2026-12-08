import os
import pandas as pd
from database import engine, Base, SessionLocal
from models import Court, Judge, Case

def clear_tables():
    db = SessionLocal()
    try:
        db.query(Case).delete()
        db.query(Judge).delete()
        db.query(Court).delete()
        db.commit()
    except Exception as e:
        print(f"Skipping drop: {e}")
        db.rollback()
    finally:
        db.close()

def main():
    print("Creating tables if they don't exist...")
    Base.metadata.create_all(bind=engine)
    
    print("Clearing old data...")
    clear_tables()

    dataset_dir = os.path.join(os.path.dirname(__file__), "..", "Dataset")
    courts_path = os.path.join(dataset_dir, "courts.csv")
    judges_path = os.path.join(dataset_dir, "judges.csv")
    cases_path = os.path.join(dataset_dir, "cases.csv")
    
    print(f"Ingesting courts from {courts_path}...")
    df_courts = pd.read_csv(courts_path)
    df_courts.to_sql("courts", con=engine, if_exists="append", index=False, chunksize=1000)
    
    print(f"Ingesting judges from {judges_path}...")
    df_judges = pd.read_csv(judges_path)
    df_judges.to_sql("judges", con=engine, if_exists="append", index=False, chunksize=1000)
    
    print(f"Ingesting cases from {cases_path}...")
    df_cases = pd.read_csv(cases_path)
    df_cases["filing_date"] = pd.to_datetime(df_cases["filing_date"]).dt.date
    df_cases.to_sql("cases", con=engine, if_exists="append", index=False, chunksize=1000)
    
    print("Data ingestion complete!")

if __name__ == "__main__":
    main()
