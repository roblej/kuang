
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>쿠폰</title>
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.14.1/themes/base/jquery-ui.css">
    <link rel="stylesheet" href="../css/MyPage/MyCoupon.css"/>
</head>
<style>
    .loading {
        text-align: center;
        padding: 20px;
        color: #666;
    }
    .end-message {
        text-align: center;
        padding: 20px;
        color: #888;
        font-style: italic;
    }
</style>

<body>
<jsp:include page="/template/header.jsp"/>

<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <div class="box">
            <div id="content_title">
                <h1>쿠폰</h1>
            </div>

            <h3>나의 쿠폰</h3>
            <div id="couponContainer" class="coupon-list">
                <!-- Coupons will be rendered here by JavaScript -->
            </div>
            <div id="loading" class="loading" style="display:none;">로딩 중...</div>
            <div id="endOfList" class="end-message" style="display:none;">모든 쿠폰을 불러왔습니다</div>
        </div>
    </div>
</div>
<jsp:include page="/template/footer.jsp"/>

</body>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://code.jquery.com/ui/1.14.1/jquery-ui.js"></script>
<script>
    // JSP list를 JS 배열로 안전하게 변환
    let allCoupons = [
        <c:forEach var="coupon" items="${couponlist}" varStatus="s">
        {
            p_type: "${fn:escapeXml(coupon.p_type != null ? coupon.p_type : '0')}",
            p_discount_value: "${fn:escapeXml(coupon.p_discount_value != null ? coupon.p_discount_value : '')}",
            p_name: "${fn:escapeXml(coupon.p_name != null ? coupon.p_name : '')}",
            p_min_price: "${fn:escapeXml(coupon.p_min_price != null ? coupon.p_min_price : '')}",
            p_text: `<pre>${fn:escapeXml(coupon.p_text != null ? coupon.p_text : '')}</pre>`,
            cp_expire_date: "${fn:escapeXml(coupon.cp_expire_date != null ? coupon.cp_expire_date : '')}"
        }<c:if test="${!s.last}">,</c:if>
        </c:forEach>
    ];

    let container = document.getElementById('couponContainer');
    let loadingDiv = document.getElementById('loading');
    let endDiv = document.getElementById('endOfList');
    let start = 0;
    let perPage = 4;
    let isLoading = false;

    function renderCoupons() {
        if (start >= allCoupons.length || isLoading) {
            if (start >= allCoupons.length && endDiv.style.display === 'none') {
                endDiv.style.display = 'block';
            }
            return;
        }

        isLoading = true;
        loadingDiv.style.display = 'block';

        setTimeout(() => {
            let end = Math.min(start + perPage, allCoupons.length);

            for (let i = start; i < end; i++) {
                let coupon = allCoupons[i];
                let couponCard = document.createElement('div');
                couponCard.className = 'coupon-card';
                couponCard.innerHTML =
                    '<div class="info-row between" style="margin-left: 10px">' +
                    //쿠폰 p_type이 1이면 원 0이면 %로 나오게 바꿔야함
                        '<div class="p_discount_value">' + coupon.p_discount_value + (coupon.p_type == 1 ? '원' : '%') + '</div>' +
                        '<hr style="background:#8a8a8a1a;height:1px;border:0;"/>' +
                        '<div class="p_name">' + coupon.p_name + '</div>' +
                        '<div class="p_min_price">' + coupon.p_min_price + '원 이상 사용 가능</div>' +
                        '<div class="p_text">' + coupon.p_text + '</div>' +
                        '<div class="expire">' + coupon.cp_expire_date + '까지</div>' +
                    '</div>';
                container.appendChild(couponCard);
            }

            start = end;
            isLoading = false;
            loadingDiv.style.display = 'none';

            if (start >= allCoupons.length) {
                endDiv.style.display = 'block';
            }
        }, 500);
    }

    renderCoupons();

    let scrollTimeout;
    window.addEventListener('scroll', () => {
        if (scrollTimeout) {
            clearTimeout(scrollTimeout);
        }

        scrollTimeout = setTimeout(() => {
            if (window.innerHeight + window.scrollY >= document.documentElement.scrollHeight * 0.6) {
                renderCoupons();
            }
        }, 100);
    });
</script>
</html>