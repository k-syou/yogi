import time
import os
import cv2
import lgpio
import serial
from picamera2 import Picamera2

# GPIO 설정 (초음파 센서)
TRIG = 24
ECHO = 23

# GPIO 초기화 및 핀 모드 설정
gpioHandle = lgpio.gpiochip_open(0)
lgpio.gpio_claim_output(gpioHandle, TRIG)
lgpio.gpio_claim_input(gpioHandle, ECHO)

# 카메라 초기화 및 설정
camera = Picamera2()
camera.configure(camera.create_video_configuration(main={"size": (640, 480)}))
camera.start()
time.sleep(1)  # 카메라 워밍업

# 아두이노 시리얼 포트 설정 (/dev/ttyACM0 또는 /dev/ttyUSB0 확인 필요)
arduinoSerial = serial.Serial('/dev/ttyACM0', 9600, timeout=1)
time.sleep(2)  # 아두이노 연결 초기화 시간 대기

# 이미지 저장 디렉토리 생성
imageSaveDir = "/home/pi/picture_ultra/images"
os.makedirs(imageSaveDir, exist_ok=True)

# 초음파 거리 측정 함수
def measureDistance():
    # 트리거 핀에 펄스 신호를 줘서 초음파 발생
    lgpio.gpio_write(gpioHandle, TRIG, 1)
    time.sleep(0.00001)
    lgpio.gpio_write(gpioHandle, TRIG, 0)

    # ECHO 핀 상승 에지 대기
    startTime = time.time()
    while lgpio.gpio_read(gpioHandle, ECHO) == 0:
        startTime = time.time()

    # ECHO 핀 하강 에지 대기
    while lgpio.gpio_read(gpioHandle, ECHO) == 1:
        stopTime = time.time()

    # 거리 계산
    duration = stopTime - startTime
    distanceCm = (duration * 34300) / 2  # 소리 속도 통해 편도 거리로 변환
    return distanceCm

# 상태 변수
objectDetected = False         # 트리거 시작 여부
detectionStartTime = 0         # 트리거 발생 시간
isPhotoCaptured = False        # 사진이 촬영되었는지 여부
isSignalSentToArduino = False  # 아두이노로 신호가 전송되었는지 여부

try:
    while True:
        # 카메라 프레임 캡처, RGB → BGR 변환
        frame = camera.capture_array()
        frame = cv2.cvtColor(frame, cv2.COLOR_RGB2BGR)

        # 거리 측정
        measuredDistance = measureDistance()
        distanceLabel = f"{measuredDistance:.1f} cm"

        # 거리가 15cm 미만이고 아직 트리거되지 않았다면 트리거 시작
        if measuredDistance < 15.0 and not objectDetected:
            objectDetected = True
            detectionStartTime = time.time()
            print("⏱ 거리 15cm 미만 감지! 3초 후 사진 촬영, 5초 후 아두이노 신호 전송 예정...")

        # 트리거된 상태에서 3초 후 사진 촬영
        if objectDetected and not isPhotoCaptured and (time.time() - detectionStartTime >= 3):
            timestamp = time.strftime("%Y%m%d_%H%M%S")
            imagePath = os.path.join(imageSaveDir, f"image_{timestamp}.jpg")
            camera.capture_file(imagePath)
            print(f"사진 촬영 완료: {imagePath}")
            isPhotoCaptured = True

        # 트리거된 상태에서 5초 지나고 아두이노에 신호 전송
        if objectDetected and not isSignalSentToArduino and (time.time() - detectionStartTime >= 5):
            arduinoSerial.write(b'1')
            print("아두이노로 '1' 전송 완료")
            isSignalSentToArduino = True

        # 프레임 위에 거리 표시
        font = cv2.FONT_HERSHEY_SIMPLEX
        fontScale = 0.7
        fontColor = (0, 255, 255) if measuredDistance >= 15.0 else (0, 0, 255)
        thickness = 2
        textSize, _ = cv2.getTextSize(distanceLabel, font, fontScale, thickness)
        textX = frame.shape[1] - textSize[0] - 10
        textY = 30
        cv2.putText(frame, distanceLabel, (textX, textY), font, fontScale, fontColor, thickness)

        # 실시간 영상 표시
        cv2.imshow("Camera Preview", frame)

        # 'q' 키 입력 시 종료
        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

except KeyboardInterrupt:
    print("사용자에 의해 종료됨")

finally:
    camera.stop()
    lgpio.gpiochip_close(gpioHandle)
    arduinoSerial.close()
    cv2.destroyAllWindows()
