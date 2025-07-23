from app.database.session import engine
from app.robot.model import RobotItem  # 추가
from app.item.model import Item  # 반드시 포함
from app.database.session import getDb
from app.slot.model import Slot
from app.idcard.model import IDCard
from app.retrieval_log.model import RetrievalLog
def initDb():
  RobotItem.metadata.create_all(bind=engine)