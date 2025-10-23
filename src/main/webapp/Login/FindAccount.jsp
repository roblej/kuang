<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>ID·비밀번호 찾기</title>
  <link rel="stylesheet" href="<c:url value='/css/find_account.css'/>"/>
</head>
<body>
<jsp:include page="../template/header.jsp"/>

<div class="find-wrap">
  <h2>ID·비밀번호 찾기</h2>

  <!-- 서버가 세팅해주는 현재 탭: tab=id | pw -->
  <c:set var="curTab" value="${empty tab ? 'id' : tab}"/>

  <!-- 탭 -->
  <div class="tabs">
    <a class="tab ${curTab == 'id' ? 'active' : ''}" href="<c:url value='/Controller?type=findAccount'/>">아이디 찾기</a>
    <a class="tab ${curTab == 'pw' ? 'active' : ''}" href="<c:url value='/Controller?type=findAccount&amp;op=requestPwReset'/>">비밀번호 재설정</a>
  </div>

  <!-- 공통 메시지 -->
  <c:if test="${not empty msg}">
    <div class="msg">${msg}</div>
  </c:if>

  <!-- 아이디 찾기 -->
  <div class="panel ${curTab == 'id' ? 'active' : ''}" id="panel-id">
    <!-- 아이디 찾기 폼 -->
    <form id="findIdForm" class="find-form">
      <input name="mb_name"  placeholder="이름" required class="input">
      <input name="mb_email" placeholder="이메일" type="email" required class="input">
      <button type="submit" class="btn">아이디 찾기</button>
    </form>

    <ul id="findIdResult" class="find-id-list"></ul>


    <!-- 결과 -->
    <c:if test="${idTried}">
      <div class="find-id-list list">
        <h4>조회 결과</h4>
        <c:choose>
          <c:when test="${empty idResults}">
            <div>일치하는 계정을 찾지 못했습니다.</div>
          </c:when>
          <c:otherwise>
            <ul>
              <c:forEach var="mid" items="${idResults}">
                <li>${mid}</li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>
      </div>
    </c:if>
  </div>

  <!-- 비밀번호 재설정 -->
  <div class="panel ${curTab == 'pw' ? 'active' : ''}" id="panel-pw">
    <!-- 비밀번호 재설정: 1단계(이름/이메일 입력) -->
    <form id="pwStep1Form" class="find-form">
      <input name="mb_name"  placeholder="이름" required class="input">
      <input name="mb_email" placeholder="이메일" type="email" required class="input">
      <button type="submit" class="btn">재설정 메일 받기</button>
    </form>

    <div id="pwCandidatesWrap" style="display:none;" class="find-cands">
      <p>여러 계정이 있습니다. 재설정할 계정을 선택하세요.</p>
      <form id="pwStep2Form" class="find-form">
        <input type="hidden" name="mb_email">
        <div id="candidates" class="radio-list"></div>
        <button type="submit" class="btn">선택한 계정으로 메일 받기</button>
      </form>
    </div>

    <div id="pwMsg" class="msg"></div>

    <!-- 2단계: 같은 이메일에 여러 계정 → 라디오 선택 -->
    <c:if test="${not empty pwCandidates}">
      <form action="<c:url value='/Controller'/>" method="post" class="find-form">
        <input type="hidden" name="type" value="findAccount"/>
        <input type="hidden" name="op"   value="requestPwResetConfirm"/>
        <input type="hidden" name="mb_email" value="${mb_email}"/>

        <div class="radio-list">
          <h4>계정 선택</h4>
          <c:forEach var="m" items="${pwCandidates}">
            <label class="radio-item">
              <input type="radio" name="mb_idx" value="${m.mb_idx}" required/>
              <span>${m.mb_id}</span>
              <span class="muted">(${m.mb_name})</span>
            </label>
          </c:forEach>
        </div>

        <button class="btn" type="submit">선택한 계정으로 메일 받기</button>
        <div class="help">선택한 계정으로 재설정 메일을 발송합니다.</div>
      </form>
    </c:if>
  </div>
</div>
<jsp:include page="../template/footer.jsp"/>
<script src="<c:url value='/js/find_account.js'/>"></script>
</body>
</html>
