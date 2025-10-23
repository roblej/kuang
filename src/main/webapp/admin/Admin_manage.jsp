<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<script>
  // JS에서 contextPath를 바로 쓰려고 선언해 놓음
  var contextPath = '${pageContext.request.contextPath}';
</script>
<style>
  .board-table tbody tr:hover {
    background-color: #f5f5f5;
    cursor: pointer;
  }
  table tfoot ol.paging {
    list-style: none;
  }
  table tfoot ol.paging li {
    float: left;
    margin-right: 8px;
  }

  table tfoot ol.paging li a {
    display: block;
    padding: 3px 7px;
    border: 1px solid #00B3DC;
    color: #2f313e;
    font-weight: bold;
  }

  table tfoot ol.paging li a:hover {
    background: #00B3DC;
    color: white;
    font-weight: bold;
  }

  .disable {
    padding: 3px 7px;
    border: 1px solid silver;
    color: silver;
  }

  .now {
    padding: 3px 7px;
    border: 1px solid #ff4aa5;
    background: #ff4aa5;
    color: white;
    font-weight: bold;
  }

</style>
<!-- jQuery와 AJAX 스크립트 -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<%-- 검색 로직 유효성 검사 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/Admin_search.js"></script>
<%--비동기식 관리자 삭제 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/Admin_delete.js"></script>
<%--메모 눌렀을때 --%>
<script src="${pageContext.request.contextPath}/js/Admin_memo.js"></script>
<%--관리 눌렀을때--%>
<script src="${pageContext.request.contextPath}/js/Admin_edit.js"></script>
<%--모달창 css--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/addAdminModal.css">

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/Admin_manage.css">
<%--모달창 js불러옴--%>
<script src="${pageContext.request.contextPath}/js/Admin_modal.js"></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/Admin_manage.css">
<div class="Admin-main"> <!-- 전체를 감싸게 함 -->
  <div class="Admin-toolbar">
    <%--  AJAX말고 동기식으로함 --%>
    <form id="searchForm" method="GET" action="${pageContext.request.contextPath}/Controller">
      <input type="hidden" name="type" value="Adminmanage" />
      <select name="searchType">
        <option value="ad_id" ${param.searchType == 'ad_id' ? 'selected' : ''}>아이디</option>
        <option value="ad_rank" ${param.searchType == 'ad_rank' ? 'selected' : ''}>등급</option>
        <option value="ad_name" ${param.searchType == 'ad_name' ? 'selected' : ''}>이름</option>
        <option value="ad_brand_name" ${param.searchType == 'ad_brand_name' ? 'selected' : ''}>브랜드</option>
      </select>
      <input type="text" name="searchKeyword" value="${param.searchKeyword}" placeholder="검색어 입력..." />
      <button type="submit">검색</button>
    </form>



    <!-- 사용자 추가/삭제 버튼 -->
    <div class="Admin-actions">
      <button onclick="location.href='${pageContext.request.contextPath}/Controller?type=Adminmanage&page=1&searchType=&searchKeyword='">
        전체 보기
      </button>
      <button onclick="openAddAdminModal()">관리자 추가</button>
      <button id="AdminDelete">관리자 삭제</button>
    </div>

  </div>
  <div class="Admin-table-wrapper">
    <table class="Admin-table">
      <thead>
      <tr>
        <th>체크</th>
        <th>아이디</th>
        <th>이름</th>
        <th>등급</th>
        <th>브랜드</th>
        <th>메모</th>
        <th>관리</th>
      </tr>
      </thead>
      <tbody>
      <c:forEach var="vo" items="${Adminlist}">
        <tr class="Admin-row"
          <%--   미리 데이터 값 넣어놓음--%>
            data-idx="${vo.ad_idx}"
            data-id="${vo.ad_id}"
            data-pwd="${vo.ad_pwd}"
            data-rank="${vo.ad_rank}"
            data-name="${vo.ad_name}"
            data-brand_name="${vo.ad_brand_name}"
            data-status="${vo.ad_status}">
          <td><input type="checkbox" class="row-check" value="${vo.ad_idx}"/></td>
          <td>${vo.ad_id}</td>
          <td>${vo.ad_name}</td>
          <td>
            <c:choose>
              <c:when test="${vo.ad_rank == 0}">판매자</c:when>
              <c:when test="${vo.ad_rank == 1}">관리자</c:when>
              <c:otherwise>랭크 없음</c:otherwise>
            </c:choose>
          </td>
          <td>${vo.ad_brand_name}</td>
          <td><i class="memo-icon">✎</i></td>
          <td><button class="edit-btn">...</button></td>
        </tr>
      </c:forEach>
      </tbody>
    </table>
  </div>
</div>

<div class="pagination-wrapper">
  <div class="pagination-container">
    <%--미리 페이지 계산--%>
    <c:set var="pageCountRaw" value="${(totalCount + pageSize - 1) / pageSize}" />
    <c:set var="pageCount" value="${fn:substringBefore(pageCountRaw, '.')}" />
    <ul class="pagination">
      <c:if test="${page > 1}">
        <li>
          <a href="?type=Adminmanage&page=${page - 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
            &lt; 이전
          </a>
        </li>
      </c:if>

      <%--  페이지수 보여줌--%>
      <%-- 시작 페이지: 현재 페이지와 끝페이지 총 5페이지씩 보여지게함 --%>
      <c:set var="startPage" value="${page - 2 < 1 ? 1 : page - 2}" />
      <c:set var="endPage" value="${page + 2 > pageCount ? pageCount : page + 2}" />

      <%-- 페이징 바 5개씩 보여지게 --%>
      <c:forEach var="i" begin="${startPage}" end="${endPage}">
        <li class="${page == i ? 'active' : ''}">
          <a href="?type=Adminmanage&page=${i}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
              ${i}
          </a>
        </li>
      </c:forEach>

      <c:if test="${page < pageCount}">
        <li>
          <a href="?type=Adminmanage&page=${page + 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
            다음 &gt;
          </a>
        </li>
      </c:if>
    </ul>
    <%--페이지 이동 기능--%>
    <form class="goto-form" method="get" action="">
      <input type="hidden" name="type" value="Adminmanage" />
      <input type="hidden" name="searchType" value="${param.searchType}" />
      <input type="hidden" name="searchKeyword" value="${param.searchKeyword}" />

      <%--최대 페이지를 보여줌--%>
      <input type="number" name="page" min="1" max="${pageCount}" value="${page}" />
      <span>/ <fmt:formatNumber value="${pageCount}" type="number" maxFractionDigits="0" /></span>
      <button type="submit">이동</button>
    </form>

  </div>
</div>

<!-- 사용자 추가 모달 -->
<div id="addAdminModal" class="modal" style="display: none;">
  <form id="addAdminForm">
    이름: <input type="text" name="ad_name" id="ad_name"><br>
    아이디: <input type="text" name="ad_id" id="ad_id"><br>
    <span id="id-check-result" class="check-result"></span><br>
    비밀번호: <input type="password" name="ad_pwd" id="ad_pwd">
    브랜드: <input type="text" name="ad_brand_name" id="ad_brand_name"><br>
    등급: <select name="ad_rank" id="ad_rank">
    <option value="0">판매자</option>
    <option value="1">관리자</option>
  </select>
    상태:
    <select name="ad_status" id="ad_status">
      <option value="1">정상</option>
      <%--      <option value="0">탈퇴</option>  회원 추가일땐 탈퇴가 뜨면 안되징--%>
    </select><br>
    <button type="button" onclick="submitAddAdmin()">저장</button>
    <button type="button" onclick="closeAddAdminModal();">취소</button>
  </form>
</div>

<!-- 회원 수정 모달 -->
<div id="editAdminModal" class="modal" style="display: none;">
  <form id="editAdminForm">
    <input type="hidden" name="ad_idx" id="edit_ad_idx" />

    이름: <input type="text" name="ad_name" id="edit_ad_name" readonly><br>
    아이디: <input type="text" name="ad_id" id="edit_ad_id" readonly><br>
    <span id="edit-id-check" style="display:none;"></span><br>

    브랜드: <input type="text" name="ad_brand_name" id="edit_ad_brand_name" readonly><br>

    <!-- 관리자만 수정 가능한 항목 -->
    등급:
    <select name="ad_rank" id="edit_ad_rank">
      <option value="0">판매자</option>
      <option value="1">관리자</option>
    </select><br>
    상태:
    <select name="ad_status" id="edit_ad_status">
      <option value="1">정상</option>
      <option value="0">탈퇴</option>
    </select><br>

    <button type="button" onclick="submitEditAdmin()">저장</button>
    <button type="button" onclick="closeEditAdminModal()">닫기</button>
  </form>
</div>

<%--js및 css는 member_memo.js랑 addUserModal.css 사용함--%>
<!-- 메모 모달 (공통 1개만) -->
<div id="memoModal" class="memo-modal hidden">
  <textarea id="memoContent" placeholder="메모를 작성하세요..."></textarea>
  <div class="memo-actions">
    <button id="memoSaveBtn">저장</button>
    <button id="memoCloseBtn">닫기</button>
  </div>
</div>
