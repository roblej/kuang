<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>마이페이지</title>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
    <style>
        .profile-container {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #fff;
            border: 1px solid #eee;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 20px;
            height: 200px;
            position: relative;
        }
        .profile-left { display: flex; align-items: center; }
        .profile-info { font-size: 16px; }
        .profile-info .name { font-weight: bold; margin-bottom: 10px; font-size: 20px; }
        .profile-buttons button {
            border: 1px solid #ddd;
            background-color: #ffffff;
            border-radius: 6px;
            padding: 6px 12px;
            margin-left: 8px;
            cursor: pointer;
        }
        .profile-buttons{ position: relative; bottom: -50%; padding-bottom: 20px; }

        .menu-container {
            display: flex;
            justify-content: space-around;
            background: #fff;
            border: 1px solid #eee;
            border-radius: 12px;
            padding: 20px 0;
        }
        .menu-item { display: flex; flex-direction: column; align-items: center; cursor: pointer; }
        .menu-item img { width: 28px; height: 28px; margin-bottom: 6px; }
        .menu-item span { font-size: 14px; }
        .mb_id{ color: #666666; }
        .email{ margin-bottom: 10px; }

        /* 관심상품 카드 */
        #wishlistContainer {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 20px;
            margin-top: 15px;
        }
        .wish-card {
            border: 1px solid #eee;
            border-radius: 8px;
            background: #fff;
            overflow: hidden;
            cursor: pointer;
        }
        .wish-card:hover { transform: translateY(-5px); }

        .img-box {
            position: relative;
            width: 100%;
            padding-top: 100%; /* 정사각형 비율 */
            overflow: hidden;
        }
        .img-box img {
            position: absolute;
            top:0; left:0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .info-box {
            padding: 10px;
        }
        .info-box .brand { font-size: 13px; font-weight: bold; margin-bottom: 5px; }
        .info-box .name { font-size: 12px; color:#555; margin-bottom: 5px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .info-box .price { font-size: 14px; font-weight: bold; }

        .view-all {
            color: #22222280;
            font-size: 14px;
            text-decoration: none; !important; /*밑줄 없앰*/
        }
    </style>
</head>
<body>
<jsp:include page="/template/header.jsp"/>
<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <!-- 프로필 영역 -->
        <div class="profile-container">
            <div class="profile-left">
                <div class="profile-info">
                    <div class="name"><strong>${user_information.mb_name}</strong></div>
                    <div class="email">${user_information.mb_email}</div>
                    <div class="mb_id">ID: ${user_information.mb_id}</div>
                </div>
            </div>
            <div class="profile-buttons">
                <button onclick="location.href='Controller?type=MyLogin&target=MyProfile'">프로필 관리</button>
            </div>
        </div>

        <!-- 메뉴 버튼 영역 -->
        <div class="menu-container">
            <div class="menu-item">
                <img src="../img/mb_rank.png" alt="판매자 등급">
                <span>${mb_rank} 등급</span>
            </div>
            <div class="menu-item">
                <img src="../img/mb_point.png" alt="포인트">
                <span>${user_information.mb_point} P</span>
            </div>
            <div class="menu-item" onclick="location.href='Controller?type=MyCoupon'">
                <img src="../img/mb_coupon.png" alt="쿠폰">
                <span>쿠폰 ${count}</span>
            </div>
            <div class="menu-item" onclick="location.href='Controller?type=MyReview'">
                <img src="../img/mb_review.png" alt="리뷰">
                <span>리뷰</span>
            </div>
            <div class="menu-item" onclick="location.href='Controller?type=notice'">
                <img src="../img/mb_notice.png" alt="공지사항">
                <span>공지사항</span>
            </div>
        </div>

        <!-- 관심 상품 (wishlist) 영역 -->
        <div style="margin-top:20px;">
            <br/>
            <h3>관심 상품</h3>
            <div style="text-align:right; margin-top:10px;">
                <a href="Controller?type=WishList" class="view-all">더보기 &gt;</a>
            </div>
            <div id="wishlistContainer"></div>
        </div>

    </div>
</div>
<jsp:include page="/template/footer.jsp" />
</body>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    let allWishlist = [
        <c:forEach var="wish" items="${wishlist}" varStatus="s">
        {
            pd_img_url: "${fn:escapeXml(wish.pd_img_url)}",
            pd_name: "${wish.pd_name}",
            pd_brand_name: "${wish.pd_brand_name}",
            pd_price: "${wish.pd_price}",
            wi_pd_idx: "${wish.wi_pd_idx}",
            wi_idx: "${wish.wi_idx}"
        }<c:if test="${!s.last}">,</c:if>
        </c:forEach>
    ];

    let container = document.getElementById('wishlistContainer');
    let perPage = 8; // 카드 4개씩 2줄 = 8개
    let start = 0;

    function renderWishlist() {
        let end = Math.min(start + perPage, allWishlist.length);

        for (let i = start; i < end; i++) {
            let w = allWishlist[i];
            let wishCard = document.createElement('div');
            wishCard.className = 'wish-card';
            wishCard.innerHTML =
                '<div class="img-box">' +
                '<img src="${pageContext.request.contextPath}/product_img/' + w.pd_img_url + '" alt="' + w.pd_name + '">' +
                '</div>' +
                '<div class="info-box">' +
                '<div class="brand">' + w.pd_brand_name + '</div>' +
                '<div class="name">' + w.pd_name + '</div>' +
                '<div class="price">' + Number(w.pd_price).toLocaleString() + '원</div>' +
                '</div>';

            container.appendChild(wishCard);

            // 상품 상세 이동 (이미지 클릭 시)
            wishCard.querySelector('.img-box img').addEventListener('click', function () {
                location.href = 'Controller?type=productDetail&pd_idx=' + w.wi_pd_idx;
            });
        }
    }

    // 처음 8개만 미리보기
    renderWishlist();
</script>
</html>
