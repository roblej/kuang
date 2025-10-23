<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%--tbody로 감싸버림--%>
<tbody id="coupon-rows">
<!-- 쿠폰 목록 테이블 영역 -->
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
<%--    <td>${vo.p_start_date} ~ ${vo.p_end_date}</td>--%>
<%--   기간 표시 --%>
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

<!-- 검색 전용 페이징 -->
<div id="coupon-search-paging" class="pagination-wrapper search-mode"
     data-pagecount="${pageCount}">
  <div class="pagination-container">
    <c:set var="pageCountRaw" value="${(totalCount + pageSize - 1) / pageSize}" />
    <c:set var="pageCount" value="${fn:substringBefore(pageCountRaw, '.')}" />
    <c:set var="startPage" value="${page - 2 < 1 ? 1 : page - 2}" />
    <c:set var="endPage" value="${page + 2 > pageCount ? pageCount : page + 2}" />

    <ul class="pagination">
      <c:if test="${page > 1}">
        <li><button type="button" onclick="searchCoupons(${page - 1})">&lt; 이전</button></li>
      </c:if>

      <c:forEach var="i" begin="${startPage}" end="${endPage}">
        <li class="${page == i ? 'active' : ''}">
          <button type="button" onclick="searchCoupons(${i})">${i}</button>
        </li>
      </c:forEach>

      <c:if test="${page < pageCount}">
        <li><button type="button" onclick="searchCoupons(${page + 1})">다음 &gt;</button></li>
      </c:if>
    </ul>
    <!-- 직접 페이지 이동 (검색 모드용) -->
    <form class="goto-form" onsubmit="return false;">
      <input type="number" name="page"
             min="1" max="${pageCount}" value="${page}" />
      <span>/ <fmt:formatNumber value="${pageCount}" type="number" maxFractionDigits="0" /></span>
      <button type="submit">이동</button>
    </form>
  </div>
</div>
