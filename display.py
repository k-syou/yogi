import cv2
import time
import os

# 카메라 장치 경로 (또는 번호)
CAMERA_INDEX = "/dev/video0"  # 또는 정수 8도 가능
FACE_PATH = "face.jpg"
SAVE_PATH = "image.png"

# 화면 해상도
SCREEN_WIDTH = 800
SCREEN_HEIGHT = 480

def take_picture():
    cap = cv2.VideoCapture(CAMERA_INDEX, cv2.CAP_V4L2)
    if not cap.isOpened():
        print("카메라 열기 실패")
        return

    print("사진을 촬영합니다...")
    ret, frame = cap.read()
    if ret:
        # 촬영한 이미지를 해상도에 맞게 리사이즈
        resized = cv2.resize(frame, (SCREEN_WIDTH, SCREEN_HEIGHT))
        cv2.imwrite(FACE_PATH, resized)
        print(f"사진 저장 완료: {FACE_PATH}")
    else:
        print("사진 캡처 실패")
    cap.release()

def show_realtime_camera():
    cap = cv2.VideoCapture(CAMERA_INDEX, cv2.CAP_V4L2)
    if not cap.isOpened():
        print("카메라 열기 실패")
        return

    print("실시간 카메라 시작 (ESC 키로 종료)")
    cv2.namedWindow("Live Camera", cv2.WND_PROP_FULLSCREEN)
    cv2.setWindowProperty("Live Camera", cv2.WND_PROP_FULLSCREEN, cv2.WINDOW_FULLSCREEN)

    while True:
        ret, frame = cap.read()
        if not ret:
            print("프레임 읽기 실패")
            break
        # 프레임 크기 조절
        frame = cv2.resize(frame, (SCREEN_WIDTH, SCREEN_HEIGHT))
        cv2.imshow("Live Camera", frame)
        if cv2.waitKey(1) & 0xFF == 27:  # ESC 키
            break

    cap.release()
    cv2.destroyAllWindows()

def show_saved_image():
    if not os.path.exists(SAVE_PATH):
        print("저장된 이미지가 없습니다.")
        return

    print("저장된 이미지를 표시합니다 (ESC 키로 종료)")
    img = cv2.imread(SAVE_PATH)
    if img is None:
        print("이미지 로드 실패")
        return

    img = cv2.resize(img, (SCREEN_WIDTH, SCREEN_HEIGHT))

    cv2.namedWindow("Saved Image", cv2.WND_PROP_FULLSCREEN)
    cv2.setWindowProperty("Saved Image", cv2.WND_PROP_FULLSCREEN, cv2.WINDOW_FULLSCREEN)
    cv2.imshow("Saved Image", img)
    cv2.waitKey(0)
    cv2.destroyAllWindows()

# 메뉴 루프
while True:
    cmd = input("\n입력 (1: 사진 촬영, 2: 실시간, 3: 이미지 보기, q: 종료): ")
    if cmd == '1':
        take_picture()
    elif cmd == '2':
        show_realtime_camera()
    elif cmd == '3':
        show_saved_image()
    elif cmd.lower() == 'q':
        print("종료합니다.")
        break
    else:
        print("잘못된 입력입니다.")

