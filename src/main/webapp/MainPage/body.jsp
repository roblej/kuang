<%--
  BODY 상품 테이블
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>Main Page</title>
    <link rel="stylesheet" href="<c:url value="/css/style.css"/>">
    <link rel="stylesheet" href="<c:url value="/css/MainPage.css"/>">
    <link rel="stylesheet" href="<c:url value="/css/mainpage_body.css"/>">
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
</head>
<body>
<div>
    <jsp:include page="../template/header.jsp" /> <%-- header --%>
    <jsp:include page="banner.jsp" /> <%-- banner --%>
    <!-- Quick Category Navigation -->
    <div class="category-quick-nav">
        <ul class="category-list">
            <li>
                <a href="<c:url value='/Controller?type=getAllpd'/>" class="async-loader" id="default">
                    <img src="<c:url value='../img/img.png'/>" alt="all"/>
                    <span>전체상품</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=BestSeller'/>" class="async-loader">
                    <img src="<c:url value='../img/crown.webp'/>" alt="RANK" style="padding: 35px 33px"/>
                    <span>랭킹</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=getUpperPd&ct_upper=ACC'/>" class="async-loader">
                    <img src="<c:url value='../img/ACC.webp'/>" alt="ACC"/>
                    <span>악세사리</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=getUpperPd&ct_upper=BOTTOM'/>" class="async-loader">
                    <img src="<c:url value='../img/BOTTOM.webp'/>" alt="BOTTOM"/>
                    <span>하의</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=getUpperPd&ct_upper=OUTWEAR'/>" class="async-loader">
                    <img src="<c:url value='../img/OUTWEAR.webp'/>" alt="OUTWEAR"/>
                    <span>아우터</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=getUpperPd&ct_upper=SHOES'/>" class="async-loader">
                    <img src="<c:url value='../img/shooes.webp'/>" alt="SHOES"/>
                    <span>신발</span>
                </a>
            </li>
            <li>
                <a href="<c:url value='/Controller?type=getUpperPd&ct_upper=TOP'/>" class="async-loader">
                    <img src="<c:url value='../img/TOP.webp'/>" alt="TOP"/>
                    <span>상의</span>
                </a>
            </li>
        </ul>
    </div>

    <div id="main-content-area">
        <%-- 각 상품들의 정보를 view 화면에서 보여줄 div --%>
    </div>

</div>
<jsp:include page="../template/footer.jsp" /> <%-- footer --%>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
$(document).ready(function() {
    let isLoading = false; // AJAX 요청 상태를 추적하는 플래그

    // 컨텐츠를 비동기적으로 로드하고 표시하는 함수
    function loadAjaxContent(url, contentArea) {
        if (isLoading) {
            console.log("Already loading content. Request ignored.");
            return; // 이미 로딩 중이면 함수를 종료
        }
        isLoading = true; // 로딩 시작
        // 로딩 메시지 표시
        contentArea.html('<p style="text-align:center; font-size: 1.2em; padding: 50px;">Loading products...</p>');
        console.log("loadAjaxContent called for URL: " + url);

        $.ajax({
            url: url,
            type: 'GET',
            success: function(response) {
                console.log("AJAX Success. Response received for URL: " + url);
                let tempDiv = $('<div>').html(response);

                // HTML 컨텐츠와 스크립트를 분리하여 추출
                let newContent = tempDiv.find('.main');
                // ID가 "-logic"으로 끝나는 스크립트를 찾습니다.
                let scriptContent = tempDiv.find('script[id$="-logic"]').html();

                if (newContent.length > 0) {
                    // HTML 컨텐츠 삽입
                    contentArea.html(newContent.html());
                    console.log("Content area updated.");

                    // 스크립트 실행
                    if (scriptContent) {
                        let newScript = document.createElement('script');
                        newScript.text = scriptContent;
                        document.body.appendChild(newScript).parentNode.removeChild(newScript);
                        console.log("Logic script executed.");
                    } else {
                        console.error("Error: Could not find a script with ID ending in '-logic' in response.");
                    }
                } else {
                    console.error("Error: Could not find '.main' in response.");
                    contentArea.html('<p style="text-align:center;">상품을 불러오는데 실패했습니다. (응답 컨텐츠 분석 오류)</p>');
                }
            },
            error: function(xhr, status, error) {
                console.error("AJAX Error:", status, error);
                console.error("Response Text:", xhr.responseText);
                contentArea.html('<p style="text-align:center;">상품을 불러오는 중 오류가 발생했습니다. (서버 오류)</p>');
            },
            complete: function() {
                isLoading = false; // 로딩 완료
                console.log("AJAX request finished. isLoading set to false.");
            }
        });
    }

    // document에 이벤트 리스너를 위임하여, 클래스가 .async-loader인 링크의 클릭을 처리
    $(document).on('click', '.async-loader', function(e) {
        e.preventDefault(); // 링크의 기본 동작(페이지 이동)을 막습니다.
        console.log(".async-loader clicked. Handling event.");
        const url = $(this).attr('href');
        const contentArea = $('#main-content-area');
        loadAjaxContent(url, contentArea);
    });

    // 초기 컨텐츠 로드
    console.log("Document ready. Attempting to trigger #default click.");
    if ($("#default").length > 0) {
        $("#default").click();
        console.log("#default click triggered.");
    } else {
        console.error("#default element not found!");
    }
});
</script>
</body>
</html>