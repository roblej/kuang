<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<style>
    .click:hover{
        background-color: #f2f2f2;
    }
</style>
<div onclick="location.href='Controller?type=orderView&searchType=0&deli_status=0'" class="card click">
    <h3>출고되지 않은 주문</h3>
    <p>${deli_pre_count}건</p>
</div>

<div onclick="location.href='Controller?type=orderView&searchType=0&deli_status=1'" class="card click">
    <h3>배송중인 주문</h3>
    <p>${deli_post_count}건</p>
</div>

<div class="card">
    <h3>금월 매출</h3>
    <p>${totalSales}원</p>
</div>

<div class="card">
    <h3>총 주문 건수</h3>
    <p>${orderCount}건</p>
</div>
