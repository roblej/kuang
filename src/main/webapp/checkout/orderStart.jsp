<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<%-- 선택: 분리된 CSS 링크 (원하면 주석 해제)--%>
<%----%>
<link rel="stylesheet" href="<c:url value='/css/checkout.css'/>">
<jsp:include page="../template/header.jsp"/>
<main id="checkout" class="container">
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">${fn:escapeXml(errorMessage)}</div>
    </c:if>
    <!-- 페이지 타이틀 -->
    <section class="co-head">
        <h1 class="co-title">주문/결제</h1>
        <p class="co-sub">검수 후 안전하게 배송됩니다.</p>
    </section>

    <div class="co-grid">
        <!-- 좌측 컬럼 시작 -->
        <section class="co-left">
            <c:choose>
                <%-- 장바구니 구매 (cartList가 있을 때) --%>
                <c:when test="${not empty cartList}">
                    <section class="co-panel co-order">
                        <h2 class="co-panel-title">주문 상품</h2>
                        <ul class="co-items" role="list">
                            <c:forEach var="ci" items="${cartList}">
                                <li class="co-item">
                                    <c:choose>
                                        <c:when test="${empty ci.pd_img_url}">
                                            <img class="co-item-thumb"
                                                 src="<c:url value='../img/placeholder.png'/>"
                                                 alt="${ci.pd_name}" />
                                        </c:when>
                                        <c:otherwise>
                                            <img class="co-item-thumb"
                                                 src="<c:url value='/product_img/${ci.pd_img_url}'/>"
                                                 alt="${ci.pd_name}" />
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="co-item-meta">
                                        <div class="co-item-name">
                                            <span class="brand">${ci.pd_brand_name}</span>
                                            <span class="name">${ci.pd_name}</span>
                                        </div>
                                        <div class="co-item-opt">
                                            사이즈: <b>${ci.cr_label}</b>
                                            <span class="divider">·</span>
                                            색상: <b>${ci.cr_color}</b>
                                            <span class="divider">·</span>
                                            수량: <b>${ci.cr_quantity}</b>
                                        </div>
                                    </div>
                                    <div class="co-item-price">
                                        <b><fmt:formatNumber value="${ci.pd_price}" type="number"/>원</b>
                                    </div>
                                </li>
                            </c:forEach>
                        </ul>
                    </section>
                </c:when>

                <%-- 단품 구매 (cartList가 없을 때) --%>
                <c:otherwise>
                    <section class="co-panel co-order">
                        <h2 class="co-panel-title">주문 상품</h2>
                        <ul class="co-items" role="list">
                            <li class="co-item">
                                <c:choose>
                                    <c:when test="${empty item.pd_img_url}">
                                        <img class="co-item-thumb"
                                             src="<c:url value='../img/placeholder.png'/>"
                                             alt="${item.pd_name}" />
                                    </c:when>
                                    <c:otherwise>
                                        <img class="co-item-thumb"
                                             src="<c:url value='/product_img/${item.pd_img_url}'/>"
                                             alt="${item.pd_name}" />
                                    </c:otherwise>
                                </c:choose>
                                <div class="co-item-meta">
                                    <div class="co-item-name">
                                        <span class="brand">${item.pd_brand_name}</span>
                                        <span class="name">${item.pd_name}</span>
                                    </div>
                                    <div class="co-item-opt">
                                        <c:if test="${not empty order.size}">
                                            사이즈: <b>${order.size}</b>
                                        </c:if>
                                        <span class="divider">·</span>
                                        색상: <b>${order.color}</b>
                                        <span class="divider">·</span>
                                        수량: <b>${order.qty}</b>
                                    </div>
                                </div>
                                <div class="co-item-price">
                                    <b><fmt:formatNumber value="${item.pd_price}" type="number"/>원</b>
                                </div>
                            </li>
                        </ul>
                    </section>
                </c:otherwise>
            </c:choose>

            <%-- 2) 배송지 --%>
            <section class="co-panel co-shipping">
                <h2 class="co-panel-title">배송지</h2>

                <%-- 주소 선택 드롭다운 + 미리보기 카드 --%>
                <div class="co-field">
                    <label for="addressSelect" class="co-label">배송지 선택</label>
                    <select id="addressSelect" name="ar_idx" class="co-select">
                        <c:forEach var="addr" items="${address}" varStatus="s">
                            <option
                                    value="${addr.ar_idx}"
                                    data-name="${fn:escapeXml(addr.ar_name)}"
                                    data-phone="${fn:escapeXml(member.mb_phone)}"
                                    data-zip="${fn:escapeXml(addr.ar_zip_code)}"
                                    data-addr1="${fn:escapeXml(addr.ar_addr1)}"
                                    data-addr2="${fn:escapeXml(addr.ar_addr2)}"
                                ${s.first ? 'selected="selected"' : ''}>
                                    ${addr.ar_name} | ${addr.ar_addr1} ${addr.ar_addr2} (${addr.ar_zip_code})
                            </option>
                        </c:forEach>
                    </select>
                    <span class="co-help">여러 배송지 중 하나를 선택하세요.</span>
                </div>

                <%-- 선택된 배송지 미리보기 카드 --%>
                <div class="co-addr co-addr-view">
                    <div class="co-addr-name">
                        <b id="addrName"></b>
                        <span class="co-addr-phone" id="addrPhone"></span>
                    </div>
                    <div class="co-addr-text">
                        <span id="addrZip"></span>
                        <span id="addrAddr1"></span>
                        <span id="addrAddr2"></span>
                    </div>
                </div>

                <%-- 요청사항 --%>
                <div class="co-field">
                    <label for="shippingMemo" class="co-label">배송 요청사항</label>
                    <select id="shippingMemo" name="shippingMemo" class="co-select">
                        <option value="">선택하세요</option>
                        <option>문 앞에 놓아주세요</option>
                        <option>경비실에 맡겨주세요</option>
                        <option>부재시 연락 부탁드립니다</option>
                        <option value="CUSTOM">직접 입력</option>
                    </select>
                    <input type="text" id="shippingMemoCustom" name="shippingMemoCustom" class="co-input -hidden"
                           placeholder="요청사항을 입력하세요">
                </div>
            </section>

            <%-- 3) 쿠폰 / 포인트 --%>
            <section class="co-panel co-benefit">
                <h2 class="co-panel-title">할인 혜택</h2>

                <div class="co-field">
                    <label class="co-label">쿠폰</label>
                    <select id="couponId" name="couponId" class="co-select">
                        <option value="">사용 안 함</option>
                        <c:forEach var="cp" items="${myCouponList}">
                            <option value="${cp.cp_idx}"
                                    data-cp_idx="${cp.cp_idx}"
                                    data-type="${cp.p_type == '1' ? 'AMOUNT' : 'RATE'}"
                                    data-amount="${cp.p_discount_value}">
                                <c:out value="${cp.p_name}"/>
                                (
                                <c:choose>
                                    <c:when test="${cp.p_type eq '1'}">
                                        <fmt:formatNumber value="${cp.p_discount_value}" type="number"/>원
                                    </c:when>
                                    <c:otherwise>
                                        <c:out value="${cp.p_discount_value}"/>%
                                    </c:otherwise>
                                </c:choose>
                                )
                            </option>
                        </c:forEach>
                    </select>
                    <span class="co-help">일부 상품은 쿠폰 적용이 제한될 수 있습니다.</span>
                </div>

                <div class="co-field">
                    <label for="usePoint" class="co-label">포인트</label>
                    <div class="co-inline">
                        <input id="usePoint" name="usePoint" type="number" min="0" step="1" class="co-input"
                               placeholder="0">
                        <button type="button" class="btn btn-line btn-max-point" data-max="${member.mb_point}">전액 사용
                        </button>
                    </div>
                    <div class="co-desc">
                        보유 포인트:
                        <b>
                            <span id="ownedPoint" data-owned="${member.mb_point}">
                                <fmt:formatNumber value="${member.mb_point}" type="number"/>
                            </span>P
                        </b>
                        <span class="muted"> · 사용 후 잔여:
                            <b><span id="remainPoint"><fmt:formatNumber value="${member.mb_point}" type="number"/></span>P</b>
                        </span>
                    </div>
                </div>
            </section>

            <%-- 4) 결제수단 --%>
            <section class="co-panel co-method">
                <h2 class="co-panel-title">서비스 이용 약관</h2>


                <div class="co-method-body" data-method="CARD">
                    <div class="co-field">
                    </div>
                </div>

<%--                <div class="co-method-body -hidden" data-method="VBANK">--%>
<%--                    <div class="co-field">--%>
<%--                        <label class="co-label">입금 계좌</label>--%>
<%--                        <select name="vbank" class="co-select">--%>
<%--                            <option value="kb-123-456-789">KB국민 941602-00-819978 성용준</option>--%>
<%--                            <option value="kb-123-456-789">NH농협 3521314-07-1833 정상준</option>--%>

<%--                        </select>--%>
<%--                    </div>--%>
<%--                    <div class="co-field">--%>
<%--                        <label class="co-label">예금주</label>--%>
<%--                        <input type="text" name="depositor" class="co-input" placeholder="입금자명">--%>
<%--                    </div>--%>
<%--                </div>--%>

                <div class="co-agree">
                    <label class="co-check">
                        <input type="checkbox" name="agreeAll" id="agreeAll">
                        <span>전체 동의</span>
                    </label>
                    <ul class="co-agree-list">
                        <li>
                            <label class="co-check">
                                <input type="checkbox" name="agreeTerms" required>
                                <span>[필수] 서비스 이용약관 동의</span>
                            </label>
                        </li>
                        <li>
                            <label class="co-check">
                                <input type="checkbox" name="agreePersonal" required>
                                <span>[필수] 개인정보 제3자 제공 동의</span>
                            </label>
                        </li>
                        <li>
                            <label class="co-check">
                                <input type="checkbox" name="agreePay" required>
                                <span>[필수] 전자결제 대행 서비스 동의</span>
                            </label>
                        </li>
                    </ul>
                </div>
            </section>
        </section>


        <!-- 우측: 결제 요약 영역 -->
        <aside class="co-right">
            <form action="/Controller" method="post" id="checkoutForm" class="co-summary">
                <!-- 컨트롤러 라우팅 -->
                <!-- TODO: 프로젝트에 맞게 type 조정 (예: paymentReady / orderConfirm 등) -->
                <input type="hidden" name="type" value="paymentReady">

                <input type="hidden" name="orderId" value="${order.id}">
                <input type="hidden" name="memberId" value="${member.mb_id}">
                <input type="hidden" name="mb_idx" value="${sessionScope.mb_idx}">
                <!-- === 결제 경로 구분 히든 (장바구니 vs 즉시구매) === -->
                <%-- 1) 우선순위: 세션 order_mode -> cartList 존재 여부 --%>
                <c:set var="purchaseType"
                       value="${not empty sessionScope.order_mode
                 ? sessionScope.order_mode
                 : (not empty cartList ? 'CART' : 'DIRECT')}" />
                <%-- 2) 대문자 통일 --%>
                <c:set var="purchaseType" value="${fn:toUpperCase(purchaseType)}" />

                <input type="hidden" name="purchaseType" value="${purchaseType}" />
                <%-- (선택) 레거시 키도 동일 값으로 --%>
                <input type="hidden" name="mode" value="${purchaseType}" />

                <!-- === 즉시구매일 때만 넘길 필드들 === -->
                <c:if test="${purchaseType eq 'DIRECT'}">
                    <input type="hidden" name="pd_idx"
                           value="${order.pd_idx != null ? order.pd_idx : item.pd_idx}" />
                    <input type="hidden" name="sizeLabel"  value="${order.size}" />
                    <input type="hidden" name="colorLabel" value="${order.color}" />
                    <input type="hidden" name="quantity"   value="${order.qty}" />
                </c:if>

                <h2 class="co-panel-title">결제 금액</h2>

                <c:choose>
                    <%-- ① 장바구니 결제일 때: cartList 합계 만들어 쓰기 --%>
                    <c:when test="${not empty cartList}">
                        <c:set var="productTotal" value="0" />
                        <c:forEach var="ci" items="${cartList}">
                            <c:set var="line" value="${ci.pd_price * ci.cr_quantity}" />
                            <c:set var="productTotal" value="${productTotal + line}" />
                        </c:forEach>

                        <%-- 배송비 규칙: 예) 5만원 이상 무료, 아니면 3,000원 (원하면 바꿔도 됨) --%>
                        <c:set var="shipping" value="${productTotal >= 50000 ? 0 : 3000}" />

                        <%-- 쿠폰/포인트 기본값 0 (서버에서 세팅해오면 그 값 사용) --%>
                        <c:set var="couponDisc" value="${empty order.couponDiscount ? 0 : order.couponDiscount}" />
                        <c:set var="pointDisc"  value="${empty order.pointDiscount  ? 0 : order.pointDiscount }" />

                        <c:set var="finalAmount" value="${productTotal + shipping - couponDisc - pointDisc}" />
                    </c:when>

                    <%-- ② 단품 결제일 때: 액션에서 담아온 order 맵 그대로 사용 --%>
                    <c:otherwise>
                        <c:set var="productTotal" value="${order.productTotalPrice}" />
                        <c:set var="shipping"     value="${order.shippingFee}" />
                        <c:set var="couponDisc"   value="${empty order.couponDiscount ? 0 : order.couponDiscount}" />
                        <c:set var="pointDisc"    value="${empty order.pointDiscount  ? 0 : order.pointDiscount }" />
                        <c:set var="finalAmount"  value="${order.finalAmount}" />
                    </c:otherwise>
                </c:choose>

                <dl class="co-price">
                    <div class="row">
                        <dt>상품 금액</dt>
                        <dd><b><fmt:formatNumber value="${productTotal}" type="number" />원</b></dd>
                    </div>
                    <div class="row">
                        <dt>배송비</dt>
                        <dd><fmt:formatNumber value="${shipping}" type="number" />원</dd>
                    </div>
                    <div class="row">
                        <dt>쿠폰</dt>
                        <dd class="minus">- <span id="couponDisc"><fmt:formatNumber value="${couponDisc}" type="number" /></span>원</dd>
                    </div>
                    <div class="row">
                        <dt>포인트 사용</dt>
                        <dd class="minus">- <span id="pointDisc"><fmt:formatNumber value="${pointDisc}" type="number" /></span>원</dd>
                    </div>
                    <div class="row total">
                        <dt>최종 결제금액</dt>
                        <dd><b id="finalAmount"><fmt:formatNumber value="${finalAmount}" type="number" />원</b></dd>
                    </div>
                </dl>

                <button type="button" id="btn-pay" class="btn btn-primary btn-pay">
                    <span id="payBtnText">결제하기 (<fmt:formatNumber value="${finalAmount}" type="number" />원)</span>
                </button>

                <p class="co-safe">
                    <i class="ico-shield" aria-hidden="true"></i>
                    검수 후 정품만 배송되며, 이상 시 전액 환불됩니다.
                </p>
            </form>
        </aside>
    </div>
</main>
<jsp:include page="/template/footer.jsp"/>
<!-- 선택: 동작 확인용 최소 스크립트 (CSS 분리 전, 필요 없으면 삭제해도 됨) -->
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="<c:url value='/js/order_start.js'/>"></script>
<script src="https://cdn.iamport.kr/js/iamport.payment-1.2.0.js"></script>
<script>

    document.querySelector(".btn-max-point").addEventListener("click", function() {
        const max = this.dataset.max;
        document.getElementById("usePoint").value = max;
    });

    // 입력 시 보유 포인트 초과 못 하게 제한
    document.getElementById("usePoint").addEventListener("input", function() {
        const max = parseInt(this.getAttribute("max")) || parseInt(this.dataset.max);
        if (this.value > max) {
            this.value = max;
        } else if (this.value < 0) {
            this.value = 0;
        }
    });

    (function () {
        let sel = document.getElementById('addressSelect');
        if (!sel) return;
        let nameEl = document.getElementById('addrName');
        let phoneEl = document.getElementById('addrPhone');
        let zipEl = document.getElementById('addrZip');
        let addr1El = document.getElementById('addrAddr1');
        let addr2El = document.getElementById('addrAddr2');

        function render(opt) {
            if (!opt) return;
            nameEl.textContent = opt.getAttribute('data-name') || '';
            phoneEl.textContent = opt.getAttribute('data-phone') || '';
            zipEl.textContent = (opt.getAttribute('data-zip') || '') + ' ';
            addr1El.textContent = (opt.getAttribute('data-addr1') || '') + ' ';
            addr2El.textContent = opt.getAttribute('data-addr2') || '';
        }

        render(sel.selectedOptions && sel.selectedOptions[0] ? sel.selectedOptions[0] : sel.options[0]);
        sel.addEventListener('change', function () {
            render(sel.selectedOptions[0]);
        });
    })();
</script>