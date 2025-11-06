# API 엔드포인트 및 DTO 스펙

## 공통 응답 형식

### 성공 응답
```json
{
  "success": true,
  "data": { ... },
  "message": "Success"
}
```

### 에러 응답
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Error message",
    "fields": {
      "fieldName": "Field error message"
    }
  }
}
```

### 페이징 응답
```json
{
  "success": true,
  "data": {
    "items": [ ... ],
    "cursor": "next_cursor_value",
    "hasMore": true
  }
}
```

---

## 1. 인증 API

### 1.1 회원가입
**Endpoint:** `POST /api/auth/signup`

**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123!",
  "name": "홍길동",
  "passwordConfirm": "password123!"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "userId": 1,
    "email": "user@example.com",
    "name": "홍길동"
  }
}
```

### 1.2 로그인
**Endpoint:** `POST /api/auth/login`

**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123!"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "email": "user@example.com",
      "name": "홍길동",
      "avatarUrl": null
    }
  }
}
```

### 1.3 토큰 갱신
**Endpoint:** `POST /api/auth/refresh`

**Request:**
```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### 1.4 로그아웃
**Endpoint:** `POST /api/auth/logout`

**Request:** (Header에 Bearer Token 포함)

**Response:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

## 2. 그룹 관리 API

### 2.1 그룹 목록 조회
**Endpoint:** `GET /api/groups`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "우리 가족",
      "kind": "nuclear",
      "role": "owner",
      "memberCount": 4,
      "createdAt": "2025-01-01T00:00:00Z"
    },
    {
      "id": 2,
      "name": "처가",
      "kind": "wife_family",
      "role": "member",
      "memberCount": 6,
      "createdAt": "2025-01-01T00:00:00Z"
    }
  ]
}
```

### 2.2 그룹 생성
**Endpoint:** `POST /api/groups`

**Request:**
```json
{
  "name": "우리 가족",
  "kind": "nuclear",
  "description": "우리 가족 공간입니다"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "우리 가족",
    "kind": "nuclear",
    "description": "우리 가족 공간입니다",
    "ownerId": 1,
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 2.3 그룹 상세 조회
**Endpoint:** `GET /api/groups/{groupId}`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "우리 가족",
    "kind": "nuclear",
    "description": "우리 가족 공간입니다",
    "ownerId": 1,
    "memberCount": 4,
    "settings": {
      "allowComments": true,
      "allowFileDownload": true,
      "ledgerEditRestricted": false
    },
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 2.4 그룹 멤버 목록 조회
**Endpoint:** `GET /api/groups/{groupId}/members`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "userId": 1,
      "name": "홍길동",
      "email": "user@example.com",
      "role": "owner",
      "status": "active",
      "joinedAt": "2025-01-01T00:00:00Z"
    },
    {
      "userId": 2,
      "name": "김영희",
      "email": "user2@example.com",
      "role": "admin",
      "status": "active",
      "joinedAt": "2025-01-02T00:00:00Z"
    }
  ]
}
```

### 2.5 멤버 초대
**Endpoint:** `POST /api/groups/{groupId}/invite`

**Request:**
```json
{
  "email": "newuser@example.com",
  "role": "member",
  "message": "우리 가족 그룹에 초대합니다"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "inviteToken": "abc123def456",
    "expiresAt": "2025-01-08T00:00:00Z"
  }
}
```

### 2.6 멤버 역할 변경
**Endpoint:** `PATCH /api/groups/{groupId}/members/{userId}/role`

**Request:**
```json
{
  "role": "admin"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Role updated successfully"
}
```

---

## 3. 피드 API

### 3.1 게시글 목록 조회
**Endpoint:** `GET /api/groups/{groupId}/posts?cursor={cursor}&limit={limit}`

**Query Parameters:**
- `cursor` (optional): 페이징 커서
- `limit` (optional, default: 20): 페이지당 항목 수

**Response:**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "groupId": 1,
        "authorId": 1,
        "authorName": "홍길동",
        "authorAvatar": null,
        "content": "가족 여행 사진입니다",
        "mediaCount": 3,
        "media": [
          {
            "id": 1,
            "type": "image",
            "url": "/media/1/thumb.jpg",
            "originalUrl": "/media/1/original.jpg"
          }
        ],
        "tags": ["#여행", "#제주도"],
        "mentions": [],
        "visibility": "group",
        "commentsEnabled": true,
        "commentCount": 5,
        "reactionCount": 10,
        "createdAt": "2025-01-01T00:00:00Z",
        "updatedAt": "2025-01-01T00:00:00Z"
      }
    ],
    "cursor": "next_cursor",
    "hasMore": true
  }
}
```

### 3.2 게시글 작성
**Endpoint:** `POST /api/groups/{groupId}/posts`

**Request:**
```json
{
  "content": "가족 여행 사진입니다",
  "mediaIds": [1, 2, 3],
  "tags": ["#여행", "#제주도"],
  "mentions": [2, 3],
  "visibility": "group",
  "commentsEnabled": true,
  "location": "제주도"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "groupId": 1,
    "content": "가족 여행 사진입니다",
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 3.3 게시글 상세 조회
**Endpoint:** `GET /api/posts/{postId}`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "groupId": 1,
    "authorId": 1,
    "authorName": "홍길동",
    "content": "가족 여행 사진입니다",
    "media": [...],
    "tags": ["#여행"],
    "visibility": "group",
    "commentsEnabled": true,
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 3.4 댓글 목록 조회
**Endpoint:** `GET /api/posts/{postId}/comments`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "postId": 1,
      "authorId": 2,
      "authorName": "김영희",
      "content": "좋은 여행이었겠네요!",
      "parentId": null,
      "replies": [
        {
          "id": 2,
          "postId": 1,
          "authorId": 1,
          "authorName": "홍길동",
          "content": "네, 정말 좋았어요!",
          "parentId": 1,
          "createdAt": "2025-01-01T01:00:00Z"
        }
      ],
      "createdAt": "2025-01-01T00:30:00Z"
    }
  ]
}
```

### 3.5 댓글 작성
**Endpoint:** `POST /api/posts/{postId}/comments`

**Request:**
```json
{
  "content": "좋은 여행이었겠네요!",
  "parentId": null
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "postId": 1,
    "content": "좋은 여행이었겠네요!",
    "createdAt": "2025-01-01T00:30:00Z"
  }
}
```

### 3.6 리액션 추가/제거
**Endpoint:** `POST /api/posts/{postId}/reactions`

**Request:**
```json
{
  "emoji": "👍"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "postId": 1,
    "emoji": "👍",
    "count": 11
  }
}
```

---

## 4. 미디어 API

### 4.1 미디어 업로드
**Endpoint:** `POST /api/media/upload`

**Request:** (multipart/form-data)
- `file`: 업로드할 파일

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "type": "image",
    "url": "/media/1/thumb.jpg",
    "originalUrl": "/media/1/original.jpg",
    "size": 1024000,
    "mimeType": "image/jpeg"
  }
}
```

---

## 5. 앨범 API

### 5.1 앨범 목록 조회
**Endpoint:** `GET /api/groups/{groupId}/albums`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "groupId": 1,
      "title": "제주 여행",
      "coverImageUrl": "/media/1/thumb.jpg",
      "mediaCount": 25,
      "visibility": "group",
      "createdAt": "2025-01-01T00:00:00Z"
    }
  ]
}
```

### 5.2 앨범 생성
**Endpoint:** `POST /api/groups/{groupId}/albums`

**Request:**
```json
{
  "title": "제주 여행",
  "description": "2025년 1월 제주도 가족 여행",
  "visibility": "group"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "제주 여행",
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 5.3 앨범에 미디어 추가
**Endpoint:** `POST /api/albums/{albumId}/media`

**Request:**
```json
{
  "mediaIds": [1, 2, 3]
}
```

**Response:**
```json
{
  "success": true,
  "message": "Media added to album successfully"
}
```

---

## 6. 가계부 API

### 6.1 거래 내역 조회
**Endpoint:** `GET /api/groups/{groupId}/ledger/transactions?from={date}&to={date}&categoryId={id}`

**Query Parameters:**
- `from`: 시작 날짜 (YYYY-MM-DD)
- `to`: 종료 날짜 (YYYY-MM-DD)
- `categoryId` (optional): 카테고리 ID

**Response:**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "groupId": 1,
        "userId": 1,
        "userName": "홍길동",
        "date": "2025-01-15",
        "type": "expense",
        "amount": 50000,
        "categoryId": 1,
        "categoryName": "식비 > 외식",
        "tags": ["점심", "회식"],
        "memo": "팀 회식",
        "receiptUrl": null,
        "createdAt": "2025-01-15T12:00:00Z"
      }
    ],
    "summary": {
      "totalIncome": 5000000,
      "totalExpense": 3500000,
      "balance": 1500000
    }
  }
}
```

### 6.2 거래 입력
**Endpoint:** `POST /api/groups/{groupId}/ledger/transactions`

**Request:**
```json
{
  "date": "2025-01-15",
  "type": "expense",
  "amount": 50000,
  "categoryId": 1,
  "tags": ["점심", "회식"],
  "memo": "팀 회식",
  "receiptFileId": null
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "date": "2025-01-15",
    "amount": 50000,
    "createdAt": "2025-01-15T12:00:00Z"
  }
}
```

### 6.3 카테고리 목록 조회
**Endpoint:** `GET /api/groups/{groupId}/ledger/categories`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "groupId": 1,
      "name": "식비",
      "parentId": null,
      "type": "expense",
      "children": [
        {
          "id": 2,
          "name": "외식",
          "parentId": 1,
          "type": "expense"
        },
        {
          "id": 3,
          "name": "장보기",
          "parentId": 1,
          "type": "expense"
        }
      ]
    }
  ]
}
```

### 6.4 월간 리포트 조회
**Endpoint:** `GET /api/groups/{groupId}/ledger/reports/monthly?yyyymm={202501}`

**Response:**
```json
{
  "success": true,
  "data": {
    "month": "2025-01",
    "totalIncome": 5000000,
    "totalExpense": 3500000,
    "balance": 1500000,
    "categoryBreakdown": [
      {
        "categoryId": 1,
        "categoryName": "식비",
        "amount": 800000,
        "percentage": 22.86
      }
    ],
    "dailyTotals": [
      {
        "date": "2025-01-01",
        "income": 0,
        "expense": 120000
      }
    ],
    "userBreakdown": [
      {
        "userId": 1,
        "userName": "홍길동",
        "amount": 2000000,
        "percentage": 57.14
      }
    ]
  }
}
```

### 6.5 예산 설정
**Endpoint:** `POST /api/groups/{groupId}/ledger/budgets`

**Request:**
```json
{
  "month": "2025-01",
  "categoryId": 1,
  "amount": 1000000,
  "alertThreshold": 80
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "month": "2025-01",
    "categoryId": 1,
    "amount": 1000000,
    "alertThreshold": 80
  }
}
```

---

## 7. 일정 API

### 7.1 일정 조회
**Endpoint:** `GET /api/groups/{groupId}/events?from={date}&to={date}`

**Query Parameters:**
- `from`: 시작 날짜 (YYYY-MM-DD)
- `to`: 종료 날짜 (YYYY-MM-DD)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "groupId": 1,
      "authorId": 1,
      "authorName": "홍길동",
      "title": "가족 저녁 식사",
      "description": "외식하기로 했어요",
      "location": "이태원 맛집",
      "startTime": "2025-01-20T18:00:00Z",
      "endTime": "2025-01-20T20:00:00Z",
      "isAllDay": false,
      "recurrence": null,
      "visibility": "group",
      "attendees": [
        {
          "userId": 1,
          "userName": "홍길동",
          "status": "accepted"
        },
        {
          "userId": 2,
          "userName": "김영희",
          "status": "pending"
        }
      ],
      "createdAt": "2025-01-15T00:00:00Z"
    }
  ]
}
```

### 7.2 일정 등록
**Endpoint:** `POST /api/groups/{groupId}/events`

**Request:**
```json
{
  "title": "가족 저녁 식사",
  "description": "외식하기로 했어요",
  "location": "이태원 맛집",
  "startTime": "2025-01-20T18:00:00Z",
  "endTime": "2025-01-20T20:00:00Z",
  "isAllDay": false,
  "recurrence": null,
  "visibility": "group",
  "attendeeIds": [1, 2, 3]
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "가족 저녁 식사",
    "createdAt": "2025-01-15T00:00:00Z"
  }
}
```

### 7.3 RSVP 응답
**Endpoint:** `POST /api/events/{eventId}/rsvp`

**Request:**
```json
{
  "status": "accepted"
}
```

**Response:**
```json
{
  "success": true,
  "message": "RSVP updated successfully"
}
```

---

## 8. 투자/자산 API

### 8.1 자산 계정 목록 조회
**Endpoint:** `GET /api/me/assets/accounts`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "ownerId": 1,
      "type": "stock",
      "name": "삼성증권 계좌",
      "createdAt": "2025-01-01T00:00:00Z"
    }
  ]
}
```

### 8.2 보유 자산 조회
**Endpoint:** `GET /api/me/assets/holdings`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "accountId": 1,
      "symbol": "005930",
      "name": "삼성전자",
      "quantity": 10,
      "purchasePrice": 70000,
      "purchaseDate": "2024-12-01",
      "currentPrice": 75000,
      "totalValue": 750000,
      "profitLoss": 50000,
      "profitLossPercentage": 7.14
    }
  ]
}
```

### 8.3 자산 등록
**Endpoint:** `POST /api/me/assets/holdings`

**Request:**
```json
{
  "accountId": 1,
  "symbol": "005930",
  "name": "삼성전자",
  "quantity": 10,
  "purchasePrice": 70000,
  "purchaseDate": "2024-12-01",
  "memo": "장기 투자 목적"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "symbol": "005930",
    "quantity": 10,
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 8.4 자산 요약 조회
**Endpoint:** `GET /api/me/assets/summary`

**Response:**
```json
{
  "success": true,
  "data": {
    "totalValue": 50000000,
    "totalProfitLoss": 2500000,
    "totalProfitLossPercentage": 5.26,
    "assetAllocation": [
      {
        "type": "stock",
        "value": 30000000,
        "percentage": 60.0
      },
      {
        "type": "cash",
        "value": 10000000,
        "percentage": 20.0
      },
      {
        "type": "savings",
        "value": 10000000,
        "percentage": 20.0
      }
    ]
  }
}
```

---

## 9. 알림 API

### 9.1 알림 목록 조회
**Endpoint:** `GET /api/me/notifications?cursor={cursor}&limit={limit}`

**Response:**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "userId": 1,
        "type": "comment",
        "title": "새 댓글",
        "message": "홍길동님이 회원님의 게시글에 댓글을 남겼습니다",
        "payload": {
          "postId": 1,
          "commentId": 5
        },
        "isRead": false,
        "createdAt": "2025-01-15T12:00:00Z"
      }
    ],
    "cursor": "next_cursor",
    "hasMore": true,
    "unreadCount": 5
  }
}
```

### 9.2 알림 읽음 처리
**Endpoint:** `POST /api/me/notifications/{notificationId}/read`

**Response:**
```json
{
  "success": true,
  "message": "Notification marked as read"
}
```

### 9.3 모든 알림 읽음 처리
**Endpoint:** `POST /api/me/notifications/read-all`

**Response:**
```json
{
  "success": true,
  "message": "All notifications marked as read"
}
```

---

## 10. 사용자 API

### 10.1 프로필 조회
**Endpoint:** `GET /api/me/profile`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "email": "user@example.com",
    "name": "홍길동",
    "avatarUrl": "/media/avatar/1.jpg",
    "mfaEnabled": false,
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### 10.2 프로필 수정
**Endpoint:** `PATCH /api/me/profile`

**Request:**
```json
{
  "name": "홍길동",
  "avatarFileId": 123
}
```

**Response:**
```json
{
  "success": true,
  "message": "Profile updated successfully"
}
```

---

## DTO 클래스 목록

### 인증 관련
- `SignupRequest`
- `LoginRequest`
- `RefreshTokenRequest`
- `AuthResponse`

### 그룹 관련
- `GroupCreateRequest`
- `GroupResponse`
- `GroupListResponse`
- `MemberInviteRequest`
- `MemberRoleUpdateRequest`

### 피드 관련
- `PostCreateRequest`
- `PostResponse`
- `PostListResponse`
- `CommentCreateRequest`
- `CommentResponse`
- `ReactionRequest`

### 미디어 관련
- `MediaUploadResponse`

### 앨범 관련
- `AlbumCreateRequest`
- `AlbumResponse`
- `AlbumMediaAddRequest`

### 가계부 관련
- `TransactionCreateRequest`
- `TransactionResponse`
- `TransactionListResponse`
- `CategoryResponse`
- `MonthlyReportResponse`
- `BudgetCreateRequest`

### 일정 관련
- `EventCreateRequest`
- `EventResponse`
- `EventListResponse`
- `RsvpRequest`

### 투자/자산 관련
- `HoldingCreateRequest`
- `HoldingResponse`
- `AssetSummaryResponse`
- `AccountResponse`

### 알림 관련
- `NotificationResponse`
- `NotificationListResponse`

### 사용자 관련
- `ProfileResponse`
- `ProfileUpdateRequest`

---

## 에러 코드

| 코드 | 설명 |
|------|------|
| `AUTH_001` | 인증 실패 |
| `AUTH_002` | 토큰 만료 |
| `AUTH_003` | 권한 없음 |
| `VAL_001` | 유효성 검증 실패 |
| `GRP_001` | 그룹을 찾을 수 없음 |
| `GRP_002` | 그룹 멤버 아님 |
| `POST_001` | 게시글을 찾을 수 없음 |
| `FILE_001` | 파일 업로드 실패 |
| `FILE_002` | 파일 크기 초과 |
| `LEDGER_001` | 거래 내역을 찾을 수 없음 |
| `EVENT_001` | 일정을 찾을 수 없음 |
