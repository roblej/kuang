<%--
    Login
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>KREAM - 로그인</title>
    <link rel="stylesheet" href="<c:url value="/css/style.css"/>">
    <link rel="stylesheet" href="<c:url value="/css/login.css"/>">
    <style>
        .login-msg { margin-top: 10px; text-align: center; }
        .alert-error.error-suspended { color: #e65100; } /* 주황: 정지 계정 */
        .alert-error.error-deleted { color: #6d4c41; }   /* 브라운: 탈퇴 계정 */
    </style>
</head>
<body>
<jsp:include page="../template/header.jsp" /> <%-- header --%>
<div class="content-wrapper"> <%-- 메인 콘텐츠를 감싸는 새로운 컨테이너 추가 --%>
    <div class="login-container">
        <div class="login-box ${not empty requestScope.loginError ? 'error shake' : ''}">
            <div class="logo">크앙</div>
            <div class="slogan">Dinosaurs are always with us</div>

            <!-- 로그인 제한 상태 코드에 따른 스타일 분기 (0=탈퇴, 2=정지) -->
            <c:set var="errClass" value="${requestScope.loginErrorCode == 2 ? 'error-suspended' : (requestScope.loginErrorCode == 0 ? 'error-deleted' : 'error-generic')}" />            <div class="login-msg" aria-live="polite" aria-atomic="true">
                <c:if test="${not empty requestScope.loginError}">
                    <div class="alert alert-error ${errClass}">${requestScope.loginError}</div>
                </c:if>
            </div>

            <form action="/Controller?type=login" method="post">
                <div class="input-group">
                    <!-- 입력했던 아이디 복원: requestScope.mb_id 우선, 없으면 param.mb_id -->
                    <c:set var="loginIdValue" value="${not empty requestScope.mb_id ? requestScope.mb_id : param.mb_id}" />
                    <input type="text" name="mb_id" placeholder="ID"
                           value="${fn:escapeXml(requestScope.mb_id)}" required>
                    <input type="password" name="mb_pwd" placeholder="PW" required>
                </div>
                <button type="submit" class="btn-login">로그인</button>
            </form>
            <div class="link-group">
                <span><a href="../members/MemberJoin.jsp">회원가입</a></span>
                <span><a href="<c:url value='/Controller?type=findAccount'/>">ID 비밀번호 찾기</a></span>
            </div>
            <div class="social-login">
                <!-- kakaologin button -->
                <a class="kakao-login" href="<c:url value="/Controller?type=kakaoLoginStart"/>">
                    <img src="../img/kakao_login_medium_narrow.png" alt="카카오 로그인 버튼">
                </a>
                <!-- naver login button -->
                <a class="naver-login"
                   href="https://nid.naver.com/oauth2.0/authorize?response_type=code&client_id=c76F09L7z0jF4SyPHYYP&redirect_uri=http://localhost:8080/Controller?type=naverLogin">
                    <img class="naver-login-btn" src="<c:url value='/img/naverlogin.png' />" alt="네이버 로그인 버튼">
                </a>
            </div>
        </div>
    </div>
</div> <%-- .content-wrapper 끝 --%>
<jsp:include page="../template/footer.jsp" /> <%-- header --%>
</body>
</html>
