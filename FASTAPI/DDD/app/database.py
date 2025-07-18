from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

# SQLite 경로
DATABASE_URL = "sqlite:///./storage_system.db"

# SQLAlchemy 엔진 생성
engine = create_engine(
  DATABASE_URL, connect_args={"check_same_thread": False}
)

# DB 세션 팩토리
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# 모델 클래스 상속용 Base 선언
Base = declarative_base()
