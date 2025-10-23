<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>리뷰 및 Q&A 관리</title>
    <style>
        h2 {
            color: #333;
        }

        .filter-buttons {
            margin-bottom: 20px;
        }

        .filter-buttons .filter-btn {
            padding: 10px 20px;
            cursor: pointer;
            border: 1px solid #ccc;
            background-color: #fff;
            border-radius: 5px;
            margin-right: 5px;
            font-size: 16px;
            transition: background-color 0.3s, color 0.3s;
        }

        .filter-buttons .filter-btn.active {
            background-color: #007bff;
            color: white;
            border-color: #007bff;
        }

        .filter-buttons .filter-btn:hover {
            background-color: #f2f2f2;
        }

        .comment-card {
            display: block;
            background-color: #fff;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
            margin-bottom: 20px;
        }

        .comment-header {
            border-bottom: 1px solid #eee;
            padding-bottom: 10px;
            margin-bottom: 15px;
        }

        .comment-header h4 {
            margin: 0;
            font-size: 18px;
            color: #333;
        }

        .comment-header p {
            margin: 5px 0 0;
            font-size: 14px;
            color: #666;
        }

        .comment-body {
            margin-bottom: 15px;
            line-height: 1.6;
        }

        .oneto-section button {
            padding: 8px 15px;
            border: 1px solid #007bff;
            background-color: transparent;
            color: #007bff;
            border-radius: 5px;
            cursor: pointer;
            transition: background-color 0.3s, color 0.3s;
        }

        .oneto-section button:hover {
            background-color: #007bff;
            color: white;
        }

        /* 답글 스타일 */
        .oneto-container {
            margin-left: 40px;
            margin-top: 15px;
            border-left: 3px solid #e0e0e0;
            padding-left: 15px;
        }

        .oneto-card {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            background-color: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 10px;
        }

        .oneto-content {
            flex-grow: 1;
            margin-right: 15px;
        }

        .oneto-buttons {
            display: flex;
            gap: 5px;
            flex-shrink: 0;
        }

        .oneto-buttons button {
            padding: 8px 15px;
            border: 1px solid #ccc;
            background-color: #fff;
            color: #333;
            border-radius: 5px;
            cursor: pointer;
            transition: background-color 0.3s, color 0.3s;
        }

        .oneto-buttons button:hover {
            background-color: #f2f2f2;
        }

        .oneto-buttons .delete {
            border-color: #dc3545;
            color: #dc3545;
        }

        .oneto-buttons .delete:hover {
            background-color: #dc3545;
            color: white;
        }

        .oneto-header {
            font-size: 0.9em;
            font-weight: bold;
            color: #555;
            margin-bottom: 5px;
        }

        .oneto-body {
            font-size: 1em;
            color: #333;
        }

        /* 다이얼로그(모달) 스타일 */
        .dialog-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 1000;
        }

        .dialog-box {
            background-color: #fff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
            width: 500px;
            max-width: 90%;
            position: relative;
        }

        .dialog-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding-bottom: 15px;
            margin-bottom: 20px;
        }

        .dialog-header h3 {
            margin: 0;
        }

        .dialog-close-btn {
            font-size: 24px;
            font-weight: bold;
            cursor: pointer;
            border: none;
            background: none;
        }

        .dialog-body .original-comment {
            background-color: #f9f9f9;
            border-radius: 5px;
            padding: 15px;
            margin-bottom: 20px;
        }

        .dialog-body textarea {
            width: calc(100% - 22px);
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 4px;
            resize: vertical;
        }

        .dialog-footer {
            text-align: right;
            margin-top: 20px;
        }

        .dialog-footer button {
            padding: 10px 20px;
            background-color: #28a745;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }

        .dialog-footer button:hover {
            background-color: #218838;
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

        .modal-images {
            margin-bottom: 15px;
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        .modal-images img {
            max-width: 200px;
            max-height: 200px;
            border-radius: 5px;
            border: 1px solid #ddd;
            cursor: pointer;
        }
    </style>
</head>
<body>
<div>
    <h2>1대1 문의 관리</h2>
    <div class="filter-buttons">
        <%--        <button class="filter-btn active" onclick="filterComments('all', this)">전체</button>--%>
        <button class="filter-btn" onclick="filterComments('20', this)" data-status="20">서비스</button>
        <button class="filter-btn" onclick="filterComments('30', this)" data-status="30">회원정보</button>
    </div>
</div>

<div></div>

<c:choose>
    <c:when test="${empty requestScope.commList}">
        <div class="comment-card">
            <p>등록된 1:1 문의가 없습니다.</p>
        </div>
    </c:when>
    <c:otherwise>
        <c:forEach var="comm" items="${requestScope.commList}">
            <div class="comment-card" data-category="${comm.cm_category}">
                <div class="comment-header">
                    <h4>${comm.pd_name}</h4>
                    <p>
                        작성자: ${comm.mb_name} | 작성일: ${comm.cm_date}
                    </p>
                </div>
                <div class="comment-body">${comm.cm_content}</div>

                    <%-- 이미지 존재 여부 표시 및 데이터 저장 --%>
                <c:if test="${not empty comm.cm_img_url and comm.cm_img_url ne '[]'}">
                    <div class="image-indicator" style="margin-top: 10px;">
                        <small style="color: #888;">[이미지]</small>
                    </div>
                    <div id="images-${comm.cm_idx}" style="display:none;">${fn:escapeXml(comm.cm_img_url)}</div>
                </c:if>

                <!-- 답글 표시 영역 -->
                <c:if test="${not empty requestScope.recommMap[comm.cm_idx]}">
                    <div class="oneto-container">
                        <c:forEach var="recomm" items="${requestScope.recommMap[comm.cm_idx]}">
                            <div class="oneto-card">
                                <div class="oneto-content">
                                    <div class="oneto-header">답변 작성자: ${recomm.rc_ad_idx} | 작성일: ${recomm.rc_date}</div>
                                    <div class="oneto-body">${recomm.rc_comment}</div>
                                </div>
                                <div class="oneto-buttons">
                                    <button class="rewrite" onclick="rewrite(this, ${recomm.rc_idx})">수정</button>
                                    <button class="delete" onclick="del(${recomm.rc_idx})">삭제</button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:if>

                <div class="oneto-section">
                    <div id="content-${comm.cm_idx}" style="display:none;">${fn:escapeXml(comm.cm_content)}</div>
                    <button onclick="openReplyDialog('${comm.cm_idx}', '${comm.cm_category}')">
                        <c:choose>
                            <c:when test="${comm.cm_category == '20'}">답글 달기</c:when>
                            <c:otherwise>답변 달기</c:otherwise>
                        </c:choose>
                    </button>
                </div>
            </div>
        </c:forEach>
    </c:otherwise>
</c:choose>
<!-- 답글 다이얼로그 -->
<div id="onetoDialog" class="dialog-overlay">
    <div class="dialog-box">
        <div class="dialog-header">
            <h3 id="dialogTitle">답글 작성</h3>
            <button class="dialog-close-btn" onclick="closeReplyDialog()">&times;</button>
        </div>
        <form id="onetoForm" action="/Controller" method="post" name="onetoForm">
            <input type="hidden" name="type" value="reOneTo"/>
            <input type="hidden" name="type2"/>
            <input type="hidden" name="rc_idx">
            <input type="hidden" name="searchType" value="${param.searchType}">
            <input type="hidden" name="page" value="${param.page}">
            <div class="dialog-body">
                <p><strong>원문 내용:</strong></p>
                <div id="originalCommentContent" class="original-comment"></div>
                <div id="modalImageContainer" class="modal-images"></div>
                <input type="hidden" id="parentIdxInput" name="cm_idx">
                <textarea id="onetoContentTextarea" name="oneto_content" rows="5" placeholder="내용을 입력하세요..."></textarea>
            </div>
            <div class="dialog-footer">
                <button type="button" onclick="send()">등록</button>
            </div>
        </form>
    </div>
</div>
<div class="pagination-wrapper">
    <div class="pagination-container">
        <div class="pagination">
            <%-- [이전] 버튼 --%>
            <c:if test="${paging.nowPage > 1}">
                <c:url var="prevPageUrl" value="/Controller">
                    <c:param name="type" value="onetomanage"/>
                    <c:param name="page" value="${paging.nowPage - 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                </c:url>
                <div><a href="${prevPageUrl}">&lt; 이전</a></div>
            </c:if>

            <%-- [<<] 이전 블록 버튼 --%>
            <c:if test="${paging.startPage > 1}">
                <c:url var="prevBlockUrl" value="/Controller">
                    <c:param name="type" value="onetomanage"/>
                    <c:param name="page" value="${paging.startPage - 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                </c:url>
                <div><a href="${prevBlockUrl}">&lt;&lt;</a></div>
            </c:if>

            <%-- 페이지 번호 목록 --%>
            <c:forEach var="i" begin="${paging.startPage}" end="${paging.endPage}">
                <c:url var="pageUrl" value="/Controller">
                    <c:param name="type" value="onetomanage"/>
                    <c:param name="page" value="${i}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                </c:url>
                <div class="${paging.nowPage == i ? 'active' : ''}">
                    <a href="${pageUrl}">${i}</a>
                </div>
            </c:forEach>

            <%-- [>>] 다음 블록 버튼 --%>
            <c:if test="${paging.endPage < paging.totalPage}">
                <c:url var="nextBlockUrl" value="/Controller">
                    <c:param name="type" value="onetomanage"/>
                    <c:param name="page" value="${paging.endPage + 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                </c:url>
                <div><a href="${nextBlockUrl}">&gt;&gt;</a></div>
            </c:if>

            <%-- [다음] 버튼 --%>
            <c:if test="${paging.nowPage < paging.totalPage}">
                <c:url var="nextPageUrl" value="/Controller">
                    <c:param name="type" value="onetomanage"/>
                    <c:param name="page" value="${paging.nowPage + 1}"/>
                    <c:param name="searchType" value="${param.searchType}"/>
                </c:url>
                <div><a href="${nextPageUrl}">다음 &gt;</a></div>
            </c:if>
        </div>

        <%--페이지 이동 기능--%>
        <form class="goto-form" method="get" action="/Controller">
            <input type="hidden" name="type" value="onetomanage"/>
            <input type="hidden" name="searchType" value="${param.searchType}"/>
            <input type="number" name="page" min="1" max="${paging.totalPage}" value="${paging.nowPage}"/>
            <span>/ <fmt:formatNumber value="${paging.totalPage}" type="number" maxFractionDigits="0"/></span>
            <button type="submit">이동</button>
        </form>
    </div>
</div>
<script>
    function send() {
        document.onetoForm.submit();
    }

    function del(idx) {
        if (confirm("정말 삭제하시겠습니까?")) {
            document.onetoForm.type.value = "updateoneto"
            document.onetoForm.rc_idx.value = idx
            document.onetoForm.type2.value = 1
            document.onetoForm.submit()
        }
    }
    function rewrite(button, idx) {
        const card = button.closest('.oneto-card');
        const text = card.querySelector('.oneto-body').innerText;

        document.getElementById('dialogTitle').innerText = '답글 수정';
        document.getElementById('originalCommentContent').style.display = 'none';
        document.querySelector('.dialog-body p').style.display = 'none';
        document.getElementById('onetoContentTextarea').value = text;

        const form = document.onetoForm;
        form.type.value = 'updateoneto';
        form.rc_idx.value = idx;
        form.type2.value = 0;

        const footerButton = document.querySelector('.dialog-footer button');
        footerButton.innerText = '수정 완료';
        footerButton.onclick = () => form.submit();

        dialog.style.display = 'flex';
    }

    const filterButtons = document.querySelectorAll('.filter-buttons button');

    function filterComments(category) {
        const urlParams = new URLSearchParams(window.location.search);
        urlParams.set('searchType', category); // 클릭된 상태를 searchType으로 설정
        urlParams.set('page', '1'); // 필터 변경 시 페이지를 1로 초기화

        // 'type' 파라미터가 없으면 'onetomanage'로 설정 (기본값)
        if (!urlParams.has('type')) {
            urlParams.set('type', 'onetomanage');
        }

        window.location.href = window.location.pathname + '?' + urlParams.toString();
    }

    const dialog = document.getElementById('onetoDialog');

    function openReplyDialog(parentIdx, category) {
        const originalContent = document.getElementById('content-' + parentIdx).textContent;
        console.log("test")
        document.getElementById('dialogTitle').innerText = (category === '20' ? '답글' : '답변') + ' 작성';
        document.getElementById('originalCommentContent').style.display = 'block';
        document.querySelector('.dialog-body p').style.display = 'block';
        document.getElementById('originalCommentContent').innerText = originalContent;
        document.getElementById('parentIdxInput').value = parentIdx;
        document.getElementById('onetoContentTextarea').value = '';
        document.getElementById('onetoContentTextarea').placeholder = (category === '20' ? '답글' : '답변') + '을 입력하세요...';

        // --- 이미지 처리 로직 추가 ---
        const imageContainer = document.getElementById('modalImageContainer');
        imageContainer.innerHTML = ''; // 이전 이미지 초기화
        const imageDataEl = document.getElementById('images-' + parentIdx);

        if (imageDataEl) {
            let imagePathsStr = imageDataEl.textContent.trim();
            console.log('Found image data element. Raw content:', imagePathsStr);

            let imagePaths = [];
            if (imagePathsStr) {
                try {
                    // cm_img_url에 저장된 데이터는 JSON 배열 형식이므로, JSON.parse를 사용해 파싱합니다.
                    imagePaths = JSON.parse(imagePathsStr);
                } catch (e) {
                    // JSON 파싱에 실패할 경우, 단일 이미지 경로로 처리합니다.
                    console.error("Error parsing image paths JSON, treating as single path:", imagePathsStr);
                    imagePaths = [imagePathsStr];
                }
            }

            console.log('Parsed image paths array:', imagePaths);

            if (imagePaths.length > 0 && imagePaths[0]) {
                imagePaths.forEach(path => {
                    if (path) { // 빈 경로가 아닐 경우에만 처리
                        const img = document.createElement('img');
                        // 파싱된 경로는 따옴표를 포함하지 않으므로 바로 사용합니다.
                        img.src = path;
                        img.onclick = () => window.open(img.src, '_blank'); // 클릭 시 새 탭에서 열기
                        console.log('Created image element with src:', img.src);
                        imageContainer.appendChild(img);
                    }
                });
            }
        } else {
            console.log('No image data element found for this comment.');
        }
        // --- 이미지 처리 로직 끝 ---

        const form = document.onetoForm;
        form.type.value = 'reOneTo';

        const footerButton = document.querySelector('.dialog-footer button');
        footerButton.innerText = '등록';
        footerButton.onclick = send;

        dialog.style.display = 'flex';
    }

    function closeReplyDialog() {
        dialog.style.display = 'none';
        document.getElementById('onetoForm').reset();
        document.getElementById('modalImageContainer').innerHTML = ''; // 이미지 컨테이너 초기화
    }

    // 다이얼로그 바깥 영역 클릭 시 닫기
    window.onclick = function (event) {
        if (event.target == dialog) {
            closeReplyDialog();
        }
    }

    // 페이지 로드 시 URL 파라미터에 따라 활성 버튼 설정
    document.addEventListener('DOMContentLoaded', function () {
        const currentSearchType = '${param.searchType}' || '20'; // 서버에서 직접 주입된 파라미터 사용
        console.log('DOMContentLoaded: currentSearchType = ', currentSearchType);

        filterButtons.forEach(button => {
            button.classList.remove('active');
            const buttonStatus = button.getAttribute('data-status');
            console.log('  Button data-status:', buttonStatus, ', matches currentSearchType:', (buttonStatus === currentSearchType));
            if (buttonStatus === currentSearchType) {
                button.classList.add('active');
            }
        });
    });

</script>

</body>
</html>