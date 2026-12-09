# 크앙 (Kuang)

> 쇼핑몰 웹 플랫폼 — 쌍용교육센터 2차 팀 프로젝트  
> 개발 기간: `2025.07.16 ~ 2025.08.13` | 팀 구성: 5인 (개발 리드, 기여도 32% · 코드라인 기준)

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

- **개발 리드 & MVC 아키텍처 설계**: 5인 팀 개발 리드, `Controller` - `Action` 인터페이스 - `DAO` - `VO` 계층 분리 구조 설계 및 핵심 도메인(상품·주문·결제·장바구니) 구현
- **인증·보안 강화**: `BCrypt` 비밀번호 해싱 적용 및 로그인 시 세션 재생성을 통한 **세션 고정화(Session Fixation) 방지** 로직 구현
- **DB 성능 최적화**: DB 인덱싱 및 커넥션풀 관리를 통해 Admin 로그인 시 핵심 DB 호출 3건의 로딩 시간을 각각 **64%, 90%, 38% 단축**

---

## 핵심 트러블슈팅 및 개선 성과

### 1. Admin 로그인 핵심 DB 호출 성능 개선 (**64% / 90% / 38% 단축**)
- **문제**: 관리자 로그인 및 대시보드 초기화 시 발생하는 핵심 DB 조회 3건에서 응답 지연이 발생했습니다.
- **해결**: 조회 조건 컬럼에 대한 **DB 인덱싱**과 **커넥션풀 설정 최적화**를 적용해, 3건의 핵심 DB 호출 로딩 시간을 각각 **64%, 90%, 38%** 단축했습니다.

### 2. 순수 Servlet/JSP 환경에서의 MVC 구조화 및 보안 강화
- **문제**: 기능 확장 시 Servlet과 비즈니스 로직이 혼재되어 유지보수가 어려워지고, 평문/단순 세션 처리로 인한 보안 취약점 우려가 있었습니다.
- **해결**: `Front Controller` + `Action` 패턴으로 요청 처리 흐름을 일관화하고, `BCrypt` 비밀번호 암호화와 세션 고정화 방지 로직을 적용해 인증 보안을 강화했습니다.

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
2. `src/main/resources/mybatis-config.xml` 파일에 데이터베이스 연결 정보를 설정합니다.
3. Maven으로 WAR 파일을 빌드합니다.
   ```bash
   mvn clean package
   ```
4. 생성된 `ShoppingMall.war` 파일을 Apache Tomcat 등 WAS에 배포하여 실행합니다.
