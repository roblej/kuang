<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>비밀번호 재설정 링크가 유효하지 않습니다</title>
  <style>
    .wrap{max-width:560px;margin:60px auto;padding:28px;border:1px solid #eee;border-radius:12px}
    h1{font-size:22px;margin:0 0 12px}
    .reason{color:#d33;margin:8px 0 18px}
    .btn{display:inline-block;padding:10px 16px;border-radius:8px;background:#111;color:#fff;text-decoration:none}
  </style>
</head>
<body>
<jsp:include page="../template/header.jsp"/>

<div class="wrap">
  <h1>링크를 사용할 수 없습니다</h1>
  <div class="reason">
    <c:choose>
      <c:when test="${reason == 'expired'}">링크가 만료되었습니다. 새로 발급받아 주세요.</c:when>
      <c:when test="${reason == 'used'}">이미 사용된 링크입니다. 새 링크를 발급받아 주세요.</c:when>
      <c:otherwise>유효하지 않은 링크입니다. 다시 시도해 주세요.</c:otherwise>
    </c:choose>
  </div>
  <a class="btn" href="<c:url value='/Controller?type=findAccount&amp;op=requestPwReset'/>">재설정 링크 다시 받기</a>
</div>

<jsp:include page="../template/footer.jsp"/>
</body>
</html>