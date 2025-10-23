<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>Title</title>
<style>
    .form-row {
        margin-bottom: 20px;
        grid-column: 1 / -1;
    }
    .form-row form {
        display: flex;
        /*flex-direction: column;*/
        align-items: flex-start;
        gap: 10px;
    }
    .form-line {
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .form-row label {
        font-weight: bold;
        color: #333;
    }
    .form-row select, .form-row input[type="text"] {
        padding: 8px 12px;
        border: 1px solid #ccc;
        border-radius: 4px;
        font-size: 14px;
        min-width: 150px;
    }
    .form-row button {
        padding: 10px 20px;
        border: none;
        background-color: #007bff;
        color: white;
        border-radius: 4px;
        cursor: pointer;
        font-size: 14px;
    }
    .form-row button:hover {
        background-color: #0056b3;
    }
    .card {
        background-color: #fff;
        border-radius: 12px;
        padding: 20px;
        box-shadow: 0 1px 6px rgba(0, 0, 0, 0.05);
        display: flex; /* Flexbox 적용 */
        flex-direction: column; /* 기본 방향을 세로로 설정 */
        align-items: flex-start; /* 아이템들을 시작점에 정렬 */
        margin-bottom: 20px; /* 카드 간 간격 */
    }

    .card:hover {
        background-color: #f2f2f2;
    }

    .product-main-info {
        display: flex; /* 이미지와 상품 정보를 가로로 배치 */
        width: 100%; /* 부모 너비에 맞춤 */
        margin-bottom: 15px; /* 재고 정보와의 간격 */
    }

    .product-image-container {
        flex-shrink: 0; /* 이미지 컨테이너가 줄어들지 않도록 */
        margin-right: 20px; /* 이미지와 정보 사이 간격 */
    }

    .product-image-container img {
        width: 150px; /* 이미지 크기 조정 */
        height: 150px; /* 이미지 크기 조정 */
        border-radius: 8px; /* 이미지 모서리 둥글게 */
        object-fit: cover; /* 이미지 비율 유지하며 채우기 */
    }

    .product-details {
        flex-grow: 1; /* 남은 공간을 채우도록 확장 */
        text-align: left; /* 텍스트 왼쪽 정렬 */
    }

    .product-details h3 {
        margin-top: 0;
        margin-bottom: 8px;
        font-size: 18px;
        color: #333;
    }

    .product-details p {
        font-size: 15px;
        color: #555;
        margin-bottom: 5px;
    }

    .stock-info {
        width: 100%; /* 재고 정보는 카드 전체 너비 사용 */
        border-top: 1px solid #eee; /* 상단 구분선 */
        padding-top: 15px;
        text-align: left; /* 텍스트 왼쪽 정렬 */
        display: flex; /* Flexbox 적용 */
        flex-wrap: wrap; /* 공간 부족 시 줄 바꿈 */
        gap: 10px; /* 재고 항목 간 간격 */
    }

    .stock-info h4 {
        width: 100%; /* 제목은 한 줄 전체 사용 */
        margin-top: 0;
        margin-bottom: 10px;
        font-size: 16px;
        color: #444;
    }

    .stock-info p {
        font-size: 14px;
        color: #666;
        margin: 0; /* 기본 마진 제거 */
        padding: 5px 10px; /* 패딩 추가 */
        border: 1px solid #ddd; /* 테두리 추가 */
        border-radius: 5px; /* 모서리 둥글게 */
        white-space: nowrap; /* 텍스트 줄 바꿈 방지 */
    }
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
<body>

<div class="form-row">
    <form action="/Controller" method="post">
        <input type="hidden" name="type" value="sellerProductView">
        <div class="form-line">
            <label for="parentCategory">상위 카테고리:</label>
            <select name="parentCategory" id="parentCategory">
                <option value="">선택하세요</option>
                <c:forEach var="upper" items="${cvo}" varStatus="vs">
                    <option value="${upper.ct_upper}" ${upper.ct_upper == param.parentCategory ? 'selected' : ''}>${upper.ct_upper}</option>
                </c:forEach>
            </select>
            <label for="subCategory">하위 카테고리:</label>
            <select name="subCategory" id="subCategory">
                <option value="">상위 카테고리를 선택하세요</option>
            </select>
        </div>
        <div class="form-line">
            <label for="searchName">상품명 : </label>
            <input type="text" name="searchName" id="searchName" value="${param.searchName}"/>
            <button type="submit">검색</button>
        </div>
    </form>
</div>
<c:set var="ar" value="${requestScope.ar}" scope="page"/>
<c:if test="${empty ar}">
    <p>검색 결과가 없습니다.</p>
</c:if>
<c:forEach var="cvo" items="${ar}" varStatus="vs">
    <div class="card" onclick="detail('${cvo.pd_idx}')">
        <div class="product-main-info">
            <div class="product-image-container">
                <img src="${request.getContextPath()}/product_img/${cvo.pd_img_url}" alt="${cvo.pd_name}"/>
                <script>console.log("${request.getContextPath()}/product_img/${cvo.pd_img_url}")</script>
            </div>
            <div class="product-details">
                <h3>상품명 : ${cvo.pd_name}</h3>
                <p>가격 : ${cvo.pd_price}</p>
                <p>등록일 : ${cvo.pd_date}</p>
            </div>
        </div>
        <div class="stock-info">
            <c:choose>
                <c:when test="${not empty cvo.stockList}">
                    <c:forEach var="stock" items="${cvo.stockList}">
                        <p <c:if test="${stock.st_stock<3}"> style="color: red"</c:if>> ${stock.st_color} / ${stock.st_label} : ${stock.st_stock}개</p>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <p>재고 정보 없음</p>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</c:forEach>
<div class="pagination-wrapper">
    <div class="pagination-container">
        <div class="pagination">
            <%-- [이전] 버튼 --%>
            <c:if test="${paging.nowPage > 1}">
                <c:url var="prevPageUrl" value="/Controller">
                    <c:param name="type" value="sellerProductView"/>
                    <c:param name="page" value="${paging.nowPage - 1}"/>
                    <c:param name="parentCategory" value="${param.parentCategory}"/>
                    <c:param name="subCategory" value="${param.subCategory}"/>
                    <c:param name="searchName" value="${param.searchName}"/>
                </c:url>
                <div><a href="${prevPageUrl}">&lt; 이전</a></div>
            </c:if>

            <%-- [<<] 이전 블록 버튼 --%>
            <c:if test="${paging.startPage > 1}">
                <c:url var="prevBlockUrl" value="/Controller">
                    <c:param name="type" value="sellerProductView"/>
                    <c:param name="page" value="${paging.startPage - 1}"/>
                    <c:param name="parentCategory" value="${param.parentCategory}"/>
                    <c:param name="subCategory" value="${param.subCategory}"/>
                    <c:param name="searchName" value="${param.searchName}"/>
                </c:url>
                <div><a href="${prevBlockUrl}">&lt;&lt;</a></div>
            </c:if>

            <%-- 페이지 번호 목록 --%>
            <c:forEach var="i" begin="${paging.startPage}" end="${paging.endPage}">
                <c:url var="pageUrl" value="/Controller">
                    <c:param name="type" value="sellerProductView"/>
                    <c:param name="page" value="${i}"/>
                    <c:param name="parentCategory" value="${param.parentCategory}"/>
                    <c:param name="subCategory" value="${param.subCategory}"/>
                    <c:param name="searchName" value="${param.searchName}"/>
                </c:url>
                <div class="${paging.nowPage == i ? 'active' : ''}">
                    <a href="${pageUrl}">${i}</a>
                </div>
            </c:forEach>

            <%-- [>>] 다음 블록 버튼 --%>
            <c:if test="${paging.endPage < paging.totalPage}">
                <c:url var="nextBlockUrl" value="/Controller">
                    <c:param name="type" value="sellerProductView"/>
                    <c:param name="page" value="${paging.endPage + 1}"/>
                    <c:param name="parentCategory" value="${param.parentCategory}"/>
                    <c:param name="subCategory" value="${param.subCategory}"/>
                    <c:param name="searchName" value="${param.searchName}"/>
                </c:url>
                <div><a href="${nextBlockUrl}">&gt;&gt;</a></div>
            </c:if>

            <%-- [다음] 버튼 --%>
            <c:if test="${paging.nowPage < paging.totalPage}">
                <c:url var="nextPageUrl" value="/Controller">
                    <c:param name="type" value="sellerProductView"/>
                    <c:param name="page" value="${paging.nowPage + 1}"/>
                    <c:param name="parentCategory" value="${param.parentCategory}"/>
                    <c:param name="subCategory" value="${param.subCategory}"/>
                    <c:param name="searchName" value="${param.searchName}"/>
                </c:url>
                <div><a href="${nextPageUrl}">다음 &gt;</a></div>
            </c:if>
        </div>

        <%--페이지 이동 기능--%>
        <form class="goto-form" method="get" action="/Controller">
            <input type="hidden" name="type" value="sellerProductView"/>
            <input type="hidden" name="parentCategory" value="${param.parentCategory}"/>
            <input type="hidden" name="subCategory" value="${param.subCategory}"/>
            <input type="hidden" name="searchName" value="${param.searchName}"/>
            <input type="number" name="page" min="1" max="${paging.totalPage}" value="${paging.nowPage}" />
            <span>/ <fmt:formatNumber value="${paging.totalPage}" type="number" maxFractionDigits="0" /></span>
            <button type="submit">이동</button>
        </form>
    </div>
</div>
<form action="/Controller" method="post" name="ff">
    <input type="hidden" name="type"/>
    <input type="hidden" name="pd_idx"/>
</form>
<script>
    function detail(index) {
        console.log(index);
        document.querySelector('form[name="ff"] input[name="type"]').value = "sellerProductDetail";
        document.querySelector('form[name="ff"] input[name="pd_idx"]').value = index;
        document.forms['ff'].submit();
    }
    // 상위 카테고리 변경 시 하위 카테고리 로드
    $("#parentCategory").change(function() {
        let parentCategory = $(this).val();
        let subCategorySelect = $("#subCategory");
        subCategorySelect.empty(); // 기존 하위 카테고리 제거
        subCategorySelect.append($('<option value="">상위 카테고리를 선택하세요</option>'));

        if (parentCategory) {
            // 서버에서 하위 카테고리 목록을 가져오는 AJAX 요청
            $.ajax({
                url: "/Controller?type=getSubCategories", // 하위 카테고리를 가져올 Controller 경로
                type: "GET",
                data: { ct_upper: parentCategory },
                dataType: "json",
                success: function(data) {
                    $.each(data, function(index, item) {
                        subCategorySelect.append($('<option></option>').val(item.ct_lower).text(item.ct_lower));
                    });
                },
                error: function(xhr, status, error) {
                    console.error("하위 카테고리 로드 실패: " + error);
                }
            });
        }
    });
</script>
</body>
</html>
