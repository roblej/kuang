<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:forEach var="vo" items="${Adminlist}">
    <tr>
            <%-- 여기 class값 빠져있어서 전체 체크박스 클릭해도 작동 안하고 있던거--%>
        <td><input type="checkbox" class="row-check" value="${vo.ad_idx}" /></td>
        <td>${vo.ad_name}</td>
        <td>${vo.ad_id}</td>
        <td>
            <c:choose>
                <c:when test="${vo.ad_rank == 0}">판매자</c:when>
                <c:when test="${vo.ad_rank == 1}">관리자</c:when>
                <c:otherwise>등급없음</c:otherwise>
            </c:choose>
        </td>
        <td>${vo.ad_brand_name}</td>
        <td><i class="memo-icon">✎</i></td>
        <td><button>...</button></td>
    </tr>
</c:forEach>
