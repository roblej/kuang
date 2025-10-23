<%--
  BODY 상품 테이블
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>Main Page</title>
    <link rel="stylesheet" href="<c:url value="/css/style.css"/>">
    <link rel="stylesheet" href="<c:url value="/css/MainPage.css"/>">
    <link rel="stylesheet" href="<c:url value="/css/mainpage_body.css"/>">
    <link rel="stylesheet" href="/css/MyPage/MyPage.css"/>
    <link rel="stylesheet" href="<c:url value='/css/search.css'/>">
</head>
<style>
    .main{
        max-width: 1300px!important;
    }
</style>
<body>
<div>
    <jsp:include page="/template/header.jsp"/>
    <%-- header --%>
</div>
<div class="search-modal-container">
    <div class="search_container">
        <div class="search_wrap">
            <div class="search_area">
                <input class="input_search" type="text" placeholder="브랜드, 상품, 프로필, 태그 등" title="검색창" value="${query}"/>
                <button class="btn_search_delete" style="display: none;">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                        <circle cx="12" cy="12" r="10" fill="#F4F4F4"></circle>
                        <path fill="#222" fill-opacity=".8" fill-rule="evenodd"
                              d="m10.94 12-3.47 3.47 1.06 1.06L12 13.06l3.47 3.47 1.06-1.06L13.06 12l3.47-3.47-1.06-1.06L12 10.94 8.53 7.47 7.47 8.53 10.94 12z"
                              clip-rule="evenodd"></path>
                    </svg>
                </button>
            </div>
            <button class="btn_close">취소</button>
        </div>
    </div>
</div>
<div class="main">
    <h2 class="list-title">검색 결과</h2>

    <div class="filter-container">
        <button id="filterBtn" class="filter-button">필터</button>
        <div id="selectedFilters" class="selected-filters-display"></div>
    </div>

    <div id="productContainer" class="product-container">
        <%-- Products will be dynamically added here. --%>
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

<!-- Modal Structure -->
<div id="filterModal" class="modal filter-side-panel">
    <div class="modal-content">
        <div class="modal-header">
            <h3 id="modalTitle"></h3>
            <span class="close-button">&times;</span>
        </div>
        <div id="modalBody" class="modal-body">
            <%-- Filter options will be dynamically added here. --%>
        </div>
        <div class="modal-footer">
            <button id="resetFilter" class="modal-button reset-button">초기화</button>
            <button id="applyFilter" class="modal-button apply-button">적용</button>
        </div>
    </div>
</div>

<jsp:include page="/template/footer.jsp"/>
<%-- footer --%>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    $(document).ready(function () {
        // 컨텐츠를 비동기적으로 로드하고 표시하는 함수 (기존 로직 유지)
        function loadAjaxContent(url, contentArea) {
            contentArea.html('<p style="text-align:center; font-size: 1.2em; padding: 50px;">Loading products...</p>');
            $.ajax({
                url    : url,
                type   : 'GET',
                success: function (response) {
                    console.log("AJAX Success. Response received for URL: " + url);
                    let tempDiv = $('<div>').html(response);
                    let newContent = tempDiv.find('.main');
                    let scriptContent = tempDiv.find('script[id$="-logic"]').html();
                    if (newContent.length > 0) {
                        contentArea.html(newContent.html());
                        if (scriptContent) {
                            let newScript = document.createElement('script');
                            newScript.text = scriptContent;
                            document.body.appendChild(newScript).parentNode.removeChild(newScript);
                        } else {
                            console.error("Error: Could not find a script with ID ending in '-logic' in response.");
                        }
                    } else {
                        console.error("Error: Could not find '.main' in response.");
                        contentArea.html('<p style="text-align:center;">상품을 불러오는데 실패했습니다. (응답 컨텐츠 분석 오류)</p>');
                    }
                },
                error  : function (xhr, status, error) {
                    console.error("AJAX Error:", status, error);
                    console.error("Response Text:", xhr.responseText);
                    contentArea.html('<p style="text-align:center;">상품을 불러오는 중 오류가 발생했습니다. (서버 오류)</p>');
                }
            });
        }

        // document에 이벤트 리스너를 위임하여, 클래스가 .async-loader인 링크의 클릭을 처리
        $(document).on('click', '.async-loader', function (e) {
            e.preventDefault(); // 링크의 기본 동작(페이지 이동)을 막습니다.
            const url = $(this).attr('href');
            const contentArea = $('#main-content-area');
            loadAjaxContent(url, contentArea);
        });
    });

    const searchInput = document.querySelector('.input_search');
    if (searchInput) {
        searchInput.addEventListener('keydown', function(event) {
            if (event.key === 'Enter') {
                const query = event.target.value;
                location.href = '../Controller?type=searchProduct&query=' + query;
            }
        });
    }

    (function () {
        const bestSellerProducts = [
            <c:forEach var="p" items="${ar}" varStatus="s">
            {
                pd_idx: "${fn:escapeXml(p.pd_idx)}",
                pd_brand: "${fn:escapeXml(p.pd_brand_name)}",
                pd_name: "${fn:escapeXml(p.pd_name)}",
                pd_price: ${p.pd_price},
                pd_img_url: "${fn:escapeXml(p.pd_img_url)}",
                pd_ct_lower: "${fn:escapeXml(p.pd_ct_lower)}",
                stockList: [
                    <c:forEach var="stock" items="${p.stockList}" varStatus="vs">
                    {
                        st_color: "${fn:escapeXml(stock.st_color)}",
                        st_label: "${fn:escapeXml(stock.st_label)}"
                    }<c:if test="${!vs.last}">, </c:if>
                    </c:forEach>
                ]
            }<c:if test="${!s.last}">, </c:if>
            </c:forEach>
        ];

        let filteredProducts = bestSellerProducts;
        const container = document.getElementById('productContainer');
        const loadingDiv = document.getElementById('loading');
        const endDiv = document.getElementById('endOfList');
        let start = 0;
        const perPage = 10;
        let isLoading = false;

        // --- Main Filter State ---
        let selectedCategories = new Set();
        let selectedColors = new Set();
        let selectedSizes = new Set();

        // --- Modal's Temporary Filter State ---
        let tempSelectedCategories = new Set();
        let tempSelectedColors = new Set();
        let tempSelectedSizes = new Set();

        // --- Modal Elements ---
        const filterBtn = document.getElementById('filterBtn');
        const modal = document.getElementById('filterModal');
        const modalTitle = document.getElementById('modalTitle');
        const modalBody = document.getElementById('modalBody');
        const closeModalBtn = document.querySelector('.close-button');
        const applyFilterBtn = document.getElementById('applyFilter');
        const resetFilterBtn = document.getElementById('resetFilter');

        function formatPrice(price) {
            return new Intl.NumberFormat('ko-KR').format(price);
        }

        function renderProducts() {
            if (start >= filteredProducts.length || isLoading) {
                if (start >= filteredProducts.length) endDiv.style.display = 'block';
                return;
            }
            isLoading = true;
            loadingDiv.style.display = 'block';
            setTimeout(() => {
                try {
                    const end = Math.min(start + perPage, filteredProducts.length);
                    for (let i = start; i < end; i++) {
                        const p = filteredProducts[i];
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
                            </a>`;
                        container.appendChild(productCard);
                    }
                    start = end;
                } catch (e) {
                    console.error("Error rendering products:", e);
                    container.innerHTML = '<p style="text-align:center;">상품 렌더링 중 오류가 발생했습니다.</p>';
                } finally {
                    isLoading = false;
                    loadingDiv.style.display = 'none';
                    if (start >= filteredProducts.length) endDiv.style.display = 'block';
                }
            }, 500);
        }

        function openModal() {
            // Initialize temporary state from main state
            tempSelectedCategories = new Set(selectedCategories);
            tempSelectedColors = new Set(selectedColors);
            tempSelectedSizes = new Set(selectedSizes);

            modalTitle.textContent = '필터 선택';
            populateAllFilterOptionsInModal();
            modal.classList.add('open');
        }

        function closeModal() {
            modal.classList.remove('open');
        }

        function populateAllFilterOptionsInModal() {
            modalBody.innerHTML = ''; // Clear it once.

            // --- Category Section ---
            const categoryHeader = document.createElement('h4');
            categoryHeader.textContent = '카테고리';
            const categoryContainer = document.createElement('div');
            categoryContainer.className = 'filter-options-group';

            const categories = getUniqueOptions('category');
            categories.forEach(cat => {
                categoryContainer.appendChild(createCheckboxOption('category', cat, tempSelectedCategories.has(cat)));
            });

            modalBody.appendChild(categoryHeader);
            modalBody.appendChild(categoryContainer);

            // --- Color Section ---
            const colorHeader = document.createElement('h4');
            colorHeader.textContent = '색상';
            const colorContainer = document.createElement('div');
            colorContainer.className = 'filter-options-group';

            const colors = getUniqueOptions('color');
            colors.forEach(col => {
                colorContainer.appendChild(createCheckboxOption('color', col, tempSelectedColors.has(col)));
            });

            modalBody.appendChild(colorHeader);
            modalBody.appendChild(colorContainer);

            // --- Size Section ---
            const sizeHeader = document.createElement('h4');
            sizeHeader.textContent = '사이즈';
            const sizeContainer = document.createElement('div');
            sizeContainer.className = 'filter-options-group';

            const sizes = getUniqueOptions('size');
            sizes.forEach(sz => {
                sizeContainer.appendChild(createCheckboxOption('size', sz, tempSelectedSizes.has(sz)));
            });

            modalBody.appendChild(sizeHeader);
            modalBody.appendChild(sizeContainer);
        }

        function getUniqueOptions(type) {
            const uniqueOptions = new Set();
            bestSellerProducts.forEach(p => {
                if (type === 'category' && p.pd_ct_lower) {
                    uniqueOptions.add(p.pd_ct_lower);
                } else if (type === 'color') {
                    p.stockList.forEach(s => { if (s.st_color) uniqueOptions.add(s.st_color); });
                } else if (type === 'size') {
                    p.stockList.forEach(s => { if (s.st_label) uniqueOptions.add(s.st_label); });
                }
            });
            return Array.from(uniqueOptions).sort();
        }

        function createCheckboxOption(type, value, isChecked) {
            const label = document.createElement('label');
            label.className = 'filter-checkbox-option';
            const checkbox = document.createElement('input');
            checkbox.type = 'checkbox';
            checkbox.name = type;
            checkbox.value = value;
            checkbox.checked = isChecked;
            label.appendChild(checkbox);
            label.appendChild(document.createTextNode(value));

            // When checkbox changes, update the temporary state
            checkbox.addEventListener('change', () => {
                let targetSet;
                if (type === 'category') targetSet = tempSelectedCategories;
                else if (type === 'color') targetSet = tempSelectedColors;
                else if (type === 'size') targetSet = tempSelectedSizes;

                if (checkbox.checked) {
                    targetSet.add(value);
                } else {
                    targetSet.delete(value);
                }
            });

            return label;
        }

        function applyModalSelection() {
            // Commit temporary state to main state
            selectedCategories = new Set(tempSelectedCategories);
            selectedColors = new Set(tempSelectedColors);
            selectedSizes = new Set(tempSelectedSizes);

            closeModal();
            filterProducts();
        }

        function resetModalSelection() {
            // Clear main state
            selectedCategories.clear();
            selectedColors.clear();
            selectedSizes.clear();

            // Re-filter and close
            filterProducts();
            closeModal();
        }

        function filterProducts() {
            filteredProducts = bestSellerProducts.filter(p => {
                const categoryMatch = selectedCategories.size === 0 || selectedCategories.has(p.pd_ct_lower);
                const colorMatch = selectedColors.size === 0 || p.stockList.some(s => selectedColors.has(s.st_color));
                const sizeMatch = selectedSizes.size === 0 || p.stockList.some(s => selectedSizes.has(s.st_label));
                return categoryMatch && colorMatch && sizeMatch;
            });

            container.innerHTML = '';
            start = 0;
            endDiv.style.display = 'none';
            updateSelectedFiltersDisplay();
            renderProducts();
        }

        function updateSelectedFiltersDisplay() {
            const displayContainer = document.getElementById('selectedFilters');
            displayContainer.innerHTML = '';

            selectedCategories.forEach(value => addTag(displayContainer, 'category', value));
            selectedColors.forEach(value => addTag(displayContainer, 'color', value));
            selectedSizes.forEach(value => addTag(displayContainer, 'size', value));
        }

        function addTag(container, type, value) {
            const tag = document.createElement('div');
            tag.className = 'selected-filter-tag';
            tag.innerHTML = `\${value} <span class="remove-tag" data-type="\${type}" data-value="\${value}">&times;</span>`;
            container.appendChild(tag);

            tag.querySelector('.remove-tag').addEventListener('click', (e) => {
                const typeToRemove = e.target.dataset.type;
                const valueToRemove = e.target.dataset.value;

                if (typeToRemove === 'category') selectedCategories.delete(valueToRemove);
                if (typeToRemove === 'color') selectedColors.delete(valueToRemove);
                if (typeToRemove === 'size') selectedSizes.delete(valueToRemove);
                filterProducts();
            });
        }

        // --- Event Listeners ---
        filterBtn.addEventListener('click', openModal);

        closeModalBtn.addEventListener('click', closeModal);
        applyFilterBtn.addEventListener('click', applyModalSelection);
        resetFilterBtn.addEventListener('click', resetModalSelection);
        window.addEventListener('click', (event) => {
            if (event.target === modal) closeModal();
        });

        let scrollTimeout;
        window.addEventListener('scroll', () => {
            if (scrollTimeout) clearTimeout(scrollTimeout);
            scrollTimeout = setTimeout(() => {
                if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 200) {
                    renderProducts();
                }
            }, 100);
        });

        // Initial Load
        if (bestSellerProducts.length > 0) {
            filterProducts();
        } else {
            container.innerHTML = '<p style="text-align:center; padding: 20px;">표시할 상품이 없습니다.</p>';
            loadingDiv.style.display = 'none';
        }
    })();

    $('.btn_close').on('click', function() {
        $('.input_search').val('');
    });
</script>
</body>
</html>