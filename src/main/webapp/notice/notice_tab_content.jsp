<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="accordion">
    <c:if test="${tab == 'notices'}">
        <c:forEach var="notice" items="${notices}">
            <div class="accordion-item">
                <div class="accordion-header">
                    <span class="category">[공지]</span>
                    <span class="title">${notice.bd_subject}</span>
                    <span class="date">${notice.bd_write_date}</span>
                </div>
                <div class="accordion-content">
                    <p>${notice.bd_content}</p>
                    <c:if test="${not null and not empty notice.bd_img}">
                        <img src="${pageContext.request.contextPath}/Notice_img/${notice.bd_img}" alt="공지 이미지">
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </c:if>
    <c:if test="${tab == 'events'}">
        <c:forEach var="event" items="${events}">
            <div class="accordion-item">
                <div class="accordion-header">
                    <span class="category">[이벤트]</span>
                    <span class="title">${event.bd_subject}</span>
                    <span class="date">${event.bd_write_date}</span>
                </div>
                <div class="accordion-content">
                    <p>${event.bd_content}</p>
                    <c:if test="${not null and not empty event.bd_img}">
                        <img src="${pageContext.request.contextPath}/Notice_img/${event.bd_img}" alt="이벤트 이미지">
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </c:if>
</div>
<div class="cls_paging">
    <ol class="paging">
        <c:if test="${paging.startPage > 1}">
            <li><a href="#" onclick="loadTab('${tab}', ${paging.startPage - 1})">&lt;</a></li>
        </c:if>
        <c:forEach begin="${paging.startPage}" end="${paging.endPage}" var="p">
            <c:choose>
                <c:when test="${p == paging.nowPage}">
                    <li class="now"><a href="#">${p}</a></li>
                </c:when>
                <c:otherwise>
                    <li><a href="#" onclick="loadTab('${tab}', ${p})">${p}</a></li>
                </c:otherwise>
            </c:choose>
        </c:forEach>
        <c:if test="${paging.endPage < paging.totalPage}">
            <li><a href="#" onclick="loadTab('${tab}', ${paging.endPage + 1})">&gt;</a></li>
        </c:if>
    </ol>
</div>
