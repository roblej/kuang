<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>MyQnA</title>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css">
    <link rel="stylesheet" href="../css/MyPage/MyQnA.css">
</head>
<body>
<jsp:include page="/template/header.jsp"/>

<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <h2>문의 내역</h2>

        <!-- 탭 메뉴 -->
        <div class="tab-menu">
            <button class="tab-btn active" data-tab="product">상품 문의</button>
            <button class="tab-btn" data-tab="general">기타 문의</button>
        </div>

        <!-- 주문상품 문의 탭 -->
        <div id="productTab" class="tab-content active">
            <div id="productContainer"></div>
            <div id="productLoading" class="loading-msg" style="display:none;">로딩 중...</div>
            <div id="productEnd" class="end-msg" style="display:none;">모든 주문상품 문의를 불러왔습니다</div>
        </div>

        <!-- 기타 문의 탭 -->
        <div id="generalTab" class="tab-content">
            <div id="generalContainer"></div>
            <div id="generalLoading" class="loading-msg" style="display:none;">로딩 중...</div>
            <div id="generalEnd" class="end-msg" style="display:none;">모든 기타 문의를 불러왔습니다</div>
        </div>
    </div>
</div>

<jsp:include page="/template/footer.jsp" />
</body>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<!-- 서버 데이터를 JS 리터럴로 주입 (escapeXml="false" 필수) -->
<script>
    window.productQnAlist = <c:out value="${productQnAListJson}" escapeXml="false" />;
    window.generalQnAlist = <c:out value="${generalQnAListJson}" escapeXml="false" />;

    if (!Array.isArray(window.productQnAlist)) window.productQnAlist = [];
    if (!Array.isArray(window.generalQnAlist)) window.generalQnAlist = [];

    // 전역 컨텍스트 경로 (JS에서 CTX 사용)
    window.CTX = '<c:out value="${pageContext.request.contextPath}" />';
</script>

<!-- 캐시 깨기 위해 버전 쿼리 -->
<script src="../js/MyPage_my_QnA.js?v=2"></script>
</html>
