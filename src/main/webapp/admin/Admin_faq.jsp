<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<script>
  // JS에서 contextPath를 바로 쓰려고 선언해 놓음
  var contextPath = '${pageContext.request.contextPath}';

</script>
<!-- jQuery와 AJAX 스크립트 -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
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
  /*용준 css수정  */
  .faq-table th,
  .faq-table td{
    border: 1px solid #dee2e6;
    white-space: nowrap !important;
    overflow: hidden !important;
    text-overflow: ellipsis !important;
    padding: 5px 8px !important;   /* 높이 줄이기 */
    line-height: 0.8 !important;
    box-sizing: border-box;
    text-align: center !important;
  }
  /*ellipsis처리*/
  .ellipsis{
    display: block;
    overflow: hidden;
    white-space: nowrap;
    text-overflow: ellipsis;
    max-width: 100%;            /* td 너비에 맞춰 자동 자름 */
  }
  /*폭이랑 레이아웃 고정 */
  table.faq-table{
    table-layout: fixed !important;
    width: 1000px !important;
    min-width: 1000px !important;
    max-width: 1000px !important;
    border-collapse: collapse;
  }
  /* 각 열 폭 (합계 1000px) */
  table.faq-table thead tr > th:nth-child(1){ width: 40px !important; }   /* 체크 */
  table.faq-table thead tr > th:nth-child(2){ width: 190px !important; }  /* 자주 묻는 질문 */
  table.faq-table thead tr > th:nth-child(3){ width: 70px !important; }   /* 관리자 */
  table.faq-table thead tr > th:nth-child(4){ width: 290px !important; }  /* 답변 */
  table.faq-table thead tr > th:nth-child(5){ width: 100px !important; }   /* 분류 */
  table.faq-table thead tr > th:nth-child(6){ width: 100px !important; }  /* 날짜 */
  table.faq-table thead tr > th:nth-child(7){ width: 45px !important; }   /* 관리 */

  /* tbody에도 같이 */
  table.faq-table tbody tr > td:nth-child(1){ width: 40px !important; }
  table.faq-table tbody tr > td:nth-child(2){ width: 190px !important; }
  table.faq-table tbody tr > td:nth-child(3){ width: 70px !important; }
  table.faq-table tbody tr > td:nth-child(4){ width: 290px !important; }
  table.faq-table tbody tr > td:nth-child(5){ width: 100px !important; }
  table.faq-table tbody tr > td:nth-child(6){ width: 100px !important; }
  table.faq-table tbody tr > td:nth-child(7){ width: 45px !important; }
  /*행 높이를 좀더 타이트하게 잡아봄*/
  table.faq-table tr{ height: 42px; }
  /* 호버 효과 유지 */
  .faq-table tbody tr:hover{
    background-color: #f5f5f5;
    cursor: pointer;
  }
</style>
<%-- 비동기 검색 로직 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/faq_search.js"></script>
<%--비동기식 공지 삭제 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/delfaq.js"></script>
<body>
<div class="faq-main"> <!-- 전체를 감싸게 함 -->
  <!-- 상단 검색 / 버튼 -->
  <%--  엔터키와 검색버튼 모두 AJAX처리함--%>
  <div class="faq-toolbar">
    <%--    <form id="searchForm" method="post" action="${pageContext.request.contextPath}/Controller">--%>
    <form id="searchForm" action="${pageContext.request.contextPath}/Controller" method="get">
      <input type="hidden" name="type" value="faqmanage" />
      <select name="searchType">
        <option value="bd_ad_idx" ${param.searchType == 'bd_ad_idx' ? 'selected' : ''}>관리자</option>
        <option value="bd_subject" ${param.searchType == 'bd_subject' ? 'selected' : ''}>자주 묻는 질문</option>
        <option value="bd_content" ${param.searchType == 'bd_content' ? 'selected' : ''}>답변</option>
        <option value="bd_write_date" ${param.searchType == 'bd_write_date' ? 'selected' : ''}>날짜</option>
        <option value="bd_faq" ${param.searchType == 'bd_faq' ? 'selected' : ''}>분류</option>
      </select>
      <!-- 검색어 입력 -->
      <input type="text" name="searchKeyword" value="${param.searchKeyword}" placeholder="검색어 입력..." />
      <button type="submit">검색</button>
    </form>

    <!-- 공지 추가/삭제 버튼 -->
    <div class="faq-actions">
      <button onclick="location.href='${pageContext.request.contextPath}/Controller?type=faqmanage&page=1&searchType=&searchKeyword='">
        전체 보기
      </button>
      <button onclick="addFaq()">질문 생성</button>
      <button id="delfaq">질문 삭제</button>
    </div>
  </div>

  <!-- 공지사항 테이블 -->
  <div class="faq-table-wrapper">
    <table class="faq-table">
      <thead>
      <tr>
        <th>체크</th>
        <th>자주 묻는 질문</th>
        <th>관리자</th>
        <th>답변</th>
        <th>분류</th>
        <th>날짜</th>
        <th>관리</th>
      </tr>
      </thead>
      <tbody>
      <c:forEach var="vo" items="${f_list}">
        <tr onclick="detail('${vo.bd_idx}')">
          <td onclick="event.stopPropagation();" ><input type="checkbox" class="row-check" value="${vo.bd_idx}"/></td>
          <td>${vo.bd_subject}</td>
          <td>${vo.bd_ad_idx}</td>
          <td><span class="ellipsis">${vo.bd_content}</span></td>
          <td>${vo.bd_faq}</td>
          <td>${vo.bd_write_date}</td>
          <td><button>...</button></td>
        </tr>
      </c:forEach>
      </tbody>

    </table>
    <form action="/Controller" method="post" name="ff">
      <input type="hidden" name="type"/>
      <input type="hidden" name="bd_idx"/>
    </form>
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
          <a href="?type=faqmanage&page=${page - 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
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
          <a href="?type=faqmanage&page=${i}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
              ${i}
          </a>
        </li>
      </c:forEach>

      <c:if test="${page < pageCount}">
        <li>
          <a href="?type=faqmanage&page=${page + 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
            다음 &gt;
          </a>
        </li>
      </c:if>
    </ul>
    <%--페이지 이동 기능--%>
    <form class="goto-form" method="get" action="">
      <input type="hidden" name="type" value="faqmanage" />
      <input type="hidden" name="searchType" value="${param.searchType}" />
      <input type="hidden" name="searchKeyword" value="${param.searchKeyword}" />

      <%--최대 페이지를 보여줌--%>
      <input type="number" name="page" min="1" max="${pageCount}" value="${page}" />
      <span>/ <fmt:formatNumber value="${pageCount}" type="number" maxFractionDigits="0" /></span>
      <button type="submit">이동</button>
    </form>

  </div>
</div>
<script>
  function detail(index) {
    var form = $('form[name="ff"]');
    if (form.length) {
      form.find('input[name="type"]').val('faqdetail');
      form.find('input[name="bd_idx"]').val(index);
      form.submit();
    } else {
      console.error("Form with name 'ff' not found!");
    }
  }
  function sendImage(file,editor) {
    //서버로 비동기식 통신을 수행하기 위해 준비한다.
    //이미지를 서버로 보내기 위해 폼객체를 생성하자
    let frm = new FormData()
    //서버로 보낼 이미지파일을 폼객체에 파라미터로 지정
    frm.append("upload",file)
    console.log("upload")
    $.ajax({
      url:"/Controller?type=noticeimg",
      type:"post",
      data:frm,
      contentType:false,
      processData: false,
      dataType:"json",
    }).done(function (res) {
      //요청에 성공했을 때 수행
      //분명 서버의 saveImg.jsp에서 응답하는 json이 res로 들어온다.
      console.log(res.img)
      //그 json에 img_url이라는 이름으로 이미지의 결로를 보내도록 되어있다.
      //그것을 받아 ㄷditor에 img태그를 넣어주면 된다.
      $("#content").summernote("editor.insertImage",res.img)
    }).fail(function (res) {
      console.log("fail")
    })
  }

  function addFaq(){
    var form = $('form[name="ff"]');
    form.find('input[name="type"]').val('faqWrite');
    form.submit();
  }
</script>
</body>
</html>