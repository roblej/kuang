<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:forEach var="vo" items="${g_list}">
  <tr onclick="detail('${vo.bd_idx}')">
    <td onclick="event.stopPropagation();" ><input type="checkbox" class="row-check" value="${vo.bd_idx}"/></td>
    <td>${vo.bd_subject}</td>
    <td>${vo.bd_ad_idx}</td>
    <td>${vo.bd_content}</td>
    <td>${vo.bd_img}</td>
    <td>${vo.bd_write_date}</td>
    <td><button>...</button></td>
  </tr>

</c:forEach>
