<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>WishList</title>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css">
    <link rel="stylesheet" href="../css/MyPage/wishList.css">
</head>
<body>
<jsp:include page="/template/header.jsp"/>

<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <h2>찜 목록</h2>
        <div id="wishlistContainer"></div>
        <div id="loading" style="text-align:center; padding:10px; display:none;">로딩 중...</div>
        <div id="endOfList" style="text-align:center; padding:10px; color:#888; display:none;">모든 찜 목록을 불러왔습니다</div>
    </div>
    
</div>

<jsp:include page="/template/footer.jsp" />
</body>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    //전체 찜 목록 - 서버에서 받아옴
    let allWishlist = [
        <c:forEach var="wish" items="${wishlist}" varStatus="s">
        {
            pd_img_url: "${wish.pd_img_url}",
            pd_name: "${wish.pd_name}",
            pd_brand_name: "${wish.pd_brand_name}",
            pd_price: "${wish.pd_price}",
            wi_pd_idx: "${wish.wi_pd_idx}",
            wi_idx: "${wish.wi_idx}"
        }<c:if test="${!s.last}">,</c:if>
        </c:forEach>
    ];

    let container = document.getElementById('wishlistContainer');
    let loadingDiv = document.getElementById('loading'); // 로딩 중 메세지
    let endDiv = document.getElementById('endOfList'); // 모든 목록 끝 메세지
    let start = 0; //현재까지 렌더링된(화면에 띄운) 위치
    let perPage = 6; //한 번에 띄울 개수
    let isLoading = false; // 무한스크롤 중복 실행 방지

    function renderWishlist() { // 찜 목록을 일정 개수씩 그려주는 메소드 == 렌더링 함수
        //얘가 allWishlist 배열에서 data를 하나씩 꺼내고 HTML로 바꿈 -> container안에 붙여줌

        if (start >= allWishlist.length || isLoading) { //로딩중이거나 다 불러왔으면
            if (start >= allWishlist.length && endDiv.style.display === 'none') {
                endDiv.style.display = 'block'; //data 끝 표시
            }
            return; //함수 리턴
        }

        isLoading = true; //로딩 시작 -> 다른 호출 막음
        loadingDiv.style.display = 'block'; // 로딩 중 메세지 출력

        setTimeout(() => { //지연 시간 부여하여 약간 느리게 뜨게끔 함
            //실제 데이터 렌더링
            let end = Math.min(start + perPage, allWishlist.length);

            for (let i = start; i < end; i++) {
                let w = allWishlist[i];

                //찜 목록 카드 생성 (allWishlist에서 꺼내온뒤 -> 마지막에 렌더링해서 container에 append)
                let wishCard = document.createElement('div');
                wishCard.id = 'wish_item';
                wishCard.innerHTML =
                    '<div class="first-container">' +
                    '<div class="left-info">' +
                    '<img src="${pageContext.request.contextPath}/product_img/' + w.pd_img_url + '" alt="' + w.pd_name + '" style="width:88px; height:88px;" />' +
                    '</div>' +
                    '<div class="center-info">' +
                    '<strong>' + w.pd_brand_name + '</strong>' +
                    w.pd_name + '<br/>' +
                    '<strong>' + Number(w.pd_price).toLocaleString() + '</strong><br/>' +
                    '<input type="hidden" value="' + w.wi_pd_idx + '">' +
                    '</div>' +
                    '<div class="right-info">' +
                    '<form action="Controller" method="post">' +
                    '<input type="hidden" name="type" value="WishRemove">' +
                    '<input type="hidden" name="wi_idx" value="' + w.wi_idx + '">' +
                    '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" class="button" onclick="delete_zzim(this.closest(\'form\'), event)">' +
                    '<path fill="#222" d="M3.23 3.602a1 1 0 0 1 1-1h15.54a1 1 0 0 1 1 1v17.92a.4.4 0 0 1-.594.35L12 17.324l-8.176 4.546a.4.4 0 0 1-.594-.35V3.601Z"/>' +
                    '</svg>' +
                    '</form>' +
                    '</div>' +
                    '</div>';

                container.appendChild(wishCard); // 컨테이너에 append (렌더링)

                //상품 구매 상세페이지로 이동하는 이벤트 추가
                wishCard.querySelector('.first-container').addEventListener('click', function () {
                    location.href = 'Controller?type=productDetail&pd_idx=' + w.wi_pd_idx;
                });
            }

            start = end; //다음 시작 위치 업데이트
            isLoading = false; //로딩 끝 -> renderWishlist() 다시 실행 가능
            loadingDiv.style.display = 'none'; //로딩 표시 숨김

            if (start >= allWishlist.length) {
                endDiv.style.display = 'block'; // 끝나면 메세지 띄움
            }
        }, 300);
    }

    //찜 삭제
    function delete_zzim(frm, event) {
        event.stopPropagation(); //카드 클릭 방지 (찜 버튼만 클릭하게끔)
        frm.submit();
    }

    renderWishlist(); //초기 데이터 렌더링

    let scrollTimeout; //무한 스크롤 이벤트
    window.addEventListener('scroll', () => {
        if (scrollTimeout) clearTimeout(scrollTimeout);
        scrollTimeout = setTimeout(() => {
            //스크롤이 맨 아래에 도달하면 다음 아이템카드들 로드해줌
            if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 100) {
                renderWishlist();
            }
        }, 100);
    });
</script>
</html>
