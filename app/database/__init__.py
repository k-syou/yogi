from app.database.session import engine
from app.robot.model import Items  # 추가
from app.lost_reports.model import LostReports  # 반드시 포함
from app.database.session import getDb
from app.slot.model import Slot
from app.idcard.model import IDCard
from app.retrieval_log.model import RetrievalLog
def initDb():
    Items.metadata.create_all(bind=engine)