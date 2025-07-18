# 백엔드
✅ 주요 기능
회원가입

입력 항목: username, password, contact

조건:

username은 중복 불가

password는 8자리 이상이며, 특수문자 1개 이상 포함 필수

저장 항목: 사용자 ID, 비밀번호(해시), 전화번호, 생성일시(created_at 자동)

로그인

입력 항목: username, password

검증 성공 시 JWT 토큰 발급 (access_token, bearer 형식)

로그아웃

서버 측 상태는 유지하지 않으며,

클라이언트에게 "토큰을 삭제하라"는 메시지만 반환

회원탈퇴

입력 항목: username, password

검증 성공 시 해당 사용자 정보 DB에서 삭제

JWT 인증

로그인 시 발급받은 토큰을 Swagger UI의 Authorize 버튼에 입력하면 인증된 사용자로 API 요청 가능

⚙ 사용 기술
FastAPI: 비동기 기반의 Python 웹 프레임워크

SQLAlchemy: ORM을 이용한 DB 모델 정의 및 연동

SQLite: 경량 내장형 데이터베이스

JWT: 로그인 인증에 사용 (python-jose 라이브러리 사용)

passlib[bcrypt]: 비밀번호 해시 처리

📂 현재 디렉토리 구조 
pgsql
복사
편집
project/
├── app/
│   ├── main.py              ← FastAPI 진입점
│   ├── auth_utils.py        ← JWT 생성 / 해시 함수
│   ├── user_crud.py         ← DB 처리 로직 (생성/조회/삭제)
│   ├── database.py          ← DB 연결 설정
│   ├── models.py            ← SQLAlchemy 모델
│   └── schemas.py           ← Pydantic 요청/응답 스키마
└── storage_system.db        ← SQLite DB

📘 예외 처리 메시지 예시
아이디 중복: "이미 존재하는 사용자 이름입니다."

로그인 실패: "아이디 또는 비밀번호가 일치하지 않습니다."

탈퇴 실패: "아이디 또는 비밀번호가 일치하지 않습니다."

JWT 토큰 오류: "토큰이 유효하지 않습니다."

`
# 하드웨어 
- 오린카 3D 모델링
- 거치대 모델링