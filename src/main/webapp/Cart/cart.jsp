<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html>
<head>
    <title>장바구니</title>
    <link rel="stylesheet" type="text/css" href="../css/cart.css">
    <!-- PortOne는 장바구니 페이지에서 불필요 (주문서에서 로드) -->
</head>
<body>
<jsp:include page="/template/header.jsp"/>

<div class="cart-container">
    <h1 class="cart-title">장바구니</h1>

    <div class="cart-items-wrapper">
        <c:if test="${empty cartList}">
            <div class="empty-cart">
                <p>장바구니가 비어있습니다.</p>
                <a href="../Controller?type=MainPage" class="continue-shopping">쇼핑 계속하기</a>
            </div>
        </c:if>

        <c:if test="${not empty cartList}">
            <div class="cart-header">
                <span class="product-info-label">상품정보</span>
                <span class="quantity-label">수량</span>
                <span class="price-label">가격</span>
                <span class="action-label">관리</span>
            </div>

            <c:forEach var="item" items="${cartList}">
                <!-- ✅ 행 자체에 cart_idx, pd_idx, 사이즈/색상, 단가 원시값을 data-*로 심음 -->
                <div class="cart-item"
                     data-cartidx="${item.cr_idx}"
                     data-pd-idx="${item.pd_idx}"
                     data-size="${item.cr_label}"
                     data-color="${item.cr_color}"
                     data-unit-price="${item.pd_price}">
                    <div class="product-info">
                        <!-- 이미지 경로 해석: 비어있으면 placeholder, http/https 절대경로면 그대로, 그 외에는 /product_img/ 아래 파일로 처리 -->
                        <c:choose>
                            <c:when test="${empty item.pd_img_url}">
                                <c:url var="mainImgSrc" value="/img/placeholder-image.png"/>
                            </c:when>
                            <c:when test="${fn:startsWith(item.pd_img_url, 'http://') or fn:startsWith(item.pd_img_url, 'https://')}">
                                <c:set var="mainImgSrc" value="${item.pd_img_url}"/>
                            </c:when>
                            <c:otherwise>
                                <c:url var="mainImgSrc" value="/product_img/${item.pd_img_url}"/>
                            </c:otherwise>
                        </c:choose>
                        <img src="${mainImgSrc}" alt="${item.pd_name}" class="product-image">                        <div class="product-details">
                            <h3><c:out value="${item.pd_name}"/></h3>
                                <%--                            <p class="product-description"><c:out value="${item.productDescription}"/></p>--%>
                            <p class="product-size">사이즈: <c:out value="${item.cr_label}"/></p>
                            <p class="product-color">색상: <c:out value="${item.cr_color}"/></p>
                        </div>
                    </div>

                    <div class="quantity">
                        <!-- +/- 버튼은 그대로 사용 -->
                        <button type="button" class="qty-btn minus"
                                data-color-label="${item.cr_color}"
                                data-product-name="${item.pd_name}"
                                data-size-label="${item.cr_label}"
                                data-unit-price="${item.pd_price}"
                                data-pd-brand-name="${item.pd_name}"
                                data-mb-idx="${sessionScope.mb_idx}"
                                data-cartidx="${item.cr_idx}"
                                data-pd-idx="${item.pd_idx}">-
                        </button>

                        <input type="number" class="qty-input" value="${item.cr_quantity}" min="1" readonly>

                        <button type="button" class="qty-btn plus"
                                data-color-label="${item.cr_color}"
                                data-product-name="${item.pd_name}"
                                data-size-label="${item.cr_label}"
                                data-unit-price="${item.pd_price}"
                                data-pd-brand-name="${item.pd_name}"
                                data-cartidx="${item.cr_idx}"
                                data-mb-idx="${sessionScope.mb_idx}"
                                data-pd-idx="${item.pd_idx}">+
                        </button>
                    </div>

                    <div class="price">
                        <!-- ✅ 화면용은 포맷해서 보여주고, 원시금액은 위 data-unit-price에 이미 보관 -->
                        <span class="price-amount">
              <fmt:formatNumber value="${item.pd_price}" type="number"/>
            </span>원
                    </div>

                    <div class="action">
                        <button type="button" class="remove-btn"
                                data-cartidx="${item.cr_idx}">삭제
                        </button>
                    </div>
                </div>
            </c:forEach>
            <form id="checkoutForm" method="post" action="Controller?type=cartUpdateAndGoCheckOutpage">
                    <%-- JS에서 hidden input 태그들을 채울 예정 --%>
                <div class="cart-summary">
                    <div class="total-info">
          <span>총 상품수:
            <strong id="totalItemsDisplay">${requestScope.totalItems}</strong>개
          </span>
                        <span>총 금액:
            <strong id="totalPriceDisplay">
              <fmt:formatNumber value="${requestScope.totalPriceRaw}" type="number"/>
            </strong>원
          </span>
                    </div>

                    <div class="cart-actions">
                        <!-- ✅ 의도치 않은 submit 방지 위해 type="button" -->
                        <!-- JS가 이 버튼 클릭 시 각 행의 data-cartidx, qty를 모아서
                             /Controller?type=buyCart 로 POST redirect -->
                        <button type="button" class="btn-checkout" id="btn-checkout"
                                data-mb_idx="${sessionScope.mb_idx}">
                            주문하기
                        </button>
                    </div>
                </div>
            </form>
        </c:if>
    </div>
</div>

<jsp:include page="/template/footer.jsp"/>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="../js/cart.js"></script>
</body>
</html>