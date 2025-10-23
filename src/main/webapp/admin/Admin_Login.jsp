<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
  response.addHeader("Cache-Control", "post-check=0, pre-check=0");
  response.setHeader("Pragma", "no-cache");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>관리자 로그인</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/css/admin_login.css">
  <style>
    .error-box {
      margin: 0 0 12px; padding: 10px 12px;
      border: 1px solid #f5c2c7; background: #f8d7da; color: #842029;
      border-radius: 6px; font-size: 14px;
    }
    .hidden { display: none; }
  </style>
</head>
<body>
<form action="Controller?type=adminLogin" method="post">
  <div class="login-group">
    <h2>관리자 로그인</h2>
    <p>관리자모드 아이디로 로그인하세요.</p>


<%--   실패시만 보여주기--%>
    <c:set var="showError" value="${not empty error}" />
    <div class="error-box ${showError ? '' : 'hidden'}">
      ${error}
    </div>

    <input type="text" name="adminId" placeholder="관리자 ID"
           value="${param.adminId}">
    <input type="password" name="adminPw" placeholder="비밀번호">
    <button type="submit" class="btn-login">로그인</button>
  </div>
</form>

<script>
  // 사용자가 입력을 시작하면 에러 박스는 즉시 숨김(UX)
  window.addEventListener('DOMContentLoaded', function(){
    const box = document.querySelector('.error-box');
    if (!box) return;
    const id = document.querySelector('input[name="adminId"]');
    const pw = document.querySelector('input[name="adminPw"]');
    const hide = () => box.classList.add('hidden');
    [id, pw].forEach(el => el && el.addEventListener('input', hide));

    // 뒤로가기 복원 시에도 숨김
    window.addEventListener('pageshow', (e) => { if (e.persisted) hide(); });
  });
</script>
</body>
</html>
