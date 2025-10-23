<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>Order View</title>
    <style>
        .order-card {
            background-color: #fff;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            margin-bottom: 20px;
            overflow: hidden; /* 자식 요소가 넘치는 것을 방지 */
        }

        .order-header {
            border-bottom: 1px solid #eee;
            padding-bottom: 10px;
            margin-bottom: 10px;
            position: relative;
        }

        .order-items-container {
            display: flex;
            overflow-x: auto;
            padding-bottom: 15px; /* 스크롤바 공간 확보 */
        }

        .order-item {
            display: flex;
            align-items: center;
            padding: 15px;
            flex-shrink: 0; /* 아이템 크기 유지 */
            width: 300px; /* 각 아이템의 너비 고정 */
            margin-right: 15px; /* 아이템 간 간격 */
            border: 1px solid #f0f0f0;
            border-radius: 8px;
        }

        .product-image {
            width: 100px;
            height: 100px;
            margin-right: 20px;
            border-radius: 4px;
            object-fit: cover;
        }

        .item-details {
            flex-grow: 1;
        }

        .item-details h3 {
            margin: 0 0 5px 0;
            font-size: 18px;
            color: #333;
        }

        .item-details p {
            margin: 0;
            font-size: 14px;
            color: #666;
        }

        #detail {
            display: inline;
            position: absolute;
            right: 0;
            top: 0;
            background-color: #007bff;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        #detail:hover {
            background-color: #0056b3;
        }
        .filter-buttons {
            margin-bottom: 20px;
            grid-column: 1 / -1;
        }
        .filter-buttons button {
            padding: 10px 15px;
            border: 1px solid #ccc;
            background-color: #fff;
            cursor: pointer;
            border-radius: 5px;
            margin-right: 5px;
            transition: background-color 0.3s, color 0.3s, border-color 0.3s;
        }
        .filter-buttons button:hover{
            background-color: #f2f2f2;
        }
        .filter-buttons button.active {background-color: #007bff; color: white; border-color: #007bff; }

        /* --- Pagination Styles --- */
        .pagination-wrapper {
            grid-column: 1 / -1; /* 그리드의 전체 너비를 차지하도록 설정 */
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px 0;
            margin-top: 30px;
        }

        .pagination-container {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 20px; /* 페이지 목록과 이동 폼 사이의 간격 */
        }

        .pagination {
            display: flex;
            align-items: center;
            gap: 5px; /* 페이지 번호 사이의 간격 */
        }

        .pagination a {
            display: block;
            padding: 8px 12px;
            text-decoration: none;
            color: #333;
            background-color: #fff;
            border: 1px solid #ddd;
            border-radius: 4px;
            transition: background-color 0.3s, color 0.3s;
        }

        .pagination a:hover {
            background-color: #f0f0f0;
        }

        /* 현재 페이지를 나타내는 .active 스타일 */
        .pagination .active a {
            background-color: #007bff;
            color: white;
            border-color: #007bff;
            font-weight: bold;
        }

        /* 이전/다음 버튼 */
        .pagination div:first-child a,
        .pagination div:last-child a {
            font-weight: bold;
        }

        /* 페이지 이동 폼 스타일 */
        .goto-form {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .goto-form input[type="number"] {
            width: 60px;
            padding: 8px;
            border: 1px solid #ccc;
            border-radius: 4px;
            text-align: center;
        }

        .goto-form button {
            padding: 8px 15px;
            border: none;
            background-color: #007bff;
            color: white;
            border-radius: 4px;
            cursor: pointer;
            transition: background-color 0.3s;
        }

        .goto-form button:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>

<c:set var="orderGroup" value="${requestScope.orderGroup}"/>
<c:set var="orderMap" value="${requestScope.orderMap}"/>
<c:set var="productMap" value="${requestScope.productMap}"/>

<h2>판매자 주문 상품 목록</h2>
<br/>

<div class="filter-buttons">
    <button onclick="filterOrders('0')" data-status="0">진행중</button>
    <button onclick="filterOrders('1')" data-status="1">완료된 주문</button>
    <button onclick="filterOrders('2')" data-status="2">취소된 주문</button>
</div>

<!-- 배송 상태 세부 필터 (진행중일 때만 표시) -->
<c:if test="${empty param.searchType || param.searchType == '0'}">
    <div class="filter-buttons sub-filter">
        <button onclick="filterByDeliveryStatus('')" data-deli-status="">전체</button>
        <button onclick="filterByDeliveryStatus('0')" data-deli-status="0">배송전</button>
        <button onclick="filterByDeliveryStatus('1')" data-deli-status="1">배송중</button>
        <button onclick="filterByDeliveryStatus('2')" data-deli-status="2">배송완료</button>
    </div>
</c:if>

<c:if test="${empty orderGroup}">
    <p>주문된 상품이 없습니다.</p>
</c:if>

<c:forEach var="entry" items="${orderGroup}">
    <c:set var="or_idx" value="${entry.key}"/>
    <c:set var="orderItems" value="${entry.value}"/>
    <c:set var="order" value="${orderMap[or_idx]}"/>
    <div class="order-card" data-status="${orderItems[0].oi_status}" onclick="detail('${order.or_idx}')">
        <div class="order-header">
            <h4>주문 번호: ${order.or_idx}</h4>
            <p>주문 날짜: ${order.or_date} | 주문 상태:
                <c:choose>
                    <c:when test="${orderItems[0].oi_status == '0'}">
                        <c:choose>
                            <c:when test="${orderItems[0].oi_deli_status == '0'}">배송전</c:when>
                            <c:when test="${orderItems[0].oi_deli_status == '1'}">배송중</c:when>
                            <c:when test="${orderItems[0].oi_deli_status == '2'}">배송완료</c:when>
                            <c:otherwise>처리중</c:otherwise>
                        </c:choose>
                    </c:when>
                    <c:when test="${orderItems[0].oi_status == '1'}">완료된 주문</c:when>
                    <c:when test="${orderItems[0].oi_status == '2'}">취소된 주문</c:when>
                    <c:otherwise>알 수 없는 주문</c:otherwise>
                </c:choose>
                | 요청 사항: ${order.or_options}</p>
        </div>

        <div class="order-items-container">
            <c:forEach var="orderItem" items="${orderItems}">
                <c:set var="product" value="${productMap[orderItem.oi_pd_idx]}"/>
                <div class="order-item">
                    <c:if test="${not empty product.pd_img_url}">
                        <img src="${request.getContextPath()}/product_img/${product.pd_img_url}"
                             alt="${product.pd_name}" class="product-image"/>
                    </c:if>
                    <c:if test="${empty product.pd_img_url}">
                        <img src="${request.getContextPath()}/img/no_image.png" alt="No Image"
                             class="product-image"/>
                    </c:if>

                    <div class="item-details">
                        <h3>${product.pd_name}</h3>
                        <p>가격: ${product.pd_price}원</p>
                        <p>수량: ${orderItem.oi_size}</p>
                        <p>사이즈: ${orderItem.oi_label}</p>
                        <p>색상: ${orderItem.oi_color}</p>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>
</c:forEach>
<div class="pagination-wrapper">
    <div class="pagination-container">
        <div class="pagination">
            <%-- [이전] 버튼 --%>
            <c:if test="${paging.nowPage > 1}">
                <c:url var="prevPageUrl" value="/Controller">
                    <c:param name="type" value="orderView"/>
                    <c:param name="page" value="${paging.nowPage - 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                    <c:param name="deli_status" value="${param.deli_status}"/>
                </c:url>
                <div><a href="${prevPageUrl}">&lt; 이전</a></div>
            </c:if>

            <%-- [<<] 이전 블록 버튼 --%>
            <c:if test="${paging.startPage > 1}">
                <c:url var="prevBlockUrl" value="/Controller">
                    <c:param name="type" value="orderView"/>
                    <c:param name="page" value="${paging.startPage - 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                    <c:param name="deli_status" value="${param.deli_status}"/>
                </c:url>
                <div><a href="${prevBlockUrl}">&lt;&lt;</a></div>
            </c:if>

            <%-- 페이지 번호 목록 --%>
            <c:forEach var="i" begin="${paging.startPage}" end="${paging.endPage}">
                <c:url var="pageUrl" value="/Controller">
                    <c:param name="type" value="orderView"/>
                    <c:param name="page" value="${i}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                    <c:param name="deli_status" value="${param.deli_status}"/>
                </c:url>
                <div class="${paging.nowPage == i ? 'active' : ''}">
                    <a href="${pageUrl}">${i}</a>
                </div>
            </c:forEach>

            <%-- [>>] 다음 블록 버튼 --%>
            <c:if test="${paging.endPage < paging.totalPage}">
                <c:url var="nextBlockUrl" value="/Controller">
                    <c:param name="type" value="orderView"/>
                    <c:param name="page" value="${paging.endPage + 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                    <c:param name="deli_status" value="${param.deli_status}"/>
                </c:url>
                <div><a href="${nextBlockUrl}">&gt;&gt;</a></div>
            </c:if>

            <%-- [다음] 버튼 --%>
            <c:if test="${paging.nowPage < paging.totalPage}">
                <c:url var="nextPageUrl" value="/Controller">
                    <c:param name="type" value="orderView"/>
                    <c:param name="page" value="${paging.nowPage + 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                    <c:param name="deli_status" value="${param.deli_status}"/>
                </c:url>
                <div><a href="${nextPageUrl}">다음 &gt;</a></div>
            </c:if>
        </div>

        <%--페이지 이동 기능--%>
        <form class="goto-form" method="get" action="/Controller">
            <input type="hidden" name="type" value="orderView"/>
            <input type="hidden" name="searchType" value="${param.searchType}"/>
            <input type="hidden" name="deli_status" value="${param.deli_status}"/>
            <input type="number" name="page" min="1" max="${paging.totalPage}" value="${paging.nowPage}" />
            <span>/ <fmt:formatNumber value="${paging.totalPage}" type="number" maxFractionDigits="0" /></span>
            <button type="submit">이동</button>
        </form>
    </div>
</div>
<form action="/Controller" method="post" name="detailForm">
    <input type="hidden" name="type" value="orderDetail"/>
    <input type="hidden" name="or_idx"/>
</form>
<script>
    function filterOrders(status) {
        const urlParams = new URLSearchParams(window.location.search);
        urlParams.set('searchType', status);
        urlParams.set('page', '1');
        // 주문 상태를 변경하면 세부 배송 상태 필터는 초기화한다.
        urlParams.delete('deli_status');

        if (!urlParams.has('type')) {
            urlParams.set('type', 'orderView');
        }
        window.location.href = window.location.pathname + '?' + urlParams.toString();
    }

    function filterByDeliveryStatus(deli_status) {
        const urlParams = new URLSearchParams(window.location.search);
        urlParams.set('searchType', '0'); // 진행중 상태는 고정
        urlParams.set('deli_status', deli_status);
        urlParams.set('page', '1');

        if (!urlParams.has('type')) {
            urlParams.set('type', 'orderView');
        }
        window.location.href = window.location.pathname + '?' + urlParams.toString();
    }

    function detail(or_idx) {
        let form = document.forms['detailForm'];
        form.or_idx.value = or_idx;
        form.submit();
    }

    // 페이지 로드 시 URL 파라미터에 따라 활성 버튼 설정
    document.addEventListener('DOMContentLoaded', function() {
        const urlParams = new URLSearchParams(window.location.search);
        const currentSearchType = urlParams.get('searchType') || '0';
        const currentDeliStatus = urlParams.get('deli_status') || '';

        // 메인 필터 버튼 활성화
        document.querySelectorAll('.filter-buttons:not(.sub-filter) button').forEach(button => {
            button.classList.remove('active');
            if (button.getAttribute('data-status') === currentSearchType) {
                button.classList.add('active');
            }
        });

        // 세부 필터 버튼 활성화 (진행중 상태일 때만)
        if (currentSearchType === '0') {
            document.querySelectorAll('.sub-filter button').forEach(button => {
                button.classList.remove('active');
                if (button.getAttribute('data-deli-status') === currentDeliStatus) {
                    button.classList.add('active');
                }
            });
        }
    });
</script>
</body>
</html>