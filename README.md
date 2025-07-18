# 김권수 SubProject-I

## Frontend

1. Flutter 기초 환경 설정
    - chocolatey 설치
    - Flutter 설치
    - Android Studio 설치
    - Mobile Emulator 실행 확인
    - Flutter 프로젝트 디버깅 실행 후 Emulator 연동 확인

2. Flutter 라우터 기초 세팅
    - `routes/app_routes.dart` 코드 작성
    - `pages` 폴더에 라우팅 테스트 용 page 파일 작성
    - `main.dart` 파일에 라우팅 설정
        - 없는 경우 404 에러 페이지로 이동하도록 설정

## 프로젝트 PM

1. Git 전략 수립
    - 각 도메인 별 branch 생성 하여 관리(domain/dev)
        - ex) front/dev
    - 기능 개발 시 domain/feature-0-function 브랜치 생성하여 작업 수행
        - ex) front/feature-1-loginPage
    - 평일 오후 17:30 일괄 Merge
    - Merge 하기전 같은 파트 혹은 배정된 사람들과 코드 리뷰 필수
    - 중요 기능 같은 경우 팀원들 모두와 공유 될 수 있도록 리뷰 진행
    - 기타 템플릿 및 컨벤션 작성
        - MR 에는 Jira 코드 작성
        - Commit 에는 gitlab 이슈 코드 작성

2. Jira
    - issue 생성시 맨 앞에 [Domain] 형태로 작성
        - ex) [BE], [FE], [HW] 등...
    - 컴포넌트 생성

3. 기타
    - 코드 컨벤션 작성
    - 기획서 작성
    - 요구사항 명세서 작성