<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>상품 목록</title>
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/category.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/MainPage.css'/>">
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
    <style>
        .cls_paging {
            text-align: center;
        }

        .cls_paging .paging {
            list-style: none;
            padding: 0;
            display: inline-block;
        }

        .cls_paging .paging li {
            float: left;
            margin: 0 5px;
        }

        /* .br_button 클래스의 스타일을 상속받으므로, 여기서는 추가적인 스타일을 제거합니다. */
        /* .cls_paging .paging li a { text-decoration: none; color: #333; padding: 5px 10px; border: 1px solid #ddd; } */
        /* .cls_paging .paging li.now { color: #fff; background-color: #337ab7; padding: 5px 10px; border: 1px solid #337ab7; } */
        .brand-container {
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
<jsp:include page="/template/header.jsp"/>
<div id="products_head">
    <h2 class="list-title">
        <c:choose>
            <c:when test="${not empty param.ct_lower}">
                <c:out value="${param.ct_lower}"/>
            </c:when>
            <c:when test="${not empty param.ct_upper}">
                <c:out value="${param.ct_upper}"/>
            </c:when>
            <c:otherwise>
                전체 상품 목록
            </c:otherwise>
        </c:choose>
    </h2>

    <div class="brand-container">
        <button type="button" class="br_button active" data-brand="">all</button>
        <c:forEach var="brand" items="${b_ar}">
            <button type="button" class="br_button" data-brand="${brand.pd_brand_name}">${brand.pd_brand_name}</button>
        </c:forEach>
    </div>
</div>
<div class="main-content-area">

    <div id="product-list-wrapper">
        <div id="product-list-container" class="product-container">
            <%-- Initial Product List --%>
            <c:choose>
                <c:when test="${not empty Pd_ar}">
                    <c:forEach var="product" items="${Pd_ar}">
                        <div class="product-card">
                            <a href="Controller?type=productDetail&pd_idx=${product.pd_idx}">
                                <img src="${request.getContextPath()}/product_img/${product.pd_img_url}"
                                     alt="${product.pd_name}" class="product-image"/>
                                <div class="product-info">
                                    <p class="product-name">${product.pd_name}</p>
                                    <p class="product-price">${product.pd_price}원</p>
                                    <p class="product-likes">관심 <c:out value="${product.pd_zzim}" default="0"/></p>
                                </div>
                            </a>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <p>해당 카테고리에 상품이 없습니다.</p>
                </c:otherwise>
            </c:choose>
        </div>

        <div id="pagination-container">
            <%-- Initial & AJAX Pagination --%>
            <div class="cls_paging">
                    <c:choose>
                        <c:when test="${not empty param.ct_lower}">
                <ol class="paging">
                    <c:if test="${paging.startPage > 1}">
                        <li>
                            <a href="Controller?type=ct_products&ct_lower=${param.ct_lower}&cPage=${paging.startPage - 1}"
                               class="br_button" data-page="${paging.startPage - 1}">&lt;</a></li>
                    </c:if>
                    <c:forEach begin="${paging.startPage}" end="${paging.endPage}" var="p">
                        <c:choose>
                            <c:when test="${p == paging.nowPage}">
                                <li class="now"><a href="#" class="br_button active" data-page="${p}">${p}</a></li>
                            </c:when>
                            <c:otherwise>
                                <li><a href="Controller?type=ct_products&ct_lower=${param.ct_lower}&cPage=${p}"
                                       class="br_button" data-page="${p}">${p}</a></li>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                    <c:if test="${paging.endPage < paging.totalPage}">
                        <li><a href="Controller?type=ct_products&ct_lower=${param.ct_lower}&cPage=${paging.endPage + 1}"
                               class="br_button" data-page="${paging.endPage + 1}">&gt;</a></li>
                    </c:if>
                </ol>
                        </c:when>
                        <c:otherwise>
                            <ol class="paging">
                                <c:if test="${paging.startPage > 1}">
                                    <li>
                                        <a href="Controller?type=ct_products&ct_upper=${param.ct_upper}&cPage=${paging.startPage - 1}"
                                           class="br_button" data-page="${paging.startPage - 1}">&lt;</a></li>
                                </c:if>
                                <c:forEach begin="${paging.startPage}" end="${paging.endPage}" var="p">
                                    <c:choose>
                                        <c:when test="${p == paging.nowPage}">
                                            <li class="now"><a href="#" class="br_button active" data-page="${p}">${p}</a></li>
                                        </c:when>
                                        <c:otherwise>
                                            <li><a href="Controller?type=ct_products&ct_upper=${param.ct_upper}&cPage=${p}"
                                                   class="br_button" data-page="${p}">${p}</a></li>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                                <c:if test="${paging.endPage < paging.totalPage}">
                                    <li><a href="Controller?type=ct_products&ct_upper=${param.ct_upper}&cPage=${paging.endPage + 1}"
                                           class="br_button" data-page="${paging.endPage + 1}">&gt;</a></li>
                                </c:if>
                            </ol>
                        </c:otherwise>
                    </c:choose>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/template/footer.jsp"/>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    function numberWithCommas(number) {
        return number.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    function formatPrices() {
        $('.product-price').each(function () {
            let priceText = $(this).text();
            // '143000원' 에서 '원'을 제거하고 숫자만 가져옴
            let priceNumber = parseInt(priceText.replace('원', '').trim());
            // 쉼표를 추가하고 다시 '원'을 붙임
            $(this).text(numberWithCommas(priceNumber) + '원');
        });
    }

    $(document).ready(function () {

        let currentBrand = '';
        let currentLowerCategory = '${param.ct_lower}';

        formatPrices();

        function loadBrandProducts(brandName, lowerCategory, page) {
            $.ajax({
                url: 'Controller?type=ct_lowerpd',
                type: 'POST',
                data: {
                    pd_brand_name: brandName,
                    pd_ct_lower: lowerCategory,
                    cPage: page
                },
                success: function (response) {
                    let tempDiv = $('<div></div>').html(response);
                    $('#product-list-container').html(tempDiv.find('.product-card'));
                    $('#pagination-container').html(tempDiv.find('.cls_paging'));
                    formatPrices();
                },
                error: function (xhr, status, error) {
                    console.error("AJAX Error: ", status, error);
                    $('#product-list-container').html('<p>상품을 불러오는 중 오류가 발생했습니다.</p>');
                    $('#pagination-container').empty();
                    formatPrices();
                }
            });
        }
        function loadBrandProducts_upper(brandName, upperCategory, page) {
            $.ajax({
                url: 'Controller?type=ct_upperpd',
                type: 'POST',
                data: {
                    pd_brand_name: brandName,
                    ct_upper: upperCategory,
                    cPage: page
                },
                success: function (response) {
                    let tempDiv = $('<div></div>').html(response);
                    $('#product-list-container').html(tempDiv.find('.product-card'));
                    $('#pagination-container').html(tempDiv.find('.cls_paging'));
                    formatPrices();
                },
                error: function (xhr, status, error) {
                    console.error("AJAX Error: ", status, error);
                    $('#product-list-container').html('<p>상품을 불러오는 중 오류가 발생했습니다.</p>');
                    $('#pagination-container').empty();
                    formatPrices();
                }
            });
        }

        // All buttons with .br_button class
        $('.br_button').on('click', function () {
            let brandName = $(this).data('brand');

            // Update active state
            $('.br_button').removeClass('active');
            $(this).addClass('active');
            <c:choose>
            <c:when test="${not empty param.ct_lower}">
            if (brandName === '') {
                // "View All" button clicked
                window.location.href = 'Controller?type=ct_products&ct_lower=' + currentLowerCategory;
            } else {
                // A specific brand button clicked
                currentBrand = brandName;
                loadBrandProducts(currentBrand, currentLowerCategory, 1);
            }
            </c:when>
            <c:when test="${not empty param.ct_upper}">
            if (brandName === '') {
                // "View All" button clicked
                window.location.href = 'Controller?type=ct_products&ct_upper=${param.ct_upper}';
            } else {
                // A specific brand button clicked
                currentBrand = brandName;
                loadBrandProducts_upper(currentBrand, "${param.ct_upper}", 1);
            }
            </c:when>
            <c:otherwise>
            </c:otherwise>
            </c:choose>

        });

        // Delegated event handler for pagination links inside the container
        $('#pagination-container').on('click', 'a', function (e) {
            let brandName = $('.br_button.active').data('brand');
            if (brandName && brandName !== '') {
                e.preventDefault();
                let page = new URLSearchParams($(this).attr('href')).get('cPage') || $(this).data('page');
                loadBrandProducts(brandName, currentLowerCategory, page);
            }
            // If it's a "View All" pagination link, let the default browser navigation happen.
        });
    });
</script>
</body>
</html>
