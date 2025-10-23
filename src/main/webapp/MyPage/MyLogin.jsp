<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>마이페이지 -> 로그인 정보</title>
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.14.1/themes/base/jquery-ui.css">
    <link rel="stylesheet" href="../css/MyPage/MyProfile.css">
</head>

<jsp:include page="/template/header.jsp"/>
<body>
<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>
    <div class="main" id="info">
        <section class="info-section">
            <h1>로그인 정보</h1>
            <h3>내 계정</h3>

            <div class="info-row">
                <div class="info-label">아이디</div>
                <div id="info-block">
                    <input type="text" value="${user_information.mb_id}" readonly>
                </div>
            </div>

            <div class="info-row" id="mail_row">
                <div class="info-label">이메일 주소</div>
                <div id="info-block">
                    <input type="text" value="${user_information.mb_email}" readonly>
                    <button class="edit-btn" id="edit_email_btn" onclick="edit_email()">변경</button>
                </div>
            </div>

            <%--이메일 변경 버튼 클릭 시 새로운 수정용 div--%>
            <form action="Controller" method="post">
                <div class="hide" id="edit_mail_row" style="display: none;">
                    <input type="hidden" name="type" value="MyPageEdit">
                    <input type="hidden" name="update_type" value="1">
                    <input type="hidden" id="mb_idx" name="mb_idx" value="${user_information.mb_idx}">

                    <div class="info-label">이메일 수정</div><br>

                    새 이메일 주소<br>
                    <div id="info-block">
                        <input type="text" id="new_mail" name="new_mail" placeholder="수정할 이메일 입력" style="width: 300px">
                        <button type="button" class="edit-btn" onclick="send_mail()" style="width: 130px">인증 메일 발송</button><br/>
                    </div>
                    <hr style="border: none; border-bottom: 1px solid #ccc; margin-top: 10px"><br>
                    인증 코드<br>
                    <div id="info-block">
                        <input type="text" id="code" name="code" placeholder="인증 코드 입력" style="width: 300px">
                        <button type="button" id="check_btn" class="edit-btn" onclick="check_code()" style="width: 130px" disabled>인증 확인</button><br>
                    </div>
                    <hr style="border: none; border-bottom: 1px solid #ccc; margin-top: 10px"><br>

                    <div class="edit_btn">
                        <br>
                        <button type="button" id="save_mail_btn" class="edit-btn" onclick="save_mail()" disabled>저장</button>
                        <button type="button" class="edit-btn" onclick="cancel()">취소</button>
                    </div>
                </div>
            </form>

            <%-- 비밀번호 변경 (보기만, 기능 제거) --%>
            <div class="info-row" id="pwd_row">
                <div class="info-label">비밀번호</div>
                <div id="info-block">
                    <input type="password" id="password" value="••••" readonly>
                    <button class="edit-btn" id="edit_pwd_btn" onclick="edit_pwd()">변경</button>
                </div>
            </div>
        </section>

        <section class="info-section">
            <h3>개인 정보</h3>
            <div class="info-row">
                <div class="info-label">휴대폰 번호</div>
                <div id="info-block">
                    <input type="text" value="${fn:substring(user_information.mb_phone, 0, 3)}-${fn:substring(user_information.mb_phone, 3, 7)}-${fn:substring(user_information.mb_phone, 7, 11)}" readonly>
                    <!-- 휴대폰번호 변경 버튼 제거 -->
                </div>
            </div>

            <br><br><br>
            <form action="Controller" method="post">
                <input type="hidden" name="type" value="withdraw">
                <input type="hidden" value="${user_information.mb_idx}" name="mb_idx"/>
                <p style="text-decoration: underline;"><span id="withdraw_btn" onclick="withdraw()">회원 탈퇴</span></p>
            </form>
            <br>
        </section>
    </div>
</div>

<jsp:include page="/template/footer.jsp" />
</body>

<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="https://code.jquery.com/ui/1.14.1/jquery-ui.js"></script><!--jQueryUI-->
<script src="../js/MyPage_my_login.js"></script>
</html>
