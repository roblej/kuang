<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <title>스타일</title>
    <link rel="stylesheet" href="../css/stylesheet.css">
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
    <jsp:include page="../template/header.jsp"/>

    <div class="style-container">
        <h1>스타일</h1>
        <div id="styleGridContainer" class="style-grid grid">
            <div class="grid-sizer"></div>
            <%-- 스타일 아이템들이 여기에 동적으로 추가됩니다. --%>
        </div>
        <div>
            <div id="loading" class="loading" style="display:none;">
                <p class="load_message">로딩 중...</p>
            </div>
            <div id="endOfList" class="end-message" style="display:none;">
                <p>모든 스타일을 불러왔습니다.</p>
            </div>
        </div>
    </div>

    <!-- 모달 구조 -->
    <div id="styleModal" class="modal">
        <div class="modal-content">
            <span class="close-button">&times;</span>
            <div class="modal-body">
                <h2 id="modalUsername"></h2>
                <div id="modalImageContainer"></div>
                <p id="modalFullContent"></p>
                <div id="modalProductInfo"></div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://unpkg.com/masonry-layout@4/dist/masonry.pkgd.min.js"></script>
    <script src="https://unpkg.com/imagesloaded@5/imagesloaded.pkgd.min.js"></script>
    <script id="style-infinite-scroll-logic">
        (function() {
            const allStyles = <c:choose>
                <c:when test="${not empty styleListJson and styleListJson ne 'null'}">
                    ${styleListJson}
                </c:when>
                <c:otherwise>
                    []
                </c:otherwise>
            </c:choose>;

            console.log("--- DEBUGGING STYLE.JSP ---");
            console.log("styleListJson from JSP is:", '${styleListJson}');
            console.log("Initialized allStyles variable:", allStyles);
            console.log("Length of allStyles:", allStyles ? allStyles.length : "null or undefined");
            console.log("--- END DEBUGGING ---");

            if (allStyles.length === 0) {
                document.getElementById('styleGridContainer').innerHTML = '<p style="text-align:center; padding: 20px;">표시할 스타일이 없습니다.</p>';
                return;
            }

            const container = document.getElementById('styleGridContainer');
            const loadingDiv = document.getElementById('loading');
            const endDiv = document.getElementById('endOfList');
            let start = 0;
            const perPage = 10;
            let isLoading = false;
            let hasShownEndOfList = false; // New flag

            // Masonry 인스턴스 초기화
            const msnry = new Masonry(container, {
                itemSelector: '.style-item',
                columnWidth: '.grid-sizer',
                percentPosition: true,
                gutter: 20
            });

            function renderStyles() {
                if (isLoading) {
                    return;
                }

                if (start >= allStyles.length) {
                    if (!hasShownEndOfList) { // Only show if not already shown
                        endDiv.style.display = 'block';
                        setTimeout(() => {
                            endDiv.style.display = 'none';
                        }, 500);
                        hasShownEndOfList = true;
                    }
                    return;
                }

                isLoading = true;
                loadingDiv.style.display = 'block';

                setTimeout(() => {
                    try {
                        const end = Math.min(start + perPage, allStyles.length);
                        const fragment = document.createDocumentFragment();
                        let newItems = [];

                        for (let i = start; i < end; i++) {
                            const style = allStyles[i];
                            const styleItem = document.createElement('div');
                            styleItem.className = 'style-item grid-item';
                            styleItem.dataset.fullContent = style.cm_content;
                            styleItem.dataset.username = style.authorName;
                            styleItem.dataset.image = style.cm_img_url;
                            styleItem.dataset.cmOiIdx = style.cm_oi_idx;
                            console.log(style.cm_img_url)
                            styleItem.innerHTML = 
                                '<div class="style-header">' +
                                    '<span class="username">' + style.authorName + '</span>' +
                                '</div>' +
                                '<img src="${pageContext.request.contextPath}' + style.firstCmImgUrl + '" alt="스타일 이미지" class="style-img">' +
                                '<div class="style-content line-clamp-2">' +
                                    style.cm_content +
                                '</div>';
                            fragment.appendChild(styleItem);
                            newItems.push(styleItem);
                        }

                        container.appendChild(fragment);

                        // Wait for images to load before laying out
                        imagesLoaded( newItems, function() {
                          msnry.appended(newItems);
                          msnry.layout();
                        });
                        
                        start = end;

                    } catch (e) {
                        console.error("Error while rendering styles:", e);
                        container.innerHTML = '<p style="text-align:center;">스타일 렌더링 중 오류가 발생했습니다.</p>';
                    } finally {
                        isLoading = false;
                        loadingDiv.style.display = 'none';
                        // This part is no longer needed here as the check is at the beginning
                        // if (start >= allStyles.length) {
                        //     endDiv.style.display = 'block';
                        //     setTimeout(() => {
                        //         endDiv.style.display = 'none';
                        //     }, 500);
                        // }
                    }
                }, 500);
            }

            let scrollTimeout;
            window.addEventListener('scroll', () => {
                if (scrollTimeout) {
                    clearTimeout(scrollTimeout);
                }
                scrollTimeout = setTimeout(() => {
                    if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 200) {
                        renderStyles();
                    }
                }, 100);
            });

            renderStyles();
        })();
    </script>
    <script src="../js/style.js"></script>
</body>
</html>