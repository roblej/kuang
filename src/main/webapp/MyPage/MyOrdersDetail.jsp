<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
  <meta charset="UTF-8">
  <title>주문 상세</title>
  <link rel="stylesheet" href="../css/MyPage/MyPage.css"/>
  <link rel="stylesheet" href="../css/MyPage/MyOrderList.css"/>
  <link rel="stylesheet" href="https://code.jquery.com/ui/1.13.2/themes/base/jquery-ui.css">
  <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
  <script src="https://code.jquery.com/ui/1.13.2/jquery-ui.js"></script>


  <style>
    .order-block {
      border: 1px solid #ddd;
      border-radius: 8px;
      padding: 16px;
      margin-bottom: 20px;
      background-color: #fff;
    }
    .order-header {
      font-size: 14px;
      margin-bottom: 10px;
    }
    .order-item {
      margin: 10px 0;
    }
    .payment-summary {
      margin-top: 16px;
    }
    #conf_btn:disabled {
      background-color: #ccc !important;
      color: #666 !important;
      border: 1px solid #aaa !important;
      cursor: default !important;
    }
    dialog {
      border: none;
      border-radius: 12px;
      padding: 20px;
      width: 400px;
      height: 500px;
      text-align: center;
      box-shadow: 0 8px 20px rgba(0,0,0,0.2);
      position: relative;
    }
    dialog button{
      position: absolute;
      text-align: center;
      bottom: 20px;
      border: 1px solid #ebebeb;
      border-radius: 6px;
      background-color: white;
      cursor: pointer;
      width: 60px; height: 30px;
      margin-left: -25px;
    }
    dialog::backdrop { background: rgba(0,0,0,0.5); }
    .deli_status { display:flex; flex-direction:column; align-items:center; margin:20px 0; }

    .circle {
      width: 60px;
      height: 60px;
      border-radius: 50%;
      border: 2px solid #ccc;
      display: flex;
      align-items: center;
      justify-content: center;
      background-color: #f9f9f9;
      opacity: 0.3; /* 기본은 흐리게 */
      transition: opacity 0.3s;
    }

    .circle.active {
      opacity: 1;   /* 선택된 상태만 선명하게 */
      border-color: #000; /* 강조 효과 (옵션) */
    }

    .circle img {
      width: 40px;
      height: 40px;
      object-fit: contain;
    }
    .caption {
      margin-top: 8px;   /* 원이랑 캡션 사이 간격 */
      text-align: center;
      font-size: 14px;
      color: #333;
    }
    .caption.active {
      font-weight: bold;
      color: #000;
    }
    .status-box {
      display: flex;
      flex-direction: column;
      align-items: center;
      margin-top: 20px;
      padding-bottom: 10px;
    }

  </style>
</head>
<body>

<jsp:include page="/template/header.jsp"/>
<div class="container">
  <jsp:include page="/MyPage/sidebar.jsp"/>

  <div class="main">
    <h2>주문 상세</h2>
    <div id="orderContainer"></div>
  </div>
</div>

<jsp:include page="/template/footer.jsp"/>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
  // JSP list를 JS 배열로 안전하게 변환
  let allOrders = [
    <c:forEach var="o" items="${items}" varStatus="s">
    {
      oi_status: "${fn:escapeXml(o.or_status != null ? o.or_status : '')}", // 주문 상태
      or_pay_status: "${fn:escapeXml(o.or_pay_status != null ? o.or_pay_status : '')}", //결제 상태
      oi_deli_num: "${fn:escapeXml(o.oi_deli_num != null ? o.oi_deli_num : '출고 전')}", // 송장 번호
      oi_deli_status: "${fn:escapeXml(o.oi_deli_status != null ? o.oi_deli_status : '')}", // 배송 상태
      pd_img_url: "${fn:escapeXml(o.pd_img_url != null ? o.pd_img_url : '')}",
      or_idx: "${fn:escapeXml(o.or_idx != null ? o.or_idx : '')}",
      or_date: "${fn:escapeXml(o.or_date != null ? o.or_date : '')}",
      pd_name: "${fn:escapeXml(o.pd_name != null ? o.pd_name : '')}",
      pd_brand_name: "${fn:escapeXml(o.pd_brand_name != null ? o.pd_brand_name : '')}",
      oi_label: "${fn:escapeXml(o.oi_label != null ? o.oi_label : '')}",
      oi_color: "${fn:escapeXml(o.oi_color != null ? o.oi_color : '')}",
      or_pay_method: "${fn:escapeXml(o.or_pay_method != null ? o.or_pay_method : '')}",
      pd_price: ${o.pd_price != null ? o.pd_price : 0},
      quantity: ${o.oi_size != null ? o.oi_size : 0},
      or_total_price: ${o.or_total_price != null ? o.or_total_price : 0},
      or_cp_idx: ${o.or_cp_idx != null ? o.or_cp_idx : 0}
    }<c:if test="${!s.last}">,</c:if>
    </c:forEach>
  ];

  let address = {
    ar_idx: "${fn:escapeXml(addr.ar_idx)}",
    ar_mb_idx: "${fn:escapeXml(addr.ar_mb_idx)}",
    ar_name: "${fn:escapeXml(addr.ar_name)}",
    ar_phone: "${fn:substring(addr.ar_phone, 0, 3)}-${fn:substring(addr.ar_phone, 3, 7)}-${fn:substring(addr.ar_phone, 7, 11)}",
    ar_zip_code: "${fn:escapeXml(addr.ar_zip_code)}",
    ar_addr1: "${fn:escapeXml(addr.ar_addr1)}",
    ar_addr2: "${fn:escapeXml(addr.ar_addr2)}"
  };

  let summary = {
    productAmount: ${summary.productAmount},
    deliveryFee: ${summary.deliveryFee},
    couponDiscount: ${summary.couponDiscount},
    pointDiscount: ${summary.pointDiscount},
    finalAmount: ${summary.finalAmount}
  };

  let container = document.getElementById('orderContainer');
  const targetOrderId = "<%= request.getParameter("or_idx") %>";

  function renderOrderDetail(orderId) {
    const orderItems = allOrders.filter(o => o.or_idx === orderId);

    if (orderItems.length === 0) {
      container.innerHTML = "<p>해당 주문을 찾을 수 없습니다.</p>";
      return;
    }

    const wrapper = document.createElement('div');
    wrapper.className = 'order-block';

    const first = orderItems[0];
    wrapper.innerHTML = `
      <div class="order-header" style="position: relative;">
        <span class="order-number"><strong>\${first.or_date}</strong></span>
        <span class="order-date" style="position: absolute; right: 0;">주문번호: O-OR\${first.or_idx}</span>
        <br/>
        <span style="font-size: 13px; color: #999999">\${first.oi_status} | \${first.or_pay_status}</span>
      </div>
      <hr style="margin:8px 0; border:0; border-top:1px solid #ebebeb;" />
    `;

    const addrDiv = document.createElement("div");
    addrDiv.className = "order-address";
    addrDiv.innerHTML = `
      <div style="margin-bottom: 10px">
        <h3>\${address.ar_name}</h3>
        <div>(\${address.ar_zip_code}) \${address.ar_addr1} \${address.ar_addr2}</div>
        <div>\${address.ar_phone}</div>
        <hr style="margin:8px 0; border:0; border-top:1px solid #ebebeb;" />
        <h3>주문 상품</h3>
      </div>
    `;
    wrapper.appendChild(addrDiv);

    orderItems.forEach((o, idx) => {
      const price = Number(o.pd_price) || 0;
      const qty = Number(o.quantity) || 0;
      const line_tp = price * qty;
      const isLast = idx === orderItems.length - 1;

      const itemDiv = document.createElement('div');
      itemDiv.className = 'order-item';
      itemDiv.innerHTML = `
        <div style="font-size: 12px; color: #6c757d; padding-bottom: 10px; position: relative;">
            \${o.oi_deli_status}
            <button
                    type="button"
                    style="position: absolute; right: 0; background-color: #fff; cursor: pointer; color: #6c757d; border: none; text-decoration: underline; width: 65px; height: 22px"
                    onclick="delivery_chk(this)"
                    data-oi_deli_status="\${o.oi_deli_status}"
                    data-oi_deli_num= "\${o.oi_deli_num}">
                  배송조회
            </button>
        </div>
        <div style="display:flex; gap:14px;">
          <img src="${pageContext.request.contextPath}/product_img/\${o.pd_img_url}" alt="\${o.pd_name}"
               style="width:88px; height:88px; object-fit:cover; border:1px solid #ddd; border-radius:6px;"/>
          <div style="flex:1;">
            <div><strong>\${o.pd_brand_name}</strong></div>
            <div>\${o.pd_name} [\${o.oi_color}]</div>
            <div>\${o.oi_label} / \${o.quantity} 개</div>
            <div><strong>\${line_tp.toLocaleString()} 원</strong></div>
          </div>
        </div>
        \${isLast ? '' : '<hr style="border:0; border-top:1px solid #ebebeb;"/>'}
      `;
      wrapper.appendChild(itemDiv);
    });

    // ✅ 결제 정보
    const payDiv = document.createElement("div");
    payDiv.className = "payment-summary";
    payDiv.innerHTML = `
      <hr style="border:0; border-top:1px solid #ebebeb; margin:16px 0;"/>
      <h3>결제 정보</h3>
      <div style="display:flex; justify-content:space-between; margin-bottom:6px;">
        <span>상품 금액</span>
        <span>\${summary.productAmount.toLocaleString()} 원</span>
      </div>
      <div style="display:flex; justify-content:space-between; margin-bottom:6px;">
        <span>배송비</span>
        <span>\${summary.deliveryFee.toLocaleString()} 원</span>
      </div>
      <div style="display:flex; justify-content:space-between; margin-bottom:6px;">
        <span>쿠폰</span>
        <span>- \${summary.couponDiscount.toLocaleString()} 원</span>
      </div>
      <div style="display:flex; justify-content:space-between; margin-bottom:6px;">
        <span>포인트 사용</span>
        <span>- \${summary.pointDiscount.toLocaleString()} 원</span>
      </div>
      <div style="display:flex; justify-content:space-between; margin-bottom:6px;">
        <span>결제 수단</span>
        <span> \${first.or_pay_method}</span>
      </div>
      <hr style="border:0; border-top:1px solid #ebebeb; margin:8px 0;"/>
      <div style="display:flex; justify-content:space-between; font-weight:bold; font-size:16px;">
        <span>최종 결제 금액</span>
        <span>\${summary.finalAmount.toLocaleString()} 원</span>
      </div>
    `;
    wrapper.appendChild(payDiv);
    container.appendChild(wrapper);

    // ✅ 버튼들
    const btnDiv = document.createElement("div");
    btnDiv.style.textAlign = "right";
    btnDiv.style.marginTop = "20px";
    btnDiv.innerHTML = `
        <button type="button" style="background-color: white; cursor: pointer; color: black; border-radius: 6px; border: 1px solid #868e96; width: 120px; height: 35px" onclick="QnA()">
        고객센터 문의</button>
        <button type="button" id="conf_btn" style="background-color: #000000; cursor: pointer; color: white; border-radius: 6px; border: 1px solid #ebebeb; width: 120px; height: 35px" onclick="confirmPurchase(<%=request.getParameter("or_idx")%>)">
        구매 확정</button>
    `;
    container.appendChild(btnDiv);
  }

  renderOrderDetail(targetOrderId);

  function delivery_chk(button) {
    const oi_deli_status = button.dataset.oi_deli_status;
    const oi_deli_num = button.dataset.oi_deli_num;

    // dialog 안에 값 세팅
    document.getElementById("oi_deli_num").textContent = oi_deli_num;

    // 모든 circle과 caption 초기화
    document.querySelectorAll(".circle").forEach(c => c.classList.remove("active"));
    document.querySelectorAll(".caption").forEach(c => c.classList.remove("active"));

    // 상태별로 active 주기
    if (oi_deli_status === "출고 전") {
      document.getElementById("status-before").classList.add("active");
      document.getElementById("before-text").classList.add("active");
    } else if (oi_deli_status === "배송 중") {
      document.getElementById("status-transit").classList.add("active");
      document.getElementById("transit-text").classList.add("active");
    } else if (oi_deli_status === "배송 완료") {
      document.getElementById("status-done").classList.add("active");
      document.getElementById("done-text").classList.add("active");
    }

    // 네이티브 dialog 열기
    document.getElementById("deliveryDialog").showModal();
  }

  function QnA() {
      //고객센터 문의 버튼
      //QnA 페이지로 이동
      location.href = "/Controller?type=faqlist";
  }

  const orStatus = allOrders.find(o => o.or_idx === targetOrderId).oi_status;
  const payStatus = allOrders.find(o => o.or_idx === targetOrderId).or_pay_status;
  if (orStatus === "구매 확정" || payStatus === "결제 전") {
    document.getElementById("conf_btn").disabled = true;
  }
  function confirmPurchase(or_idx) {
    if (confirm("정말 구매를 확정하시겠습니까?")) {
      location.href = 'Controller?type=OrderConfirm&or_idx=' + or_idx;
    }
  }
  function copy() {
    const num = document.getElementById("oi_deli_num").textContent.trim();
    navigator.clipboard.writeText(num)
            .then(() => {
              alert("송장번호가 복사되었습니다.");
            })
            .catch(err => {
              alert("복사에 실패했습니다.");
            });
  }
</script>

<%-- 배송 조회 dialog --%>
<dialog id="deliveryDialog">
  <h3>배송 조회</h3>
  <div class="deli_status">
    <div id="deli_num"
         style="display: flex; align-items:center; margin-top: 30px">
      <span style="padding-right: 70px">송장번호</span>
      <span id="oi_deli_num" style="text-decoration: underline; padding-left: 100px"></span>

      <!-- 복사 버튼 -->
      <p style="margin-left:10px; border:none; background:none; cursor:pointer; display:flex; align-items:center;"
         onclick="copy()">
        <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18"
             viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5">
          <path d="M3.19922 4.80002V13.3C3.19922 13.4657 3.33353 13.6 3.49922 13.6L10.3992 13.6M12.4992 11.2H5.89922C5.73353 11.2 5.59922 11.0657 5.59922 10.9V2.70002C5.59922 2.53434 5.73353 2.40002 5.89922 2.40002H12.4992C12.6649 2.40002 12.7992 2.53434 12.7992 2.70003V10.9C12.7992 11.0657 12.6649 11.2 12.4992 11.2Z"/>
        </svg>
      </p>
    </div>

    <div id="img" style="display: flex; align-items: center; gap: 20px; margin-top: 80px; padding-right: 20px; padding-left: 20px; border: 1px solid #ebebeb">
      <div class="status-box" style="text-align:center">
        <div class="circle" id="status-before">
          <img src="../img/deli0.png" alt="배송전">
        </div>
        <div class="caption" id="before-text">출고 전</div>
      </div>

      <img src="../img/double_arrow.png" alt="arrow" style="width:30px; height:30px; opacity: 0.3;">

      <div class="status-box" style="text-align:center">
        <div class="circle" id="status-transit">
          <img src="../img/deli1.png" alt="배송중">
        </div>
        <div class="caption" id="transit-text">배송 중</div>
      </div>

      <img src="../img/double_arrow.png" alt="arrow" style="width:30px; height:30px; opacity: 0.3;">

      <div class="status-box" style="text-align:center">
        <div class="circle" id="status-done">
          <img src="../img/deli2.png" alt="배송완료">
        </div>
        <div class="caption" id="done-text">배송완료</div>
      </div>
    </div>
  </div>
  <button type="button" onclick="document.getElementById('deliveryDialog').close()">닫기</button>
</dialog>

</body>
</html>