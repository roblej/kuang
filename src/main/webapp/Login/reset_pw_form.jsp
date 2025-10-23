<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>비밀번호 재설정</title>
  <style>
    .wrap{max-width:560px;margin:60px auto;padding:28px;border:1px solid #eee;border-radius:12px}
    h1{font-size:22px;margin:0 0 16px}
    .row{display:flex;gap:8px;margin:10px 0}
    input[type=password]{flex:1;height:44px;padding:0 12px;border:1px solid #ddd;border-radius:8px}
    .btn{height:46px;padding:0 18px;border:0;border-radius:8px;background:#111;color:#fff;font-weight:700;cursor:pointer}
    .msg{color:#d33;margin-top:8px}
  </style>
</head>
<body>
<jsp:include page="../template/header.jsp"/>

<div class="wrap">
  <h1>비밀번호 재설정</h1>
  <form action="<c:url value='/Controller'/>" method="post" id="resetForm">
    <input type="hidden" name="type" value="resetPwSubmit"/>
    <input type="hidden" name="token" value="${token}"/>

    <div class="row">
      <input type="password" name="pw1" placeholder="새 비밀번호" required minlength="8" maxlength="64"/>
    </div>
    <div class="row">
      <input type="password" name="pw2" placeholder="새 비밀번호 확인" required minlength="8" maxlength="64"/>
    </div>

    <button class="btn" type="submit">비밀번호 변경</button>
    <div class="msg"><c:out value="${msg}"/></div>
  </form>
</div>

<script>
  // 간단한 클라이언트 검증
  document.getElementById('resetForm')?.addEventListener('submit', function(e){
    const pw1 = this.pw1.value.trim();
    const pw2 = this.pw2.value.trim();
    if(pw1 !== pw2){
      e.preventDefault();
      alert('비밀번호가 서로 일치하지 않습니다.');
    }
  });
</script>

<jsp:include page="../template/footer.jsp"/>
</body>
</html>