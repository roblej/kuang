<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>구매 내역</title>
    <style>
        .modal-period-buttons .period-btn {
            flex-grow: 1;
            padding: 10px;
            text-align: center;
            border: 1px solid #ccc;
            border-radius: 5px;
            background-color: #fff;
            cursor: pointer;
        }
        #search_btn{
            display: flex;
            padding-bottom: 20px;
        }
        .period-btn.active{
            background-color: #000;
            color: #fff;
            border: 1px solid #000;
        }
    </style>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
    <link rel="stylesheet" href="../css/MyPage/MyOrderList.css"/>
</head>
<body>

<jsp:include page="/template/header.jsp"/>
<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <div style="position: relative; display: flex; padding-bottom: 20px">
            <h2>구매 내역</h2>
            <div><button type="button" id="search_bt" style="position: absolute; right: 0; bottom: 10px; cursor: pointer;
                background-color: white; border-radius: 5px; border: 1px solid #22222280; padding: 7px; width: 50px" onclick="search_order()">검색</button> </div>
        </div>
        <%-- 기간 검색 시 열리는 창 --%>
        <div class="modal-period-buttons" id="search_btn" title="구매내역 검색" style="display: none;">
            <div class="period-btn active"        data-months="60" onclick="fetchOrders(60)">전체</div>
            <div class="period-btn" data-months="1"  onclick="fetchOrders(1)">1개월</div>
            <div class="period-btn"        data-months="3"  onclick="fetchOrders(3)">3개월</div>
            <div class="period-btn"        data-months="6"  onclick="fetchOrders(6)">6개월</div>
            <div class="period-btn"        data-months="12"  onclick="fetchOrders(12)">1년</div>
        </div>
        <div id="orderContainer"></div>
        <div id="loading" class="loading" style="display:none;">로딩 중...</div>
        <div id="endOfList" class="end-message" style="display:none;">모든 구매 내역을 불러왔습니다</div>
    </div>
</div>

<jsp:include page="/template/footer.jsp"/>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
    // JSP list를 JS 배열로 안전하게 변환
    let allOrders = [
        <c:forEach var="o" items="${list}" varStatus="s">
        {
            oi_pd_idx:"${fn:escapeXml(o.oi_pd_idx != null ? o.oi_pd_idx : '')}",
            oi_status: "${fn:escapeXml(o.or_status != null ? o.or_status : '')}", //주문 상태
            or_pay_status: "${fn:escapeXml(o.or_pay_status != null ? o.or_pay_status : '')}", //결제 상태
            oi_deli_num: "${fn:escapeXml(o.oi_deli_num != null ? o.oi_deli_num : '')}", //송장 번호
            oi_deli_status: "${fn:escapeXml(o.oi_deli_status != null ? o.oi_deli_status : '')}", //배송 상태
            pd_img_url: "${fn:escapeXml(o.pd_img_url != null ? o.pd_img_url : '')}",
            or_idx: "${fn:escapeXml(o.or_idx != null ? o.or_idx : '')}",
            or_date: "${fn:escapeXml(o.or_date != null ? o.or_date : '')}",
            pd_name: "${fn:escapeXml(o.pd_name != null ? o.pd_name : '')}",
            pd_brand_name: "${fn:escapeXml(o.pd_brand_name != null ? o.pd_brand_name : '')}",
            oi_label: "${fn:escapeXml(o.oi_label != null ? o.oi_label : '')}",
            oi_color: "${fn:escapeXml(o.oi_color != null ? o.oi_color : '')}",
            pd_price: ${o.pd_price != null ? o.pd_price : 0},
            quantity: ${o.oi_size != null ? o.oi_size : 0},
            or_total_price: ${o.or_total_price != null ? o.or_total_price : 0}
        }<c:if test="${!s.last}">,</c:if>
        </c:forEach>
    ];

    let container = document.getElementById('orderContainer');
    let loadingDiv = document.getElementById('loading');
    let endDiv = document.getElementById('endOfList');
    let start = 0;
    let perPage = 6;

    let isLoading = false;
    let openGroupId = null;        // 현재 열려있는 주문번호
    let openGroupWrapper = null;   // 현재 주문 블록 DOM
    let openGroupTotal = 0;        // 현재 주문 총액(가격×수량)

    function renderOrders() {
        // 이미 모든 데이터를 출력했거나 로딩 중이면 리턴
        if (start >= allOrders.length || isLoading) {
            if (start >= allOrders.length && endDiv.style.display === 'none') {
                endDiv.style.display = 'block';
            }
            return;
        }

        isLoading = true;
        loadingDiv.style.display = 'block';

        // 실제 환경에서는 서버 요청 지연을 시뮬레이션
        setTimeout(() => {
            let end = Math.min(start + perPage, allOrders.length);

            for (let i = start; i < end; i++) {
                const o = allOrders[i];
                const price = Number(o.pd_price) || 0;
                const qty = Number(o.quantity) || 0;
                const line_tp = price * qty;
                const total_price = Number(o.or_total_price) || 0;
                // 새 주문 시작?
                if (openGroupId === null || o.or_idx !== openGroupId) {

                    // 새 주문 열기
                    openGroupId = o.or_idx;
                    openGroupWrapper = document.createElement('div');
                    openGroupWrapper.className = 'order-block';
                    openGroupWrapper.innerHTML = `
        <div id="title" class="order-header" style="position: relative;">
          <span class="order-number"><strong>\${o.or_date}</strong></span>
          <span class="order-date" style="position: absolute; right: 0; cursor: pointer;" onclick="detail('\${o.or_idx}')">주문 상세</span>
<br/>
            <span style="font-size: 13px; color: #999999"> \${o.oi_status} | \${o.or_pay_status}</span>
        </div>
        <hr style="margin:8px 0; border: 0; border-top: 1px solid #ebebeb;" />
      `;
                    container.appendChild(openGroupWrapper); // ✅ 바로 DOM에 추가
                }
                // 아이템 추가
                const itemDiv = document.createElement('div');
                // 현재 주문의 다음 아이템이 같은 주문번호인지 확인
                const isLastItemInOrder =
                    i + 1 >= allOrders.length || allOrders[i + 1].or_idx !== o.or_idx;
                itemDiv.id = 'order_item';
                itemDiv.style.marginLeft = '20px';
                itemDiv.style.marginBottom = '10px';
                itemDiv.innerHTML = `
                    <div style="display: flex; gap: 14px; cursor: pointer">
                        <img src="${pageContext.request.contextPath}/product_img/\${o.pd_img_url}" alt="\${o.pd_name}" style="width:88px; height:88px;" />
                        <div style="flex:1;">
                            <div><strong>\${o.pd_brand_name}</strong></div>
                            <div>\${o.pd_name} [\${o.oi_color}]</div>
                            <div>\${o.oi_label} / \${o.quantity} 개</div>
                            <div><strong> \${line_tp.toLocaleString()} 원</strong></div>
                        </div>
                    </div>
                    \${isLastItemInOrder ? '' : '<hr style="border: 0; border-top: 1px solid #ebebeb;"/>'}
    `;
                // 상품 상세로 가는 이벤트 추가
                itemDiv.addEventListener('click', function() {
                    location.href = 'Controller?type=productDetail&pd_idx=' + o.oi_pd_idx;
                });

                openGroupWrapper.appendChild(itemDiv);

                // 총액(가격×수량) 합산 — 필요시 가격 합만 원하면 qty를 1로 두거나 곱 제거
                openGroupTotal += price * qty;
            }


                start = end;
            isLoading = false;
            loadingDiv.style.display = 'none';

            // ✅ 플러시 로직 추가
            if (start >= allOrders.length) {
                // 1) 전체 끝났으면 반드시 현재 열린 주문 닫아서 붙임
                if (openGroupWrapper) {
                    container.appendChild(openGroupWrapper);
                }
                endDiv.style.display = 'block';
            } else {
                // 2) 아직 남아 있지만, 다음 아이템이 다른 주문이면 지금 닫아서 붙임
                const next = allOrders[start];
                if (next && next.or_idx !== openGroupId && openGroupWrapper) {
                    container.appendChild(openGroupWrapper);
                }
            }
        }, 500);
    }

    // 첫 4개 출력
    renderOrders();

    // 스크롤 이벤트 최적화
    let scrollTimeout;
    window.addEventListener('scroll', () => {
        if (scrollTimeout) {
            clearTimeout(scrollTimeout);
        }

        scrollTimeout = setTimeout(() => {
            if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 100) {
                renderOrders();
            }
        }, 100);
    });

    function detail(or_idx) {
        // 상세 페이지로 이동
        location.href = 'Controller?type=MyOrders&or_idx=' + or_idx;
    }
    
    function search_order() {

        const btn = document.getElementById("search_bt");

        if (btn.innerText === "검색") {
            // 검색창 열기
            document.getElementById("search_btn").style.display = "flex"; // 예: 검색창이 flex로 보이게
            btn.innerText = "닫기"; // 버튼 텍스트 바꾸기
        } else {
            // 검색창 닫기
            document.getElementById("search_btn").style.display = "none";
            btn.innerText = "검색";
        }
    }
    document.querySelectorAll('.period-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            // 모든 selectPeriod 버튼에서 active 제거
            document.querySelectorAll('.period-btn').forEach(b => b.classList.remove('active'));
            // 현재 클릭된 버튼에 active 추가
            this.classList.add('active');

            // 선택된 기간 값 가져오기
            const months = this.getAttribute('data-months');
            console.log(months + "개월 선택됨");

            // 여기서 AJAX 호출
            fetchOrders(months);
        });
    });
    function fetchOrders(months) {
        sessionStorage.setItem("searchOpen", "true");
        location.href = "Controller?type=SearchOrders&months=" + months;

    }
    // 새로고침 후에도 search div 확인
    document.addEventListener("DOMContentLoaded", function() {
        if (sessionStorage.getItem("searchOpen") === "true") {
            document.getElementById("search_btn").style.display = "flex";
            document.getElementById("search_bt").innerText = "닫기";
            sessionStorage.removeItem("searchOpen"); // 한번만 적용
        }
    });
    //months 버튼 active 고정
    document.addEventListener("DOMContentLoaded", function() {
        const selectedMonths = "${param.months}";  // 서버에서 받은 값
        if (selectedMonths) {
            // 모든 버튼 active 제거
            document.querySelectorAll('.period-btn').forEach(b => b.classList.remove('active'));
            // 해당 버튼 active 추가
            const targetBtn = document.querySelector('.period-btn[data-months="' + selectedMonths + '"]');
            if (targetBtn) {
                targetBtn.classList.add('active');
            }
        }
    });
</script>
</body>
</html>