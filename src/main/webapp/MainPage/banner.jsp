<%--
  BANNER
--%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %> <%-- JSTL 코어 태그라이브러리 선언 --%>
<!DOCTYPE html>
<html lang="ko"> <%-- 문서 언어를 한국어로 지정 --%>
<head>
  <meta charset="UTF-8"> <%-- 문자 인코딩 설정 --%>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"> <%-- 반응형 웹을 위한 뷰포트 설정 --%>
  <title>크림 스타일 JS 배너</title> <%-- 페이지 제목 --%>
  <link rel="stylesheet" href="<c:url value="/css/banner.css"/>"> <%-- 배너 전용 CSS 연결 --%>
</head>
<body>
<div class="main-banner-section"> <%-- 배너 전체 영역 --%>
  <div class="main-banner-swiper" id="banner-swiper"> <%-- 배너 슬라이드 컨테이너 --%>
    <button class="swiper-button swiper-button-prev" id="banner-prev">&#10094;</button> <%-- 이전 버튼 --%>
    <div class="swiper-wrapper" id="banner-wrapper"> <%-- 슬라이드 래퍼 --%>
      <%-- JS로 슬라이드 생성, 예시로 JSTL 반복문 사용 --%>
      <c:forEach var="banner" items="${banners}"> <%-- banners는 예시 데이터 --%>
        <div class="swiper-slide">${banner.title}</div> <%-- 각 배너의 제목 출력 --%>
      </c:forEach>
    </div>
    <button class="swiper-button swiper-button-next" id="banner-next">&#10095;</button> <%-- 다음 버튼 --%>
    <div class="swiper-pagination" id="banner-pagination"></div> <%-- 페이지네이션 영역 --%>
  </div>
</div>
<script src="../js/banner.js"></script> <%-- 배너 동작을 위한 JS --%>
</body>
</html>