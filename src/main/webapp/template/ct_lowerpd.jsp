<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%-- Product List --%>
<c:choose>
    <c:when test="${not empty products}">
        <c:forEach var="product" items="${products}">
            <div class="product-card">
                <a href="Controller?type=productDetail&pd_idx=${product.pd_idx}">
                    <img src="${request.getContextPath()}/product_img/${product.pd_img_url}" alt="${product.pd_name}" class="product-image"/>
                    <div class="product-info">
                        <p class="product-name">${product.pd_name}</p>
                        <p class="product-price">${product.pd_price}</p>
                        <p class="product-likes">관심 <c:out value="${product.pd_zzim}" default="0"/></p>
                    </div>
                </a>
            </div>
        </c:forEach>
    </c:when>
    <c:otherwise>
        <p>해당 브랜드에 상품이 없습니다.</p>
    </c:otherwise>
</c:choose>

<%-- Pagination --%>
<div class="cls_paging">
    <ol class="paging">
        <%-- '이전' 버튼 --%>
        <c:if test="${paging.startPage > 1}">
            <li>
                <a href="#" class="br_button" data-page="${paging.startPage - 1}">&lt;</a>
            </li>
        </c:if>

        <%-- 페이지 번호 --%>
        <c:forEach begin="${paging.startPage}" end="${paging.endPage}" var="p">
            <c:choose>
                <c:when test="${p == paging.nowPage}">
                    <li><a href="#" class="br_button active" data-page="${p}">${p}</a></li>
                </c:when>
                <c:otherwise>
                    <li><a href="#" class="br_button" data-page="${p}">${p}</a></li>
                </c:otherwise>
            </c:choose>
        </c:forEach>

        <%-- '다음' 버튼 --%>
        <c:if test="${paging.endPage < paging.totalPage}">
            <li>
                <a href="#" class="br_button" data-page="${paging.endPage + 1}">&gt;</a>
            </li>
        </c:if>
    </ol>
</div>