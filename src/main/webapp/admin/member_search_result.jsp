<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:forEach var="vo" items="${memberlist}">
  <tr>
<%-- 여기 class값 빠져있어서 전체 체크박스 클릭해도 작동 안하고 있던거--%>
    <td><input type="checkbox" class="row-check" value="${vo.mb_idx}" /></td>
    <td>${vo.mb_name}</td>
    <td>${vo.mb_id}</td>
    <td>${vo.mb_email}</td>
    <td>
      <c:choose>
        <c:when test="${vo.mb_rank == 0}">브론즈</c:when>
        <c:when test="${vo.mb_rank == 1}">실버</c:when>
        <c:when test="${vo.mb_rank == 2}">골드</c:when>
        <c:otherwise>등급없음</c:otherwise>
      </c:choose>
    </td>
    <td>${vo.mb_birth}</td>
    <td>${vo.mb_reg_date}</td>
    <td>0</td>
<%--    <td>0 / 0 / 0 / 0</td>--%>
    <td>0원</td>
    <td><i class="memo-icon">✎</i></td>
    <td><button>...</button></td>
  </tr>
</c:forEach>
