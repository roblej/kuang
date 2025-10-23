<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <title>판매자 대시보드</title>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<c:url value ='/css/seller_dashboard.css'/>">
    <link rel="stylesheet" href="<c:url value ='/css/summernote-lite.css'/>">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
</head>
<body>
<div class="seller-header">판매자 대시보드</div>

<div class="dashboard-container">
    <nav class="side-nav">
        <ul>
            <li onclick="goHome()">홈</li>
            <li onclick="goProductView()">상품 관리</li>
            <li onclick="goProductInsert()">상품 추가</li>
            <li onclick="goOrder()">주문 관리</li>
            <li onclick="goComm()">QA/리뷰/1대1 문의 확인</li>
            <li onclick="goSales()">매출 관리</li>
        </ul>
    </nav>

    <section class="main-dashboard">
        <jsp:include page="${contentPage}" />
    </section>
</div>
<form name="ff" method="post" action="/Controller">
    <input type="hidden" name="type"/>
    <input type="hidden" name="bname" value="${admin.ad_brand_name}"/>
</form>
<script>
    function goProductView() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "sellerProductView";
        document.forms['ff'].submit();
    }
    function goProductInsert() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "sellerProductWrite";
        document.forms['ff'].submit();
    }
    function goHome() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "sellerDashboard";
        document.forms['ff'].submit();
    }
    function goOrder() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "orderView";
        document.forms['ff'].submit();
    }
    function goComm() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "orderComment";
        document.forms['ff'].submit();
    }
    function goSales() {
        document.querySelector('form[name="ff"] input[name="type"]').value = "salesView";
        document.forms['ff'].submit();
    }
</script>
</body>
</html>
