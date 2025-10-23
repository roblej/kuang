
<?xml version='1.0' encoding='UTF-8' ?>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>마이페이지 - KREAM</title>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
</head>
<body>
<div class="container">
    <div class="sidebar">

        <div class="sidemenu">
            <h3 class="topPadding" style="cursor: pointer; font-size: X-large;" onclick="MyPage()">마이 페이지</h3>
            <br>
            <ul>
                <li class="LargeText"><strong>쇼핑 정보</strong></li>
                <li><span class="menuButton" onclick="Purchase()">구매 내역</span></li>
                <li><span class="menuButton" onclick="MyQnA()">문의 내역</span></li>
                <li><span class="menuButton" onclick="zzim()">관심</span></li>
                <li><span class="menuButton" onclick="MyReview()">리뷰</span></li>
                <li><span class="menuButton" onclick="MyCoupon()">쿠폰</span></li>
            </ul>
            <br>
            <ul>
                <li class="LargeText"><strong>내 정보</strong></li>
                <li><span class="menuButton" onclick="profile()">로그인 정보</span></li>
                <li><span class="menuButton" onclick="edit_profile()">프로필 관리</span></li>
                <li><span class="menuButton" onclick="MyAddress()">주소록</span></li>
            </ul>
        </div>
    </div>
</div>
</body>
<script>
    function MyPage() {
        location.href = "<%= request.getContextPath() %>/Controller?type=MyLogin&target=MyPage";
    }
    function Purchase() {
        //구매 내역 클릭 시 수행
        console.log("구매내역 click");
        location.href = "<%= request.getContextPath() %>/Controller?type=PurchaseList";

    }
    function zzim() {
        //관심 버튼
        console.log("찜 click");
        location.href = "<%= request.getContextPath() %>/Controller?type=WishList";
    }
    function profile() {
        //로그인 정보
        location.href = "<%= request.getContextPath() %>/Controller?type=MyLogin&target=MyLogin";
    }
    function edit_profile() {
        //프로필 관리
        location.href = "<%= request.getContextPath() %>/Controller?type=MyLogin&target=MyProfile";
    }
    function MyReview() {
        //내 리뷰 목록
        location.href = "<%= request.getContextPath() %>/Controller?type=MyReview";
    }
    function MyQnA() {
        //내 문의 내역 목록
        location.href = "<%=request.getContextPath()%>/Controller?type=MyQnA";
    }
    function MyAddress() {
        //내 주소록 목록
        location.href = "<%= request.getContextPath() %>/Controller?type=MyAddress";
    }
    function MyCoupon() {
        //내 쿠폰 목록
        location.href = "/Controller?type=MyCoupon";
    }

</script>
</html>
