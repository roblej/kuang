<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>베스트 셀러</title>
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/category.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/MainPage.css'/>">
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
    <style>
        .loading, .end-message, .load_message {
            position: fixed;
            bottom: 20px;
            left: 50%;
            transform: translateX(-50%);
            background-color: rgba(0, 0, 0, 0.8);
            color: white;
            padding: 12px 24px;
            border-radius: 8px;
            font-size: 1em;
            font-weight: 500;
            z-index: 1000;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }
    </style>
</head>
<body>
<jsp:include page="/template/header.jsp" />

<div class="main">
    <h2 class="list-title">베스트 셀러</h2>

    <div id="productContainer" class="product-container">
        <%-- 상품들이 여기에 동적으로 추가됩니다. --%>
    </div>
    <div class="load_message">
        <div id="loading" class="loading" style="display:none;">
            <p>로딩 중...</p>
        </div>
        <div id="endOfList" class="end-message" style="display:none;">
            <p>모든 상품을 불러왔습니다.</p>
        </div>
    </div>
</div>

<jsp:include page="/template/footer.jsp" />

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script id="bestseller-products-logic">
(function() { // 스크립트 전체를 즉시 실행 함수로 감싸서 변수 충돌을 방지합니다.
    // 서버로부터 받은 전체 상품 목록을 JavaScript 배열로 변환
    const bestSellerProducts = [
        <c:forEach var="p" items="${ar}" varStatus="s">
        {
            pd_idx: "${fn:escapeXml(p.pd_idx)}",
            pd_name: "${fn:escapeXml(p.pd_name)}",
            pd_brand: "${fn:escapeXml(p.pd_brand_name)}",
            pd_price: ${p.pd_price},
            pd_img_url: "${fn:escapeXml(p.pd_img_url)}"
        }<c:if test="${!s.last}">,</c:if>
        </c:forEach>
    ];

    // --- 디버깅 코드 시작 ---
    console.log("Best Seller products data received from server:", bestSellerProducts);
    if (bestSellerProducts.length === 0) {
        document.getElementById('productContainer').innerHTML = '<p style="text-align:center; padding: 20px;">표시할 상품이 없습니다.</p>';
        document.getElementById('loading').style.display = 'none'; // 로딩 메시지 숨김
    }
    // --- 디버깅 코드 끝 ---

    const container = document.getElementById('productContainer');
    const loadingDiv = document.getElementById('loading');
    const endDiv = document.getElementById('endOfList');
    let start = 0;
    const perPage = 10; // 한 번에 보여줄 상품 수
    let isLoading = false;

    function formatPrice(price) {
        return new Intl.NumberFormat('ko-KR').format(price);
    }

    function renderProducts() {
        if (start >= bestSellerProducts.length || isLoading) {
            if (start >= bestSellerProducts.length) {
                endDiv.style.display = 'block';
            }
            return;
        }

        isLoading = true;
        loadingDiv.style.display = 'block';

        setTimeout(() => {
            try {
                const end = Math.min(start + perPage, bestSellerProducts.length);

                for (let i = start; i < end; i++) {
                    const p = bestSellerProducts[i];
                    const productCard = document.createElement('div');
                    productCard.className = 'product-card';

                    productCard.innerHTML = `
                        <a href="Controller?type=productDetail&pd_idx=\${p.pd_idx}">
                            <img src="${pageContext.request.contextPath}/product_img/\${p.pd_img_url}" alt="\${p.pd_name}" class="product-image"/>
                            <div class="product-info">
                                <p class="product-brand">\${p.pd_brand}</p>
                                <p class="product-name">\${p.pd_name}</p>
                                <p class="product-price">\${formatPrice(p.pd_price)}원</p>
                            </div>
                        </a>
                    `;
                    container.appendChild(productCard);
                }

                start = end;
            } catch (e) {
                console.error("Error while rendering products:", e);
                container.innerHTML = '<p style="text-align:center;">상품 렌더링 중 오류가 발생했습니다.</p>';
            } finally {
                isLoading = false;
                loadingDiv.style.display = 'none';
                if (start >= bestSellerProducts.length) {
                    endDiv.style.display = 'block';
                }
            }
        }, 500);
    }

    // 스크롤 이벤트 핸들러 (Debouncing 적용)
    let scrollTimeout;
    window.addEventListener('scroll', () => {
        if (scrollTimeout) {
            clearTimeout(scrollTimeout);
        }
        scrollTimeout = setTimeout(() => {
            if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 200) {
                renderProducts();
            }
        }, 100);
    });

    // 초기 상품 로드 (상품이 있을 경우에만)
    if (bestSellerProducts.length > 0) {
        renderProducts();
    }
})();
</script>

</body>
</html>
