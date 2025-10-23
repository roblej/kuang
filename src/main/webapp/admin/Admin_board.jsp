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

    /*  레이아웃 고정(반드시 필요) */
    table.board-table{
        table-layout: fixed !important;
        width: 1000px !important;
        min-width: 1000px !important;
        max-width: 1000px !important;
        border-collapse: collapse; /* 이중선 방지용(선 겹침 이슈 있으면 유효) */
    }
    /*말줄임*/
    table.board-table th,
    table.board-table td{
        white-space: nowrap !important;
        overflow: hidden !important;
        text-overflow: ellipsis !important;
        box-sizing: border-box;  /* 패딩 포함 폭 계산 안정화 */
    }
    .board-table td:nth-child(4) {  /* 공지내용이 4번째 열 */
        max-height: 40px;          /* 최대 높이 제한 */
        max-width: 410px; /*최대길이*/
        overflow: hidden;          /* 넘치면 숨김 */
        white-space: nowrap;       /* 한 줄만 표시 */
        text-overflow: ellipsis;   /* ... 처리 */
    }
    /*ellipsis처리*/
    .ellipsis{
        display: block;
        overflow: hidden;
        white-space: nowrap;
        text-overflow: ellipsis !important;
        max-width: 100%;            /* td 너비에 맞춰 자동 자름 */
    }

    /**/
    .board-table td {
        padding: 5px 7px;   /* 위아래 여백 줄이기 */
        line-height: 0.8;   /* 줄 간격 줄이기 */
    }

    /* 3) 각 열 폭 – TH에 우선 적용(고정 레이아웃은 1행/TH의 width를 우선 참조) */
    table.board-table thead tr > th:nth-child(1){ width: 60px !important; }   /* 체크 */
    table.board-table thead tr > th:nth-child(2){ width: 200px !important; }  /* 공지제목 */
    table.board-table thead tr > th:nth-child(3){ width: 80px !important; }   /* 관리자 */
    table.board-table thead tr > th:nth-child(4){ width: 420px !important; }  /* 공지내용 */
    table.board-table thead tr > th:nth-child(5){ width: 80px !important; }   /* 이미지 */
    table.board-table thead tr > th:nth-child(6){ width: 110px !important; }  /* 날짜 */
    table.board-table thead tr > th:nth-child(7){ width: 60px !important; }   /* 관리 */

    /* (옵션) tbody에도 동일 폭을 명시적으로 복제하고 싶다면 아래도 추가 */
    table.board-table tbody tr > td:nth-child(1){ width: 60px !important; }
    table.board-table tbody tr > td:nth-child(2){ width: 200px !important; }
    table.board-table tbody tr > td:nth-child(3){ width: 80px !important; }
    table.board-table tbody tr > td:nth-child(4){ width: 420px !important; }
    table.board-table tbody tr > td:nth-child(5){ width: 80px !important; }
    table.board-table tbody tr > td:nth-child(6){ width: 110px !important; }
    table.board-table tbody tr > td:nth-child(7){ width: 60px !important; }

</style>
<%-- 비동기 검색 로직 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/board_search.js"></script>
<%--비동기식 공지 삭제 넣은 스크립트--%>
<script src="${pageContext.request.contextPath}/js/delnotice.js"></script>
<body>
<div class="board-main"> <!-- 전체를 감싸게 함 -->
    <!-- 상단 검색 / 버튼 -->
    <%--  엔터키와 검색버튼 모두 AJAX처리함--%>
    <div class="board-toolbar">
        <%--    <form id="searchForm" method="post" action="${pageContext.request.contextPath}/Controller">--%>
        <form id="searchForm" action="${pageContext.request.contextPath}/Controller" method="get">
            <input type="hidden" name="type" value="noticemanage" />
            <select name="searchType">
                <option value="ad_name" ${param.searchType == 'ad_name' ? 'selected' : ''}>관리자</option>
                <option value="bd_subject" ${param.searchType == 'bd_subject' ? 'selected' : ''}>공지제목</option>
                <option value="bd_content" ${param.searchType == 'bd_content' ? 'selected' : ''}>공지내용</option>
                <option value="bd_write_date" ${param.searchType == 'bd_write_date' ? 'selected' : ''}>날짜</option>
            </select>
            <!-- 검색어 입력 -->
            <input type="text" name="searchKeyword" value="${param.searchKeyword}" placeholder="검색어 입력..." />
            <button type="submit">검색</button>
        </form>

        <!-- 공지 추가/삭제 버튼 -->
        <div class="board-actions">
            <button onclick="location.href='${pageContext.request.contextPath}/Controller?type=noticemanage&page=1&searchType=&searchKeyword='">
                전체 보기
            </button>
            <button onclick="addNotice()">공지 생성</button>
            <button id="delNotice">공지 삭제</button>
        </div>
    </div>

    <!-- 공지사항 테이블 -->
    <div class="board-table-wrapper">
        <table class="board-table">
            <thead>
            <tr>
                <th>체크</th>
                <th>공지제목</th>
                <th>관리자</th>
                <th>공지내용</th>
                <th>이미지</th>
                <th>날짜</th>
                <th>관리</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="vo" items="${g_list}">
                <tr onclick="detail('${vo.bd_idx}')">
                    <td onclick="event.stopPropagation();" ><input type="checkbox" class="row-check" value="${vo.bd_idx}"/></td>
                    <td>${vo.bd_subject}</td>
                    <td>${vo.ad_name}</td>
                    <td><span class="ellipsis">${vo.bd_content}</span></td>
                    <td>${vo.bd_img}</td>
                    <td>${vo.bd_write_date}</td>
                    <td><button>...</button></td>
                </tr>
            </c:forEach>
            </tbody>

        </table>
        <form action="/Controller" method="post" name="ff">
            <input type="hidden" name="type"/>
            <input type="hidden" name="bd_idx"/>
            <input type="hidden" name="bd_category" value="0"/>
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
                    <a href="?type=noticemanage&page=${page - 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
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
                    <a href="?type=noticemanage&page=${i}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
                            ${i}
                    </a>
                </li>
            </c:forEach>

            <c:if test="${page < pageCount}">
                <li>
                    <a href="?type=noticemanage&page=${page + 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
                        다음 &gt;
                    </a>
                </li>
            </c:if>
        </ul>
        <%--페이지 이동 기능--%>
        <form class="goto-form" method="get" action="">
            <input type="hidden" name="type" value="noticemanage" />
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
            form.find('input[name="type"]').val('noticedetail');
            form.find('input[name="bd_idx"]').val(index);
            form.submit();
        } else {
            console.error("Form with name 'ff' not found!");
        }
    }

    function addNotice(){
        var form = $('form[name="ff"]');
        form.find('input[name="type"]').val('noticeWrite');
        form.submit();
    }
</script>
</body>
</html>