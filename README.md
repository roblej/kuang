# Shop

## 프로젝트 소개

Java Servlet/JSP와 Maven을 기반으로 구축된 웹 쇼핑몰 애플리케이션입니다. MyBatis를 사용하여 MySQL 데이터베이스와 연동하고, Quartz 스케줄러를 통해 쿠폰 발급과 같은 배치 작업을 처리합니다.

## 주요 기능

- **상품 관리**: 상품 등록, 수정, 삭제, 조회
- **주문 관리**: 주문 생성, 조회, 상태 변경
- **장바구니**: 장바구니에 상품 추가, 삭제, 수량 변경
- **사용자 관리**: 회원가입, 로그인, 정보 수정
- **쿠폰 시스템**: Quartz 스케줄러를 이용한 자동 쿠폰 발급 및 관리
- **이메일 인증**: JavaMail API를 사용한 회원가입 이메일 인증

## 사용 기술

- **백엔드**: Java, Servlet, JSP
- **데이터베이스**: MySQL
- **ORM/Data Mapper**: MyBatis
- **빌드 도구**: Maven
- **스케줄링**: Quartz Scheduler
- **라이브러리**:
    - `mysql-connector-j`: MySQL JDBC 드라이버
    - `json`: JSON 파싱
    - `jstl`: JSP Standard Tag Library
    - `cos`: 파일 업로드
    - `jakarta.mail`: 이메일 전송
    - `jackson-databind`: JSON 데이터 바인딩

## 빌드 및 실행 방법

1.  MySQL 데이터베이스에 필요한 테이블을 생성합니다.
2.  `src/main/resources/mybatis-config.xml` 파일에 데이터베이스 연결 정보를 설정합니다.
3.  Maven을 사용하여 프로젝트를 빌드하고 WAR 파일을 생성합니다.
    ```bash
    mvn clean package
    ```
4.  생성된 `ShoppingMall.war` 파일을 Tomcat 등 WAS(Web Application Server)에 배포하여 실행합니다.

## 파일 구조

- `pom.xml`: Maven 프로젝트 설정 파일
- `src/main/java/`: Java 소스 코드
- `src/main/webapp/`: 웹 리소스 (JSP, CSS, JS 등)
- `src/main/resources/`: 설정 파일 (MyBatis 설정 등)