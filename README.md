# FamilyHub (패밀리허브)

가족을 위한 통합 허브 서비스

## 📋 프로젝트 개요

FamilyHub는 가족 구성원들이 함께 사용할 수 있는 통합 플랫폼입니다. 피드, 앨범, 가계부, 일정 관리, 투자/자산 관리 등 다양한 기능을 제공합니다.

## 🚀 주요 기능

- **피드**: 인스타그램 스타일의 가족 피드, 사진/영상 공유, 댓글/리액션
- **앨범**: 가족 행사/여행 앨범 관리
- **가계부**: 수입/지출 관리, 월간 통계, 예산 설정
- **일정**: 가족 공동 일정 관리, RSVP, 알림
- **투자/자산**: 자산 현황, 주식/예적금 관리, 목표 설정

## 🛠 기술 스택

### Backend
- Spring Boot 3.2.1
- Spring Security
- Spring Data JPA
- PostgreSQL
- Redis
- JWT Authentication

### Frontend
- Thymeleaf
- Bootstrap 5.3.2
- jQuery 3.7.1
- Font Awesome 6.5.1

## 📁 프로젝트 구조

```
familyhub/
├── docs/                           # 문서
│   ├── familyhub-specification.md  # 기획서
│   ├── api-specification.md        # API 스펙
│   ├── database-schema.sql         # DB 스키마
│   └── wireframe-specification.md  # 화면 설계서
├── src/
│   ├── main/
│   │   ├── java/com/familyhub/
│   │   │   ├── config/             # 설정
│   │   │   ├── controller/         # 컨트롤러
│   │   │   ├── dto/                # DTO
│   │   │   ├── entity/             # 엔티티
│   │   │   ├── repository/         # 리포지토리
│   │   │   ├── security/           # 보안
│   │   │   ├── service/            # 서비스
│   │   │   └── util/               # 유틸리티
│   │   └── resources/
│   │       ├── static/             # 정적 리소스
│   │       ├── templates/          # Thymeleaf 템플릿
│   │       └── application.yml     # 설정 파일
│   └── test/                       # 테스트
└── build.gradle                    # Gradle 빌드 설정
```

## 🔧 설정 및 실행

### 필수 요구사항

- Java 17+
- PostgreSQL 15+
- Redis 6+
- Gradle 7.6+

### 데이터베이스 설정

1. PostgreSQL 데이터베이스 생성:
```sql
CREATE DATABASE familyhub;
CREATE USER familyhub_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE familyhub TO familyhub_user;
```

2. 스키마 적용:
```bash
psql -U familyhub_user -d familyhub -f docs/database-schema.sql
```

### 애플리케이션 설정

`src/main/resources/application.yml` 파일에서 다음 설정을 환경에 맞게 수정하세요:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/familyhub
    username: familyhub_user
    password: your_password_here

  data:
    redis:
      host: localhost
      port: 6379

app:
  jwt:
    secret: your-secret-key-change-this-in-production
```

### 실행

#### 개발 환경
```bash
./gradlew bootRun --args='--spring.profiles.active=dev'
```

#### 프로덕션 환경
```bash
./gradlew build
java -jar build/libs/familyhub-0.0.1-SNAPSHOT.jar --spring.profiles.active=prod
```

애플리케이션은 기본적으로 `http://localhost:8080`에서 실행됩니다.

## 📚 API 문서

API 상세 스펙은 `docs/api-specification.md` 파일을 참조하세요.

### 주요 엔드포인트

- `POST /api/auth/signup` - 회원가입
- `POST /api/auth/login` - 로그인
- `GET /api/groups` - 그룹 목록 조회
- `GET /api/groups/{id}/posts` - 게시글 목록 조회
- `POST /api/groups/{id}/posts` - 게시글 작성
- `GET /api/groups/{id}/ledger/transactions` - 가계부 거래 내역
- `GET /api/groups/{id}/events` - 일정 조회

## 🧪 테스트

```bash
# 전체 테스트 실행
./gradlew test

# 특정 테스트 실행
./gradlew test --tests UserServiceTest
```

## 📦 빌드

```bash
# JAR 파일 생성
./gradlew bootJar

# 빌드 및 테스트
./gradlew build
```

## 🔐 보안

- JWT 기반 인증/인가
- BCrypt 비밀번호 암호화
- CSRF 보호
- XSS 방지
- SQL Injection 방지
- 파일 업로드 검증

## 📝 개발 가이드

### 코드 스타일

- Java: Google Java Style Guide
- SQL: 대문자 키워드, 소문자 식별자
- 들여쓰기: 스페이스 4칸

### Git 브랜치 전략

- `main`: 프로덕션 브랜치
- `develop`: 개발 브랜치
- `feature/*`: 기능 개발 브랜치
- `hotfix/*`: 긴급 수정 브랜치

### 커밋 메시지 규칙

```
feat: 새로운 기능 추가
fix: 버그 수정
docs: 문서 수정
style: 코드 포맷팅
refactor: 코드 리팩토링
test: 테스트 코드
chore: 빌드/설정 변경
```

## 🌟 MVP 범위

### Phase 1 (현재)
- ✅ 인증/회원가입
- ✅ 그룹 관리
- ✅ 기본 피드 (구조만)
- ✅ 기본 가계부 (구조만)
- ✅ 기본 일정 (구조만)
- ✅ 기본 투자 (구조만)

### Phase 2 (계획)
- 피드 기능 완성 (사진 업로드, 댓글, 리액션)
- 가계부 통계/차트
- 일정 RSVP 및 알림
- 투자 자산 요약
- 알림 시스템

### Phase 3 (계획)
- 앨범 기능
- 영수증 OCR
- 자산 가격 자동 갱신
- PWA 지원
- 모바일 최적화

## 📄 라이선스

이 프로젝트는 MIT 라이선스를 따릅니다.

## 👥 기여자

- FamilyHub Team

## 📞 문의

프로젝트 관련 문의사항이 있으시면 이슈를 등록해주세요.

---

Made with ❤️ by FamilyHub Team
