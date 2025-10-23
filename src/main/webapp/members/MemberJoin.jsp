
<%@ page language="java" contentType="text/html; charset=UTF-8" isELIgnored="false"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>회원가입 - KREAM</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="<c:url value="/css/memberjoin.css"/>">
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@300;400;500;700&display=swap" rel="stylesheet">
</head>
<body>
<jsp:include page="../template/header.jsp" /> <%-- header --%>
<div class="container">
    <div class="join-form">
        <div class="logo-section">
            <h1 class="logo">크앙</h1>
            <c:choose>
                <c:when test="${sessionScope.join_type eq 'kakao'}">
                <p class="subtitle">카카오 계정으로 가입 중입니다.</p>
                </c:when>
                <c:when test="${sessionScope.join_type eq 'naver'}">
                    <p class="subtitle">네이버 계정으로 가입 중입니다.</p>
                </c:when>
                <c:otherwise>
                    <p class="subtitle">회원가입</p>
                </c:otherwise>
            </c:choose>
        </div>
        <form action="/Controller?type=memberjoin" method="post" class="join-form-content">
            <c:choose>
            <c:when test="${sessionScope.join_type eq 'kakao'}">
                <input type="hidden" name="join_type" value="kakao">
                <input type="hidden" name="sns_id" value="${sessionScope.sns_id}">
            </c:when>
            <c:when test="${sessionScope.join_type eq 'naver'}">
                <input type="hidden" name="join_type" value="naver">
                <input type="hidden" name="sns_id" value="${sessionScope.sns_id}">
            </c:when>
                <c:otherwise>
                <input type="hidden" name="join_type" value="local">
            </c:otherwise>
            </c:choose>
            <div class="form-group">
                <label for="mb_name">이름</label>
                <input type="text" id="mb_name" name="mb_name" required placeholder="이름을 입력해주세요">
            </div>

            <div class="form-group">
                <label for="id">아이디</label>
                <div class="input-with-button">
                    <input type="text" id="mb_id" name="mb_id" required placeholder="아이디를 입력해주세요">
                    <button type="button" id="check-btn" class="check-btn" name="check-btn">중복확인</button>
                </div>
                <span id="check-result" style="font-size: 0.9em; margin-top: 5px;"></span>
            </div>

            <div class="form-group">
                <label for="mb_pwd">비밀번호</label>
                <input type="password" id="mb_pwd" name="mb_pwd" required placeholder="비밀번호를 입력해주세요">
            </div>

            <div class="form-group">
                <label for="mb_check_pwd">비밀번호 재입력</label>
                <input type="password" id="mb_check_pwd" name="mb_check_pwd" required placeholder="비밀번호를 한 번 더 입력해주세요">
                <span id="pwd-match-msg" style="font-size: 0.9em;"></span>
            </div>

            <div class="form-group">
                <label>성별</label>
                <div class="radio-group">
                    <label class="radio-label">
                        <input type="radio" name="mb_gender" value="M" required>
                        <span class="radio-custom"></span>
                        남자
                    </label>
                    <label class="radio-label">
                        <input type="radio" name="mb_gender" value="F">
                        <span class="radio-custom"></span>
                        여자
                    </label>
                </div>
            </div>

            <div class="form-group">
                <label for="mb_email">이메일</label>
                <input type="email" id="mb_email" name="mb_email" required placeholder="이메일을 입력해주세요">
            </div>

            <div class="form-group">
                <label for="mb_phone">전화번호</label>
                <input type="text" id="mb_phone" name="mb_phone" required placeholder="전화번호를 입력해주세요">
            </div>

            <div class="form-group">
                <label for="birth">생년월일</label>
                <input type="date" id="mb_birth" name="mb_birth" required>
            </div>

            <div class="form-group">
                <label for="ar_addr1">주소</label>
                <div class="input-with-button">
                    <input type="text" id="ar_addr1" name="ar_addr1" required placeholder="주소를 입력해주세요">
                    <button type="button" class="findAddress" onclick="findAddress()">우편번호찾기</button>
                </div>
            </div>

            <div class="form-group">
                <label for="ar_addr2">상세주소</label>
                <input type="text" id="ar_addr2" name="ar_addr2" required placeholder="상세주소를 입력해주세요">
            </div>

            <div class="form-group">
                <label for="ar_zip_code">우편번호</label>
                <input type="text" id="ar_zip_code" name="ar_zip_code" required placeholder="우편번호를 입력해주세요">
            </div>

            <div class="form-group">
                <button type="submit" class="submit-btn" name="memberjoin">회원가입</button>
            </div>
        </form>

        <div class="login-link">
            <p>이미 계정이 있으신가요? <a href="<c:url value='/Login/Login.jsp'/>">로그인</a></p>
        </div>
    </div>
</div>
<jsp:include page="../template/footer.jsp" /> <%-- footer --%>
<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="//t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
<script src="../js/member_join.js"></script>
</body>
</html>