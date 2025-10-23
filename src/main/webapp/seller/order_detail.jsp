<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>주문 상세 정보</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
        }

        .container {
            width: 1000px;
            margin: 20px auto;
            padding: 20px;
            background-color: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

        h2 {
            border-bottom: 2px solid #007bff;
            padding-bottom: 10px;
            margin-bottom: 20px;
            color: #333;
        }

        .section {
            margin-bottom: 30px;
        }

        .section h3 {
            background-color: #f1f1f1;
            padding: 10px;
            border-radius: 4px;
            margin-top: 0;
        }

        .info-grid {
            display: grid;
            grid-template-columns: 150px 1fr;
            gap: 10px;
            padding: 10px 0;
        }

        .info-grid strong {
            color: #555;
        }

        .product-list .product-item {
            display: flex;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding: 15px 0;
        }

        .product-list .product-item:last-child {
            border-bottom: none;
        }

        .product-image {
            width: 80px;
            height: 80px;
            margin-right: 20px;
            border-radius: 4px;
            object-fit: cover;
        }

        .product-details {
            flex-grow: 1;
        }

        .actions {
            text-align: right;
            margin-top: 20px;
        }

        .actions button {
            padding: 10px 25px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }

        .btn-primary {
            background-color: #007bff;
            color: white;
        }

        .btn-secondary {
            background-color: #6c757d;
            color: white;
        }

        #deli_num {
            padding: 10px 25px;
            border: 1px solid #6c757d;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }
    </style>
</head>
<body>
<div class="container">
    <h2>주문 상세 정보 (주문 번호: ${order.or_idx})</h2>
    <!-- 주문 정보 섹션 -->
    <div class="section">
        <h3>주문 정보</h3>
        <div class="info-grid">
            <strong>주문 날짜:</strong>
            <span>${order.or_date}</span>

            <strong>결제 상태:</strong>
            <span>${order.or_pay_status == '0' ? '미결제' : '결제완료'}</span>

            <strong>요청 사항:</strong>
            <span>${order.or_options}</span>
        </div>
    </div>
    <!-- 구매자 정보 섹션 -->
    <div class="section">
        <h3>구매자 정보</h3>
        <div class="info-grid">
            <strong>이름:</strong>
            <span>${member.mb_name}</span>

            <strong>연락처:</strong>
            <span>${member.mb_phone}</span>

            <strong>이메일:</strong>
            <span>${member.mb_email}</span>
        </div>
    </div>

    <!-- 배송지 정보 섹션 -->
    <div class="section">
        <h3>배송지 정보</h3>
        <div class="info-grid">
            <strong>수령인:</strong>
            <span>${ar.ar_name}</span>

            <strong>연락처:</strong>
            <span>${ar.ar_phone}</span>

            <strong>주소:</strong>
            <span>(${ar.ar_zip_code}) ${ar.ar_addr1} ${ar.ar_addr2}</span>
        </div>
    </div>

    <!-- 상품 목록 섹션 -->
    <div class="section product-list">
        <h3>주문 상품</h3>
        <c:forEach var="item" items="${orderItems}">
            <c:set var="product" value="${productMap[item.oi_pd_idx]}"/>
            <c:if test="${product.pd_brand_name==bname}">
                <div class="product-item">
                    <img src="${request.getContextPath()}/product_img/${product.pd_img_url}" alt="${product.pd_name}"
                         class="product-image"/>
                    <div class="product-details">
                        <strong>${product.pd_name}</strong><br/>
                        <span>가격: ${product.pd_price}원 | 수량: ${item.oi_size}개</span><br/>
                        <span>옵션: ${item.oi_color} / ${item.oi_label}</span>
                    </div>
                </div>
            </c:if>
        </c:forEach>
    </div>

    <!-- 액션 버튼 -->
    <div class="actions">
        <form action="/Controller" method="post" name="ff">
            <input type="hidden" name="type" value="orderManage">
            <input type="hidden" name="status">
            <input type="hidden" name="or_idx" value="${order.or_idx}">
            <input type="number" name="oi_deli_num" placeholder="송장번호" id="deli_num"
                   <c:if test="${orderItems[0].oi_deli_status!=0}">value="${orderItems[0].oi_deli_num}" disabled</c:if>>
            <button type="button" class="btn-secondary" onclick="history.back()">목록으로</button>
            <c:if test="${orderItems[0].oi_status == '0'}">
                    <input type="hidden" name="oi_deli_status">
                <c:if test="${orderItems[0].oi_deli_status==0}">
                    <button type="button" class="btn-primary" onclick="delivery()">출고 처리</button>
                </c:if>
                <c:if test="${orderItems[0].oi_deli_status==1}">
                    <button type="button" class="btn-primary" onclick="complete()">배송 완료</button>
                </c:if>
                <button type="button" class="btn-primary" onclick="revert()">주문취소</button>
            </c:if>
            <c:if test="${orderItems[0].oi_deli_status!=0}">
            </c:if>
        </form>
    </div>
</div>
<script>
    function delivery() {
        //무결성 검사 추가
        let form = document.forms['ff'];
        form.oi_deli_status.value = "1";
        form.submit();
    }

    function revert() {
        //orders테이블 or_status 2(취소)처리
        let form = document.forms['ff'];
        form.status.value = "2";
        form.submit();
    }
    function complete() {
        let form = document.forms['ff'];
        form.oi_deli_status.value = "2";
        form.submit();
    }
</script>
</body>
</html>
