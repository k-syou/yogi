# app/hardware/service.py

import logging
import time

try: 
    import RPi.GPIO as GPIO  # type: ignore[reportMissingModuleSource]
    GPIO.setmode(GPIO.BCM)

    # 이 부분은 어떤거 쓰는지 물어보기
    CAPTURE_PIN = 18        # 실제 연결된 BCM 핀 번호
    GPIO.setup(CAPTURE_PIN, GPIO.OUT)

    # 초기 상태는 0
    GPIO.output(CAPTURE_PIN, 0)
except ImportError:
    logging.warning("RPi.GPIO 라이브러리 없음 — 모킹 모드로 동작합니다.")
    class GPIO:
        BCM = None
        OUT = None
        @staticmethod
        def setmode(x): pass
        @staticmethod
        def setup(pin, mode): pass
        @staticmethod
        def output(pin, value): pass
    CAPTURE_PIN = None

def triggerCapture(db):
    """
    하드웨어에 숫자 '1' 신호를 보내서 본인인증을 위한 촬영을 하도록함
    """
    if CAPTURE_PIN is not None:
        # 신호 1을 보내기
        GPIO.output(CAPTURE_PIN, 1)
        logging.info(f"Sent signal 1 on pin {CAPTURE_PIN}")
    else:
        logging.info("Mock send signal 1 (no GPIO)")
