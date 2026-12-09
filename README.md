# 크앙 (Kuang)

> 쇼핑몰 웹 플랫폼 — 쌍용교육센터 2차 팀 프로젝트  
> 개발 기간: `2025.07.16 ~ 2025.08.13` | 팀 구성: 5인 (개발 리드 · 풀스택 개발)

**크앙(Kuang)**은 Java Servlet/JSP와 MyBatis, MySQL을 기반으로 구축한 MVC 패턴 기반 전자상거래 웹 플랫폼입니다.  
상품·재고·장바구니·주문·결제·쿠폰·관리자 운영 기능을 프레임워크 없이 순수 Servlet/JSP 아키텍처로 설계하고 구현했습니다.

---

## 시스템 설계 & ERD

### Controller-Action MVC 아키텍처
![MVC 클래스 다이어그램](docs/images/mvc-architecture.png)

### 데이터베이스 ERD
![데이터베이스 ERD](docs/images/erd.png)

---

## 담당 역할 (My Role)

- **개발 리드 & MVC 아키텍처 설계**: 5인 팀 개발 리드, Servlet Front Controller에서 요청 유형별 `Action`을 실행하고 데이터 접근은 MyBatis `DAO`와 매퍼로 분리하는 계층 구조 설계 및 핵심 도메인(상품·주문·결제·장바구니) 구현
- **인증·보안 강화**: 일반 회원 가입·비밀번호 재설정에 `BCrypt` 해싱 적용 및 로그인 해시 검증, 일반 회원 비밀번호 로그인과 관리자 로그인 성공 시 기존 세션 폐기 후 새 세션 발급(세션 고정화 방지) 구현
- **DB 커넥션풀 및 대시보드 초기화**: MyBatis 내장 커넥션풀(`POOLED`, 최대 활성 30 · 최대 유휴 10, `SELECT 1` 연결 검사) 설정 및 관리자 로그인 후 전체 회원 수·최근 가입 회원 수·매출 집계 조회 구현

---

## 핵심 기술 구현

### 1. Servlet Front Controller–Action MVC 구조화
- `/Controller` 서블릿이 `action.properties`를 로드해 요청 유형별 `Action`을 실행하고 JSP로 포워드/리다이렉트하며, 데이터 접근은 MyBatis `DAO`와 XML 매퍼로 분리해 프레임워크 없는 Servlet/JSP 환경에서도 유지보수성을 확보했습니다.

### 2. 인증 보안 강화 (`BCrypt` & 세션 고정화 방지)
- 일반 회원 가입 및 비밀번호 재설정 시 `BCrypt` 해싱을 적용해 비밀번호를 안전하게 저장하고 로그인 시 해시를 검증합니다.
- 일반 회원 비밀번호 로그인과 관리자 로그인 성공 시 기존 세션을 무효화(`invalidate`)하고 새 세션을 발급해 세션 고정화(Session Fixation) 공격을 방어했습니다.

### 3. MyBatis 커넥션풀 및 요청 처리 시간 측정
- MyBatis 내장 커넥션풀(`POOLED`)에 최대 활성 연결 30개, 최대 유휴 연결 10개, `SELECT 1` 연결 검사 설정을 적용했습니다.
- 인증·대시보드 관련 요청 3종(`admin`, `sellerDashboard`, `adminLogin`)의 Controller 처리 시간을 전후 로그로 비교했습니다:

```text
# 개선 전
[Controller] 요청 처리 완료: admin           (소요 시간: 22ms)
[Controller] 요청 처리 완료: sellerDashboard (소요 시간: 80ms)
[Controller] 요청 처리 완료: adminLogin      (소요 시간: 5035ms)

# 개선 후
[Controller] 요청 처리 완료: admin           (소요 시간: 2ms)     # 약 91% 단축
[Controller] 요청 처리 완료: sellerDashboard (소요 시간: 8ms)     # 약 90% 단축
[Controller] 요청 처리 완료: adminLogin      (소요 시간: 3134ms)  # 약 38% 단축
```

---

## 주요 기능

- **상품 및 재고 관리**: 카테고리별 상품 조회, 사이즈/색상별 재고 관리, 위시리스트, 인기/최근 검색어
- **주문 및 장바구니**: 장바구니 담기·수량 변경, 주문 생성/조회/배송 상태 관리
- **회원 및 인증**: 회원가입(이메일 인증), 로그인(`BCrypt`·세션 고정화 방지), 비밀번호 재설정 토큰, 회원 등급·제재 관리
- **쿠폰 시스템**: 쿠폰 정책 관리 및 `Quartz` 스케줄러 기반 자동 쿠폰 발급
- **커뮤니티 및 관리자**: 상품 리뷰/Q&A, 공지사항·FAQ, 판매자/관리자 대시보드

---

## 기술 스택

| 영역 | 기술 |
| --- | --- |
| **Backend** | Java, Servlet, JSP, MyBatis, Quartz Scheduler |
| **Database** | MySQL (`mysql-connector-j`) |
| **Security & Auth** | BCrypt, Session Fixation Protection, Jakarta Mail |
| **Build & WAS** | Maven, Apache Tomcat |
| **Libraries** | JSTL, Jackson Databind, COS (파일 업로드) |

---

## 프로젝트 구조

```text
kuang/
├── docs/images/                # MVC 클래스 다이어그램, ERD
├── pom.xml                     # Maven 프로젝트 설정
└── src/main/
    ├── java/                   # Controller, Action, DAO, VO, Quartz Job
    ├── resources/              # MyBatis 설정 및 Mapper XML
    └── webapp/                 # JSP 뷰, CSS, JS 리소스
```

---

## 빌드 및 실행 방법

1. MySQL 데이터베이스에 테이블을 생성합니다.
2. `src/main/resources/mybatis/config/conf.xml` 파일에 데이터베이스 연결 정보를 설정합니다.
3. Maven으로 WAR 파일을 빌드합니다.
   ```bash
   mvn clean package
   ```
4. 생성된 `ShoppingMall.war` 파일을 Apache Tomcat 등 WAS에 배포하여 실행합니다.
