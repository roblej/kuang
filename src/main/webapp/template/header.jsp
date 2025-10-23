<%@ page import="mybatis.vo.CategoryVO" %>
<%@ page import="editor.dao.CategoryDAO" %>
<%@ page import="java.util.List" %>
<%--
    HEADER
--%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %> <%-- JSTL 코어 태그라이브러리 선언 --%>
<%
    if (request.getAttribute("category") == null) {
//        System.out.println("category null!!!!!!!!!!!!!!!!!!!!!!!!");
        List<CategoryVO> c_list = CategoryDAO.geAlltCT();
        request.setAttribute("category", c_list);

        // 디버깅을 위해 콘솔에 출력 (Tomcat Catalina 로그에서 확인 가능)
        if (c_list != null && !c_list.isEmpty()) {
//            System.out.println("header.jsp: 직접 카테고리 데이터 로드됨. 개수: " + c_list.size());
            for (CategoryVO vo : c_list) {
//                System.out.println("  JSP 로드 Upper Category: " + vo.getCt_upper());
            }
        } else {
//            System.out.println("header.jsp: 직접 로드된 카테고리 데이터 없음.");
        }
    } else {
//        System.out.println("header.jsp: 'category' 속성이 이미 존재하여 데이터 로드를 건너뜀.");
    }
%>
<!DOCTYPE html>
<html lang="ko"> <%-- 문서 언어를 한국어로 지정 --%>
<head>
    <meta charset="UTF-8"> <%-- 문자 인코딩 설정 --%>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"> <%-- 반응형 웹을 위한 뷰포트 설정 --%>
    <title>KREMA 헤더 + 배너</title> <%-- 페이지 제목 --%>
    <link rel="stylesheet" href="<c:url value='/css/category.css'/>">
    <link rel="stylesheet" href="<c:url value="/css/banner.css"/>"> <%-- 배너 CSS 연결 --%>
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>"> <%-- 메인 스타일 CSS 연결 --%>
    <link rel="stylesheet" href="<c:url value='/css/modal.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/search.css'/>">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
</head>
<body>
<div class="header"> <%-- 헤더 전체 영역 --%>
    <div class="content-wrapper"> <%-- 메인 너비를 설정하는 새로운 컨테이너 --%>
        <div class="header-inner"> <%-- 헤더 내부 컨텐츠 --%>
            <!-- 좌측: 로고 -->
            <div class="logo"><a style="color:black; text-decoration: none;" href="../Controller"><span class="logo-text">크앙</span></a></div> <%-- 로고 --%>
            <!-- 중앙: 메인 메뉴 -->
            <nav class="main-nav"> <%-- 메인 네비게이션 --%>
                <a href="../Controller" class="main-nav-link active">HOME</a> <%-- HOME 메뉴 --%>
                <a href="${pageContext.request.contextPath}/Controller?type=style" class="main-nav-link">STYLE</a> <%-- STYLE 메뉴 --%>
                <a href="#" class="main-nav-link">SHOP</a> <%-- SHOP 메뉴 --%>
            </nav>
            <!-- 우측: 유틸리티 메뉴 및 아이콘 -->
            <div class="util-nav"> <%-- 유틸리티 네비게이션 --%>
                <!-- 이미지에 맞춰 고객센터, 마이페이지, 검색, 장바구니 아이콘 추가 -->
                <div>
                    <a href="<c:url value='/Controller?type=notice'/>" class="util-link">
<%--                        <img src="<c:url value='../img/notice.png'/>" alt="TOP"/>--%>
                        <i class="fa-solid fa-bullhorn"></i>
                        <span>공지</span>
                    </a>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/Controller?type=faqlist" class="util-link">
                        <i class="fa-regular fa-question-circle"></i>
                        <span>고객지원</span>
                    </a>
                </div>
                <div>
                    <span class="icon-btn" id="search-btn" title="검색">
                        <i class="fa-solid fa-magnifying-glass"></i>
                    </span>
                    <span>검색</span>
                </div>
                    <c:if test="${not empty sessionScope.mb_name}">
                <div>
                    <form id=cartForm class="util-link" method="post" action="<c:url value='/Controller'/>">
                        <input type="hidden" name="type" value="cart"/>
                        <input type="hidden" name="mb_idx" value="${sessionScope.mb_idx}">
                        <i class="fa-solid fa-cart-shopping" onclick="document.getElementById('cartForm').submit();" style="cursor: pointer"></i>
                    </form>
                    <span>장바구니</span>
                </div>
                    </c:if>

                <%-- 세션에 닉네임이 없는 경우 (로그아웃 상태) --%>
                <c:if test="${empty sessionScope.mb_name}">
                    <div>
                        <a href="/Controller?type=goLogin" id="login-area" class="util-link">
                            <i class="fa-solid fa-right-to-bracket"></i>
                            <span>로그인</span>
                        </a>
                    </div>
                </c:if>

                <%-- 세션에 닉네임이 있는 경우 (로그인 상태) --%>
                <c:if test="${not empty sessionScope.mb_name}">
                    <div>
                        <a href="/Controller?type=MyLogin&target=MyPage" class="util-link">
                            <i class="fa-solid fa-user-check"></i>
                            <span>${sessionScope.mb_name}</span>
                        </a>
                    </div>
                    <div>
                        <a href="/Controller?type=logout" class="util-link">
                            <i class="fa-solid fa-right-from-bracket"></i>
                            <span>로그아웃</span>
                        </a>
                    </div>
                </c:if>
            </div>
        </div>
    </div> <%-- .content-wrapper 끝 --%>
    <!-- 2차 카테고리 메뉴 -->
    <div class="sub-nav-container hidden"style="display: none"> <%-- 서브 네비게이션의 전체 너비를 위한 새로운 컨테이너 --%>
        <div class="content-wrapper"> <%-- 메인 너비를 설정하는 새로운 컨테이너 --%>
            <nav id="sub-nav" class="sub-nav"> <%-- 서브 네비게이션 --%>
                <%--            <a href="<c:url value='/Controller?type=BestSeller'/>" class="sub-nav-link async-loader">랭킹</a> &lt;%&ndash; 랭킹 &ndash;%&gt;--%>
                <%--            <a href="#" class="sub-nav-link">이벤트</a> &lt;%&ndash; 이벤트 &ndash;%&gt;--%>
                <div class="sub-nav-link hidden" id="category_menu">
                    <%-- category 속성이 있는지, 비어있지 않은지 확인하는 조건 추가 --%>
                    <c:if test="${not empty category}">
                        <c:forEach var="upper" items="${category}">
                            <div class="menu">
                                <li class="dropdown">
                                    <a href="Controller?type=ct_products&ct_upper=${upper.ct_upper}">${upper.ct_upper}</a>
                                    <ul class="submenu">
                                        <c:forEach var="lower" items="${upper.lowerList}">
                                            <li>
                                                <a href="Controller?type=ct_products&ct_lower=${lower.ct_lower}">
                                                        ${lower.ct_lower}
                                                </a>
                                            </li>
                                        </c:forEach>
                                    </ul>
                                </li>
                            </div> <%-- <div class="upper-category"> 닫는 태그 추가 --%>
                        </c:forEach>
                    </c:if>
                    <%-- category 속성이 없거나 비어있는 경우 디버깅 메시지 출력 --%>
                    <c:if test="${empty category}">
                        <p style="color: red; margin-left: 20px;">카테고리 데이터를 찾을 수 없습니다. 데이터베이스 연결 및 DAO를 확인하세요.</p>
                    </c:if>
                </div>
            </nav>
        </div> <%-- .content-wrapper 끝 --%>
    </div> <%-- .sub-nav-container 끝 --%>
</div> <%-- .header 끝 --%>

<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script>
    $(document).ready(function () {
        const $shopLink = $('.main-nav a:contains("SHOP")');
        const $categoryBar = $('.sub-nav-container');

        const $shopArea = $shopLink.add($categoryBar);

        // setTimeout을 관리하기 위한 변수
        let hideTimer;

        $shopArea.hover(
            function() { // 마우스를 올렸을 때
                // 숨기려는 타이머가 있다면 취소 (깜빡임 방지)
                clearTimeout(hideTimer);
                $categoryBar.stop(true, true).fadeIn(100);
            },
            function() { // 마우스를 내렸을 때
                // 바로 숨기지 않고, 0.2초 후에 숨기도록 예약
                hideTimer = setTimeout(function() {
                    $categoryBar.stop(true, true).fadeOut(100);
                }, 100); // 200ms = 0.2초
            }
        );

    });

    document.getElementById('search-btn').addEventListener('click', function() {
        // Create modal overlay
        const modalOverlay = document.createElement('div');
        modalOverlay.className = 'modal-overlay';

        // Create modal content container
        const modalContent = document.createElement('div');
        modalContent.className = 'modal-content';

        // Fetch search.jsp content
        fetch('../Controller?type=searchProduct&action=display')
            .then(response => response.text())
            .then(html => {
                modalContent.innerHTML = html;

                // Add close button
                const closeBtn = document.createElement('button');
                closeBtn.className = 'modal-close-btn';
                closeBtn.innerHTML = '&times;';
                closeBtn.onclick = function() {
                    // Add 'closing' class to trigger fade-out animation
                    modalOverlay.classList.remove('open');
                    // Remove from DOM after animation finishes
                    setTimeout(() => {
                        if (document.body.contains(modalOverlay)) {
                            document.body.removeChild(modalOverlay);
                        }
                    }, 300); // Should match animation duration
                };

                modalContent.prepend(closeBtn);
                modalOverlay.appendChild(modalContent);
                document.body.appendChild(modalOverlay);

                // Add event listener to the close button inside the loaded content
                const internalCloseBtn = modalContent.querySelector('.btn_close');
                if (internalCloseBtn) {
                    internalCloseBtn.addEventListener('click', function() {
                        //이너텍스트 삭제
                        modalContent.querySelector('.input_search').value = "";
                    });
                }

                const searchInput = modalContent.querySelector('.input_search');
                if (searchInput) {
                    searchInput.addEventListener('keydown', function(event) {
                        if (event.key === 'Enter') {
                            const query = event.target.value;
                            location.href = '../Controller?type=searchProduct&query=' + query;
                        }
                    });
                }

                // Use requestAnimationFrame to ensure the element is in the DOM
                // before adding the 'open' class to trigger the transition.
                requestAnimationFrame(() => {
                    modalOverlay.classList.add('open');
                });
            });
    });
</script>
</body>
</html>
