<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>회원 탈퇴 안내</title>

    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
    <style>
        .withdraw-container {
            margin: auto;
            padding: 30px;
            display: flex;
        }
        h3 {
            font-size: 16px;
            margin-top: 25px;
        }
        label {
            display: block;
            margin: 15px 0;
        }
        .sub-info {
            font-size: 14px;
            color: #555;
            margin-left: 20px;
        }
        .action-buttons {
            text-align: center;
            margin-top: 30px;
        }
        button {
            padding: 10px 20px;
            margin: 0 10px;
            font-size: 14px;
            cursor: pointer;
        }
        .btn-withdraw {
            background-color: black;
            color: white;
            border: none;
        }
        .btn-cancel {
            background-color: #f0f0f0;
            border: 1px solid #ccc;
        }
        .container{
            margin: auto;
        }
    </style>
</head>
<body>
<%
    String mb_idx = request.getParameter("mb_idx");
%>
<jsp:include page="/template/header.jsp"/>
<div class="withdraw-container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <h2>회원 탈퇴</h2>

        <div class="container">

            <form action="${pageContext.request.contextPath}/Controller" method="post">
                <label>
                    <input type="checkbox" required>
                    <strong>크앙을 탈퇴하면 회원 정보 및 서비스 이용 기록이 삭제됩니다.</strong>
                </label>
                <div class="sub-info">
                    - 내 프로필, 거래내역(구매/판매), 관심상품, 보유상품, STYLE 게시물(글/댓글), 미사용 보유 포인트 등 사용자의 모든 정보가 사라지며 재가입 하더라도 복구가
                    불가능합니다.<br>
                    - 탈퇴 14일 이내 재가입할 수 없으며, 탈퇴 후 동일 이메일로 재가입이 어렵습니다.
                </div>

                <h3>관련 법령 및 내부 기준에 따라 별도 보관되는 경우에는 일부 정보가 보관될 수 있습니다.</h3>
                <label>
                    <input type="checkbox" required>
                    1. 전자상거래 등 소비자 보호에 관한 법률
                </label>
                <div class="sub-info">
                    - 계약 또는 청약철회 등에 관한 기록: 5년 보관<br>
                    - 대금결제 및 재화 등의 공급에 관한 기록: 5년 보관<br>
                    - 소비자 불만 또는 분쟁처리에 관한 기록: 3년 보관
                </div>

                <label>
                    <input type="checkbox" required>
                    2. 통신비밀보호법
                </label>
                <div class="sub-info">
                    - 접속 로그 기록: 3개월 보관
                </div>

                <label>
                    <input type="checkbox" required>
                    3. 내부 기준에 따라 별도 보관
                </label>
                <div class="sub-info">
                    - 부정이용 방지를 위해 이름, 이메일(로그인 ID), 휴대전화번호, CI/DI: 3년 보관
                </div>

                <h3>크앙 탈퇴가 제한된 경우에는 아래 내용을 참고하시기 바랍니다.</h3>
                <div class="sub-info">
                    - 진행 중인 거래(판매/구매)가 있을 경우: 해당 거래 종료 후 탈퇴 가능<br>
                    - 진행 중인 입찰(판매/구매)가 있을 경우: 해당 입찰 취소 후 탈퇴 가능<br>
                    - 미납 수수료(발송 반송비/페널티)가 있을 경우: 해당 결제 완료 후 탈퇴 가능<br>
                    - 이용 정지 상태일 경우: 이용 정지 해제 후 탈퇴 가능
                </div>
                <label>
                    <input type="checkbox" required>
                    회원탈퇴 안내를 모두 확인하였으며 탈퇴에 동의합니다.
                </label>
                <div class="action-buttons">
                    <input type="hidden" name="type" value="WithDraw">
                    <input type="hidden" name="mb_idx" value="<%=mb_idx%>">
                    <button type="submit" class="btn-withdraw">탈퇴하기</button>
                    <button type="button" class="btn-cancel" onclick="history.back();">취소하기</button>
                </div>
            </form>
        </div>
    </div>
</div>
<jsp:include page="/template/footer.jsp"/>
</body>
<script>
    function withdraw(frm) {
        frm.submit();
    }
</script>
</html>
