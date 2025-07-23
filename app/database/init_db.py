# app/database/init_db.py

from app.database.session import engine
from app.user.models import User
from app.item.model import Item
from app.database.session import Base

def initDb():
    Base.metadata.create_all(bind=engine)
