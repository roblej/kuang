<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <link rel="stylesheet" href="<c:url value="/css/style.css"/>">
  <link rel="stylesheet" href="<c:url value="/css/checkoutview.css"/>">
  <title>주문 완료 - 크림 클론</title>
</head>
<body>
<jsp:include page="../template/header.jsp" />

<div class="main-content-wrapper">
  <div class="confirmation-container">
    <c:catch var="exception">
      <c:choose>
        <c:when test="${not empty orderDetails}">
          <h1>결제가 완료되었습니다.</h1>
          <p class="message">주문이 성공적으로 접수되었습니다. 곧 배송을 시작할게요!</p>

          <div class="order-details">
            <div class="detail-item">
              <span>주문 번호</span>
              <strong><c:out value="${orderDetails.or_idx}" /></strong>
            </div>
            <div class="detail-item">
              <span>총 결제 금액</span>
              <strong><c:out value="${orderDetails.or_total_price}" />원</strong>
            </div>
          </div>

          <c:if test="${not empty orderItems}">
            <ul class="order-items-list">
              <c:forEach var="item" items="${orderItems}">
                <li>
                  <div class="item-info">
                    <p class="item-name">상품명: <c:out value="${item.productsVO.pd_name}" default="(이름 없음)" /></p>
                    <p class="item-qty">사이즈: <c:out value="${item.oi_label}" default="(사이즈 없음)" /></p>
                  </div>
                </li>
              </c:forEach>
            </ul>
          </c:if>
          <c:if test="${empty orderItems}">
            <ul class="order-items-list">
              <li><p>주문 상품이 존재하지 않습니다.</p></li>
            </ul>
          </c:if>

          <button class="btn-confirm" onclick="redirectToMain()">확인</button>
        </c:when>
        <c:otherwise>
          <h1>주문 정보를 찾을 수 없습니다.</h1>
          <p class="message">주문 처리 중 오류가 발생했거나, 잘못된 접근입니다.<br>메인 페이지로 돌아가 다시 시도해주세요.</p>
          <button class="btn-confirm" onclick="redirectToMain()">메인 페이지로</button>
        </c:otherwise>
      </c:choose>
    </c:catch>
  </div>
</div>
<jsp:include page="/template/footer.jsp" />
  <script>
    function redirectToMain() {
      window.location.href = "/Controller?type=MainPage";
    }
  </script>
</body>
</html>
