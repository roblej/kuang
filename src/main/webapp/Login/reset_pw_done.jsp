<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!doctype html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>비밀번호 변경 완료</title>
    <style>
        .wrap {max-width:520px;margin:60px auto;padding:24px;border:1px solid #eee;border-radius:12px;text-align:center}
        .title {font-size:22px;font-weight:800;margin-bottom:12px}
        .msg {color:#333;margin:8px 0 18px}
        .btn {display:inline-block;padding:10px 16px;background:#111;color:#fff;border-radius:8px;text-decoration:none}
    </style>
</head>
<body>
<jsp:include page="../template/header.jsp"/>
<div class="wrap">
    <div class="title">비밀번호가 변경되었습니다</div>
    <div class="msg">새 비밀번호로 다시 로그인해 주세요.</div>
    <a class="btn" href="<%= request.getContextPath() %>/Controller?type=goLogin">로그인 하러가기</a>
</div>
<jsp:include page="../template/footer.jsp"/>
</body>
</html>