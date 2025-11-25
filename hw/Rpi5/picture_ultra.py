import time
import os
import cv2
import lgpio
from picamera2 import Picamera2

# GPIO 설정 (초음파 센서)
TRIG = 24
ECHO = 23
h = lgpio.gpiochip_open(0)
lgpio.gpio_claim_output(h, TRIG)
lgpio.gpio_claim_input(h, ECHO)

# Picamera2 설정
picam2 = Picamera2()
picam2.configure(picam2.create_video_configuration(main={"size": (640, 480)}))
picam2.start()
time.sleep(1)

# 이미지 저장 폴더
save_dir = "/home/pi/picture_ultra/images"
os.makedirs(save_dir, exist_ok=True)

# 거리 측정 함수 (lgpio 기반)
def measure_distance():
    lgpio.gpio_write(h, TRIG, 1)
    time.sleep(0.00001)
    lgpio.gpio_write(h, TRIG, 0)

    # ECHO 핀 상승 에지 대기
    start_time = time.time()
    while lgpio.gpio_read(h, ECHO) == 0:
        start_time = time.time()
    while lgpio.gpio_read(h, ECHO) == 1:
        stop_time = time.time()

    duration = stop_time - start_time
    distance = (duration * 34300) / 2
    return distance

# 촬영 트리거 관련 변수
should_capture = False
capture_start_time = 0
captured = False

try:
    while True:
        frame = picam2.capture_array()
        frame = cv2.cvtColor(frame, cv2.COLOR_RGB2BGR)

        # 초음파 거리 측정
        distance = measure_distance()
        distance_text = f"{distance:.1f} cm"

        if distance < 15.0 and not should_capture and not captured:
            should_capture = True
            capture_start_time = time.time()
            print("⏱ 거리 15cm 미만 감지! 3초 후 사진 촬영 예정...")

        if should_capture and not captured and (time.time() - capture_start_time >= 3):
            timestamp = time.strftime("%Y%m%d_%H%M%S")
            filename = os.path.join(save_dir, f"image_{timestamp}.jpg")
            picam2.capture_file(filename)
            print(f"📸 사진 촬영 완료: {filename}")
            captured = True

        # 화면 오른쪽 위에 거리 표시
        font = cv2.FONT_HERSHEY_SIMPLEX
        font_scale = 0.7
        color = (0, 255, 255) if distance >= 15.0 else (0, 0, 255)
        thickness = 2

        text_size, _ = cv2.getTextSize(distance_text, font, font_scale, thickness)
        x = frame.shape[1] - text_size[0] - 10
        y = 30
        cv2.putText(frame, distance_text, (x, y), font, font_scale, color, thickness)

        cv2.imshow("Camera Preview", frame)

        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

except KeyboardInterrupt:
    print("🛑 종료됨")
finally:
    picam2.stop()
    lgpio.gpiochip_close(h)
    cv2.destroyAllWindows()

