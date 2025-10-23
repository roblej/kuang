<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>


<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- 쿠폰 찾기JS -->
<script src="${pageContext.request.contextPath}/js/coupon_policy_search.js"></script>
<%--쿠폰 모달 js--%>
<script src="${pageContext.request.contextPath}/js/coupon_policy_modal.js"></script>
<%--쿠폰 모달 css--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/coupon_policy_modal.css">
<%--쿠폰 정책 css--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/coupon_policy.css">

<script>
    var contextPath = '${pageContext.request.contextPath}';
</script>

<div class="coupon-main">
    <!--  상단 검색/버튼 영역 -->
    <div class="coupon-toolbar">
            <form id="searchForm" class="left-search" onsubmit="return false;">
                <select name="searchType" class="search-select">
                    <option value="p_name" <c:if test="${param.searchType == 'p_name'}">selected</c:if>>쿠폰명</option>
                    <option value="p_auto_condition" <c:if test="${param.searchType == 'p_auto_condition'}">selected</c:if>>발급조건</option>
                </select>
                

                <input type="text" name="searchKeyword" placeholder="검색어를 입력하세요" class="search-input"
                       value="${param.searchKeyword}"/>

                <button type="button" class="btn btn-search" onclick="searchCoupons()">검색</button>
            </form>

        <div class="right-actions">
            <button class="btn btn-all" id="btnAll">전체보기</button>
            <button class="btn btn-create">쿠폰 생성</button>
            <button class="btn btn-delete">쿠폰 삭제</button>
        </div>
    </div>


    <!-- 쿠폰 리스트 테이블 -->
    <div class="coupon-table-wrapper">
        <table class="coupon-table">
            <thead>
            <tr>
                <th>체크</th>
                <th>쿠폰명</th>
                <th>유형</th>
                <th>설명</th>
                <th>기간</th>
                <th>할인율/금액</th>
                <th>관리</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="vo" items="${couponlist}">
                <tr data-id="${vo.policy_id}">
                    <td><input type="checkbox" class="coupon-checkbox"/></td>
                    <td>${vo.p_name}</td>
                    <td>
                        <c:choose>
                            <c:when test="${vo.p_type == 0}">정률</c:when>
                            <c:otherwise>정액</c:otherwise>
                        </c:choose>
                    </td>
                    <td>${vo.p_text}</td>
<%--                    <td>${vo.p_start_date} ~ ${vo.p_end_date}</td>--%>
                    <td class="col-valid">
                        <c:choose>
                            <c:when test="${not empty vo.p_valid_days}">
                                ${vo.p_valid_days}일
                            </c:when>
                            <%-- 그냥 EL로 찍을땐 문제 없지만 DATE로 저장된걸 비교하려하니 오류 터져서
                              문자열로 파싱한다음 찍어버림--%>
                            <c:when test="${not empty vo.p_start_date or not empty vo.p_end_date}">
                                <c:if test="${not empty vo.p_start_date}">
                                    <fmt:parseDate value="${vo.p_start_date}" pattern="yyyy-MM-dd" var="startDate"/>
                                    <fmt:formatDate value="${startDate}" pattern="yyyy-MM-dd"/>
                                </c:if>
                                ~
                                <c:if test="${not empty vo.p_end_date}">
                                    <fmt:parseDate value="${vo.p_end_date}" pattern="yyyy-MM-dd" var="endDate"/>
                                    <fmt:formatDate value="${endDate}" pattern="yyyy-MM-dd"/>
                                </c:if>
                            </c:when>
                            <%--   그 외의것들은 걍 기간제한 없음으로 표시 근데 정상적으로 들어가면 이게 나올일은 없을거임--%>
                            <c:otherwise>
                                기간제한없음
                            </c:otherwise>
                        </c:choose>
                    </td>

                    <td>
                        <c:choose>
                            <c:when test="${vo.p_type == 0}">${vo.p_discount_value}%</c:when>
                            <c:otherwise>${vo.p_discount_value}원</c:otherwise>
                        </c:choose>
                    </td>
                <%-- 모달창을 열기 위해 버튼에 값들 다 미리 저장해버림--%>
                    <td><button type="button" class="btn btn-manage"
                                data-policy-id="${vo.policy_id}"
                                data-name="${vo.p_name}"
                                data-type="${vo.p_type}"
                                data-discount="${vo.p_discount_value}"
                                data-min-price="${vo.p_min_price}"
                                data-text="${vo.p_text}"
                                data-target-type="${vo.p_target_type}"
                                data-start-date="${vo.p_start_date}"
                                data-end-date="${vo.p_end_date}"
                                data-auto-condition="${vo.p_auto_condition}"
                                data-valid-days="${vo.p_valid_days}">⋯</button>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>
<%--  페이징처리ㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣㅣ--%>

<div class="pagination-wrapper">
    <div class="pagination-container">
        <%-- 총 페이지 수 계산 --%>
        <c:set var="pageCountRaw" value="${(totalCount + pageSize - 1) / pageSize}" />
        <c:set var="pageCount" value="${fn:substringBefore(pageCountRaw, '.')}" />

        <%-- 시작~끝 페이지 계산 --%>
        <c:set var="startPage" value="${page - 2 < 1 ? 1 : page - 2}" />
        <c:set var="endPage" value="${page + 2 > pageCount ? pageCount : page + 2}" />

        <ul class="pagination">
            <%-- 이전 페이지 이동 --%>
            <c:if test="${page > 1}">
                <li>
                    <a href="?type=couponmanage&page=${page - 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
                        &lt; 이전
                    </a>
                </li>
            </c:if>

            <%-- 페이지 번호 출력 start페이지와 end페이지로 미리 계산해서 5개씨 보여지게 함 --%>
            <c:forEach var="i" begin="${startPage}" end="${endPage}">
                <li class="${page == i ? 'active' : ''}">
                    <a href="?type=couponmanage&page=${i}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
                            ${i}
                    </a>
                </li>
            </c:forEach>

            <%-- 다음 페이지 이동 --%>
            <c:if test="${page < pageCount}">
                <li>
                    <a href="?type=couponmanage&page=${page + 1}&searchType=${param.searchType}&searchKeyword=${param.searchKeyword}">
                        다음 &gt;
                    </a>
                </li>
            </c:if>
        </ul>

        <%-- 직접 페이지 이동 폼 --%>
        <form class="goto-form" method="get" action="">
            <input type="hidden" name="type" value="couponmanage" />
            <input type="hidden" name="searchType" value="${param.searchType}" />
            <input type="hidden" name="searchKeyword" value="${param.searchKeyword}" />

            <input type="number" name="page" min="1" max="${pageCount}" value="${page}" />
            <span>/ <fmt:formatNumber value="${pageCount}" type="number" maxFractionDigits="0" /></span>
            <button type="submit">이동</button>
        </form>

    </div>
</div>
<!-- 쿠폰 생성 모달창 -->
<div id="couponModal" class="modal-overlay" style="display: none;">
    <div class="modal-content">
        <h2>쿠폰 생성</h2>
        <form id="couponForm">
            <label>쿠폰명</label>
            <input type="text" name="p_name" required>

            <label>할인 유형</label>
            <select name="p_type">
                <option value="0">정률 할인(%)</option>
                <option value="1">정액 할인(원)</option>
            </select>

            <label>할인 값</label>
            <input type="number" name="p_discount_value" required>

            <label>최소 주문 금액</label>
            <input type="number" name="p_min_price" required>

            <label>설명</label>
            <textarea name="p_text"></textarea>

            <label>적용 대상</label>
            <select name="p_target_type">
                <option value="0">전체 상품</option>
                <option value="1">개별 상품</option>
            </select>

            <label>시작일</label>
            <input type="date" name="p_start_date" required>

            <label>종료일</label>
            <input type="date" name="p_end_date" required>

            <label>발급 조건</label>
            <select name="p_auto_condition">
                <option value="all">전체</option>
                <option value="signup">회원가입</option>
                <option value="birthday">생일</option>
                <option value="rank_0">브론즈 등급</option>
                <option value="rank_1">실버 등급</option>
                <option value="rank_2">골드 등급</option>
            </select>

            <!-- 발급일 기준 유효기간(일) : 기본은 숨김 -->
            <div id="validDaysWrap" style="display:none">
                <label>유효기간(일)</label>
                <input type="number" name="p_valid_days" min="1" placeholder="예: 30">
            </div>

            <div class="modal-buttons">
                <button type="button" onclick="submitCoupon()">등록</button>
                <button type="button" onclick="closeCouponModal()">취소</button>
            </div>
        </form>
    </div>
</div>
