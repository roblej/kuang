/**
 * order_start.js
 * - 결제 요약(쿠폰/포인트) 실시간 계산 + PortOne 호출 + 서버 검증까지의 클라이언트 플로우
 * - 계산은 화면 표시용일 뿐, 최종 금액은 서버(CheckOutAction)가 다시 계산/확정한다.
 *
 * [데이터 계약 — 서버로 보내는 키]
 *  - purchase_type|purchaseType: 'CART' | 'DIRECT'
 *  - (DIRECT일 때만) direct_pd_idx, direct_size, direct_color, direct_qty
 *  - coupon_type: 'RATE' | 'AMOUNT' (또는 '2'|'1' → 서버에서 RATE/AMOUNT로 정규화)
 *  - coupon_value: number (정률이면 %값, 정액이면 원화 금액)
 *  - client_point_discount: number (사용 포인트)
 *  - client_final_amount, client_coupon_discount, client_point_discount: 화면 계산 참고치(서버 재계산이 우선)
 *
 * [주의]
 *  - 화면 최종금액은 안내용. 서버가 상품가/배송비/쿠폰/포인트를 캡핑해 최종 확정함.
 *  - purchase_type에 따라 서버는 장바구니/즉시구매 라인아이템을 다르게 구성한다.
 */

// 결제수단 탭 전환
document.addEventListener('change', function(e){
    if(e.target.name === 'paymentMethod'){
        const val = e.target.value;
        document.querySelectorAll('.co-method-body').forEach(el=>{
            el.classList.add('-hidden');
            if(el.dataset.method === val) el.classList.remove('-hidden');
        });
    }
});

// 배송요청 직접입력
const memoSel = document.getElementById('shippingMemo');
const memoCustom = document.getElementById('shippingMemoCustom');
if(memoSel){
    memoSel.addEventListener('change', ()=>{
        if(memoSel.value === 'CUSTOM'){ memoCustom.classList.remove('-hidden'); memoCustom.focus(); }
        else { memoCustom.classList.add('-hidden'); memoCustom.value=''; }
    });
}

// 전체 동의
const agreeAll = document.getElementById('agreeAll');
if(agreeAll){
    agreeAll.addEventListener('change', ()=>{
        document.querySelectorAll('.co-agree-list input[type="checkbox"]').forEach(ch=> ch.checked = agreeAll.checked);
    });
}

// 포인트 전액 사용
document.querySelectorAll('.btn-max-point').forEach(btn=>{
    btn.addEventListener('click', ()=>{
        const max = parseInt(btn.dataset.max||'0',10);
        const input = document.getElementById('usePoint');
        if(input){ input.value = max; input.dispatchEvent(new Event('input')); }
    });
});

// =========== 결제 요약 실시간 계산기 ===========
// 요구 DOM(id)
// - #couponId          : 쿠폰 드롭다운 (<select>)
//   └ 각 <option> 은 data-type, data-amount 를 가져야 함
//      * data-type: 'RATE' | 'AMOUNT' 또는 2(%) | 1(정액)
//      * data-amount: 할인 값 (예: 10 또는 3000)
// - #usePoint          : 포인트 입력 <input type="number">
// - 표시 영역          : #couponDisc, #pointDisc, #finalAmount, #payBtnText
// - 원금 표시 위치     : "상품 금액" dd b, "배송비" dd (첫 2줄을 읽어옴)
// - 폼                 : #checkoutForm (서버로 함께 보낼 hidden 값도 싱크)
// 쿠폰의 종류에 따라 비동기식으로 가격을 변경해 주는 메서드

// 👉 금액/입력값을 안전하게 숫자로 변환
//   - 서버로 전달 전, amount/point 같은 숫자 필드에 공백/문자 섞여도 안전하게 처리하기 위함
//   - 통화기호, 콤마, '원' 등 비숫자 제거 후 Number 변환
//   - 실패 시 0
$(function(){
    // ---------- 유틸 ----------
    // 문자열/통화 포맷을 안전하게 숫자로 바꾸는 헬퍼
    const toNumber = (v) => {
        // 이미 number 타입이면 추가 가공 없이 그대로 반환
        if (typeof v === 'number') return v;
        // null/undefined/'' 등 falsy 값이면 0 처리
        if (!v) return 0;
        // (1) 값을 문자열로 변환하고
        // (2) 숫자(0-9)·소수점(.)·마이너스(-)를 제외한 모든 문자 제거
        //     예: "₩12,345원" -> "12345"
        // (3) Number(...)로 숫자 변환. 실패 시( NaN ) 0 반환
        return Number(String(v).replace(/[^\d.-]/g, '')) || 0;
    };

// 숫자를 로케일 규칙(3자리 콤마 등)으로 포맷된 문자열로 변환
// 예: 12345 -> "12,345"
// 자바의 람다식 같은 화살표 함수 n이라는 파라미터
    const fmt = (n) => n.toLocaleString();

    // ---------- 엘리먼트 캐시 ----------
    const $form       = $('#checkoutForm');
    const $couponSel  = $('#couponId');
    const $pointInput = $('#usePoint');

    const $couponDisc = $('#couponDisc');
    const $pointDisc  = $('#pointDisc');
    const $finalAmt   = $('#finalAmount');
    const $payBtnText = $('#payBtnText');

    // --- 포인트 잔여 UI(보유/잔여) ---
    // 포인트 설명 영역(입력 필드와 같은 co-field 내부의 .co-desc)
    const $pointDesc = $pointInput.length
        ? $pointInput.closest('.co-field').find('.co-desc')
        : $();

    // 최대 보유 포인트는 "전액 사용" 버튼의 data-max에서 읽어온다.
    const maxPoint = (() => {
        const btn = document.querySelector('.btn-max-point');
        return btn ? parseInt(btn.dataset.max || '0', 10) : 0;
    })();

    // 보유 포인트가 0이면 입력/버튼 비활성화 + min=0 보장
    if ($pointInput.length) {
        $pointInput.attr('min', '0');
        if (maxPoint <= 0) {
            $pointInput.val('0').prop('disabled', true);
            document.querySelectorAll('.btn-max-point').forEach(b => b.setAttribute('disabled', 'disabled'));
            renderOwnedPoint(0);
        }
    }


    // 잔여 포인트 렌더링
    function renderOwnedPoint(used) {
        const remain = Math.max(0, maxPoint - (Number(used) || 0));
        if ($pointDesc && $pointDesc.length) {
            $pointDesc.html(
                `보유 포인트: <b>${fmt(maxPoint)}P</b> <span class="divider">·</span> 잔여 <b>${fmt(remain)}P</b>`
            );
        }
    }

    // 입력 박스에 최대치 가드(브라우저 단)
    if ($pointInput.length && maxPoint > 0) {
        $pointInput.attr('max', String(maxPoint));
    }


    // --- 구매 플래그/직구 옵션 (서버 분기용) ---
    // JSP hidden: #purchaseType 또는 name="purchaseType" 로 내려오는 값 사용
    const purchaseType = String(
        $('#checkoutForm input[name="purchaseType"]').val() ||
        $('#purchaseType').val() ||
        'cart'
    ).toLowerCase();

    console.log('[checkout] purchaseType =', purchaseType);

    // 즉시구매 케이스에서 (있다면) 서버로 전달할 히든 값들
    const $directPd   = $('input[name="direct_pd_idx"]');   // 단품 상품 PK
    const $directSize = $('input[name="direct_size"]');     // 단품 사이즈 라벨
    const $directColor= $('input[name="direct_color"]');    // 단품 색상 라벨
    const $directQty  = $('input[name="direct_qty"]');      // 단품 수량


    // 화면의 "상품 금액" / "배송비" 텍스트에서 원금 읽기
    // (숫자만 추출하므로 통화기호/콤마 있어도 OK)
    // 화면의 "상품 금액" / "배송비" 텍스트에서 원금 읽기
    let baseProduct = (function(){
        const txt = $('.co-price .row').eq(0).find('dd b').text();
        return toNumber(txt);
    })();

    function calcShippingFeeByRule(productTotal) {
        return productTotal >= 50000 ? 0 : 3000;
    }

    function renderShippingByRule(productTotal) {
        const fee = calcShippingFeeByRule(productTotal);
        const txt = fee === 0 ? '0원 (무료배송)' : fee.toLocaleString() + '원';
        const $shipRow = $('.co-price .row').eq(1);
        if ($shipRow.length) $shipRow.find('dd').text(txt);
        return fee;
    }

    let shippingFee = renderShippingByRule(baseProduct);

    let isServerLocked = false;
    // ---------- 서버 전송용 hidden 필드 보장 ----------
    // 결제 버튼을 누를 때, 실시간으로 계산된 값을 서버에도 함께 보내고 싶다면
    // hidden input을 활용합니다. 아래 3개는 항상 존재하도록 보장합니다.
    ensureHidden('finalAmountRaw');    // 최종 결제 금액(숫자 원값)
    ensureHidden('couponDiscountRaw'); // 쿠폰으로 할인된 금액(숫자)
    ensureHidden('pointDiscountRaw');  // 포인트로 차감된 금액(숫자)

    /**
     * ensureHidden(name)
     * - 폼(#checkoutForm) 안에 name을 가진 <input type="hidden">이 없으면 동적으로 생성해 추가한다.
     * - 이미 있으면 아무 것도 하지 않는다 (중복 생성 방지).
     *
     * 왜 쓰나?
     *  - 화면에 표시되는 금액은 사람이 보기 좋게 포맷되어 있고, 즉석 계산 값은 자바스크립트 변수에만 존재한다.
     *  - 서버에 전송하려면 폼 데이터로 포함되어야 하므로, hidden input을 만들어 여기에 숫자 원값을 넣어준다.
     *  - 이후 계산 함수(recalc)에서 이 hidden들의 value를 최신 값으로 계속 덮어쓴다.
     */
    function ensureHidden(name){
        // 같은 name의 hidden이 이미 있으면 재사용, 없으면 새로 추가
        if ($form.find(`input[name="${name}"]`).length === 0) {
            // 예: <input type="hidden" name="finalAmountRaw">
            $('<input>', { type: 'hidden', name: name }).appendTo($form);
        }
    }

    /**
     * recalc()
     * - 화면용 합계 계산기 (안내/미리보기 목적)
     * - 서버(CheckOutAction)가 같은 규칙으로 다시 계산/캡핑하여 "최종 금액"을 확정한다.
     *
     * 규칙
     *  1) 쿠폰:
     *     - RATE(%): Math.floor(상품금액 * (percent / 100))
     *     - AMOUNT(정액): 고정 원화 차감
     *     - 할인 금액은 상품금액을 초과하지 않도록 캡(최대 상품금액)
     *  2) 포인트:
     *     - 최대 사용 가능 = (상품금액 + 배송비 - 쿠폰할인)
     *     - 0 미만 방지
     *  3) 최종금액:
     *     - 상품금액 + 배송비 - 쿠폰 - 포인트
     *     - 음수 방지(Math.max(0, ...))
     *
     * 동기화
     *  - DOM 표시(couponDisc/pointDisc/finalAmount/payBtnText)
     *  - hidden inputs(finalAmountRaw/couponDiscountRaw/pointDiscountRaw) 갱신 → 서버로 참고치 전달
     */
    // ---------- 핵심 계산 ----------
    function recalc(){
        if (isServerLocked) return;

        // 1) 쿠폰 할인 계산
        let coup = 0; // 쿠폰으로 깎이는 '할인 금액(원)'을 담는 변수

        // 현재 <select id="couponId">에서 선택된 <option> DOM 요소를 가져온다.
        // $couponSel[0] : jQuery 객체에서 실제 DOM 노드
        // selectedOptions[0] : 선택된 option (대부분 단일 선택)
        const opt = $couponSel[0]?.selectedOptions?.[0];

        // 선택된 옵션이 있을 때만 할인 계산 진행
        if (opt) {
            // 옵션의 data-* 값 읽기
            // data-type : 'RATE' | 'AMOUNT' 또는 숫자 코드(2: 정률, 1: 정액)
            const typeRaw = $(opt).data('type');

            // data-amount : 할인 값
            //  - 정률 쿠폰이면 퍼센트(예: 10)
            //  - 정액 쿠폰이면 금액(예: 3000)
            // 문자열/통화 포맷이 섞여도 toNumber가 숫자로 변환해 준다.
            const amount  = toNumber($(opt).data('amount'));

            // 정률 쿠폰인지 여부 판정
            //  - 'RATE' (대소문자 무시) 이거나
            //  - 숫자 코드로 '2' 인 경우를 정률로 본다.
            const isRate  = String(typeRaw).toUpperCase() === 'RATE' || String(typeRaw) === '2';

            if (amount > 0) {
                // 정률: 상품가 * (퍼센트/100) → 소수점 버림(Math.floor)
                // 정액: amount 그대로 사용
                coup = isRate ? Math.floor(baseProduct * (amount / 100)) : amount;

                // 안전장치: 할인 금액이 상품 금액을 초과하지 않게 캡 처리
                if (coup > baseProduct) coup = baseProduct;
            }
        }

        shippingFee = renderShippingByRule(baseProduct);

        // 2) 포인트 사용 (최대 = 상품가 + 배송비 - 쿠폰)
        const maxUsablePoint = Math.max(0, baseProduct + shippingFee - coup);
        let point = Math.min(maxUsablePoint, maxPoint, Math.max(0, toNumber($pointInput.val())));

        // 3) 최종 금액
        let final = Math.max(0, baseProduct + shippingFee - coup - point);

        // ---------- 화면 갱신 ----------
        $couponDisc.text(fmt(coup));
        $pointDisc.text(fmt(point));
        $finalAmt.text(fmt(final));
        $payBtnText.text(`결제하기 (${fmt(final)}원)`);
        // 보유/잔여 포인트 표기 갱신
        renderOwnedPoint(point);

        // ---------- 서버 전송용 숨김값 동기화(선택) ----------
        $form.find('input[name="finalAmountRaw"]').val(final);
        $form.find('input[name="couponDiscountRaw"]').val(coup);
        $form.find('input[name="pointDiscountRaw"]').val(point);
    }

    // ---------- 이벤트 ----------
    $couponSel.on('change', recalc);
    $pointInput.on('input', function () {
        recalc();
        renderOwnedPoint(toNumber($pointInput.val()));
    });
    // 초기 1회 계산
    recalc();
    renderOwnedPoint(toNumber($pointInput.val()));

    // =====================[ PortOne 결제 ]=====================
    const PORTONE_MERCHANT_CODE = "imp08557465"; // 가맹점 코드(본인 것)

    // 👉 서버 엔드포인트(클라이언트-서버 계약)
    //   - checkout: 주문 초안 생성 + 서버 기준 최신 금액/주문명/구매자 정보 반환
    //               ※ 프론트 계산과 다르더라도 서버가 내려준 금액(amount)을 **항상** 신뢰해 사용
    //   - verify  : PortOne 결제 성공 후 서버에서 영수증 검증(PG → 서버), 주문/결제 상태 확정
    //   - done    : 주문완료 페이지(POST로 orderId 전달; 새로고침/북마크에 안전)
    const ENDPOINTS = {
        checkout: "/Controller?type=checkOut",            // ★ 주문 초안 생성 + 최신 금액
        verify:   "/Controller?type=paymentComplete",     // 서버 검증/주문 확정
        done:     "/Controller?type=orderConfirmation",   // 주문완료 페이지
    };

// 버튼 중복 클릭 방지
    function setBusy($btn, busy) {
        if (!$btn || !$btn.length) return;
        $btn.prop("disabled", !!busy);
        $btn.data("busy", busy ? "1" : "0");
    }

    /** x-www-form-urlencoded POST helper (JSON 파싱) */
    async function postJSON(url, payload) {
        const res = await fetch(url, {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
            body: new URLSearchParams(payload).toString(),
            credentials: "include",
        });
        const text = await res.text();
        let data;
        try { data = JSON.parse(text); } catch (_) { throw new Error("서버 응답이 JSON 형식이 아닙니다."); }
        if (!res.ok) throw new Error(data?.message || `요청 실패 (HTTP ${res.status})`);
        return data;
    }

    /** PortOne 결제창 호출 */
    console.log("[order_start.js] ready");

    /**
     * PortOne 결제창 호출
     * @param {string} merchant_uid - 주문번호(서버 생성, PG 검증 기준)
     * @param {string} name         - 주문명(영수증에 노출)
     * @param {number} amount       - 결제 금액(서버가 계산/확정한 값)
     * @param {Object} buyer        - 구매자 정보(email/name/tel/addr/postcode)
     * @returns {Promise<{imp_uid:string, merchant_uid:string}>}
     *
     * 비고
     *  - IMP.init(...)은 페이지 내 1회만 호출되면 됨(재호출 무해)
     *  - 오류 시 PG에서 내려준 error_code/error_msg를 래핑해 사용자에게 안내
     */
    function requestPayWithPortOne({ merchant_uid, name, amount, buyer }) {
        return new Promise((resolve, reject) => {
            const { IMP } = window;
            if (!IMP) return reject(new Error("결제 모듈(PortOne)이 로드되지 않았습니다."));
            IMP.init(PORTONE_MERCHANT_CODE);

            console.log("[PAY] merchant_uid =", merchant_uid, "type:", typeof merchant_uid);
            console.log("[PAY] amount       =", amount,       "type:", typeof amount);

            IMP.request_pay({
                pg: "html5_inicis",
                pay_method: "card",
                merchant_uid,
                name,
                amount,
                currency: "KRW",
                buyer_email:   buyer.email || "",
                buyer_name:    buyer.name  || "",
                buyer_tel:     buyer.tel   || "",
                buyer_addr:    buyer.addr  || "",
                buyer_postcode:buyer.postcode || "",
            }, function (rsp) {
                if (rsp.success) resolve({ imp_uid: rsp.imp_uid, merchant_uid: rsp.merchant_uid });
                else {
                    const base = rsp.error_msg || "결제에 실패했습니다.";
                    const msg = rsp.error_code ? `${base} (코드: ${rsp.error_code})` : base;
                    reject(new Error(msg));
                }
            });
        });
    }

    // === [필수 약관 동의] 결제 버튼 활성/비활성 제어 ===
    (function initAgreementGating(){
        const $payBtns  = $('.btn-pay');
        const $agreeAll = $('#agreeAll');
        const $required = $('.co-agree-list input[required]');

        // 버튼 활성/비활성 갱신
        function updatePayEnabled() {
            const allChecked = $required.toArray().every(ch => ch.checked);
            $payBtns.prop('disabled', !allChecked);
            // 전체동의 체크 상태 동기화
            if ($agreeAll.length) $agreeAll.prop('checked', allChecked);
        }

        // 전체동의 클릭 → 하위 필수항목 일괄 토글
        $agreeAll.on('change', function () {
            $required.prop('checked', this.checked);
            updatePayEnabled();
        });

        // 개별 필수 체크박스 변경 시 버튼 상태/전체동의 동기화
        $required.on('change', updatePayEnabled);

        // 최초 1회 상태 반영(버튼이 disabled로 시작해도 여기서 해제됨)
        updatePayEnabled();

        // 안전장치: 클릭 시 마지막으로 한 번 더 검증
        $(document).on('click', '.btn-pay', function (e) {
            const ok = $required.toArray().every(ch => ch.checked);
            if (!ok) {
                e.preventDefault();
                alert('결제 진행을 위해 필수 약관에 모두 동의해 주세요.');
            }
        });
    })();
    /**
     * 결제 버튼 클릭 플로우
     *  1) 필수값 확인(mb_idx)
     *  2) 화면 계산치(hidden) 읽기(참고용)
     *  3) purchaseType에 따라 payload 구성
     *     - CART : 장바구니 기반
     *     - DIRECT: direct_pd_idx/size/color/qty 필수
     *     - 쿠폰/포인트는 coupon_type/coupon_value/client_point_discount 로 표준화해 전달
     *  4) /checkOut 호출 → 서버가 orderId/amount/orderName/buyerInfo 반환
     *     - amount는 **반드시 서버 값** 사용
     *  5) PortOne 결제창 호출(성공 시 imp_uid/merchant_uid 수신)
     *  6) /paymentComplete(verify)로 서버 검증/주문 확정
     *  7) /orderConfirmation(POST)로 완료 페이지 이동
     *
     * 버튼 중복 클릭 방지: setBusy()
     */
    $(document).on("click", ".btn-pay", async function (e) {
        e.preventDefault();

        const $btn  = $(this);
        const $form = $("#checkoutForm");

        if ($btn.data("busy") === "1") return;
        setBusy($btn, true);

        try {
            // 1) 로그인/필수값
            const mbIdx =
                $form.find('input[name="mb_idx"]').val() ||
                $("body").data("mb_idx");
            if (!mbIdx) throw new Error("로그인이 필요합니다.");

            // 화면 계산값(참고용)
            // 화면 계산값(참고용) — finalRaw는 참고만, 쿠폰/포인트는 서버 동기화 후 다시 읽음
            let finalRaw = Number($form.find('input[name="finalAmountRaw"]').val() || 0);
            let coupRaw  = Number($form.find('input[name="couponDiscountRaw"]').val() || 0);
            let pointRaw = Number($form.find('input[name="pointDiscountRaw"]').val() || 0);

            // 👉 purchaseType은 JSP에서 내려주는 hidden(#purchaseType)을 우선 사용
            //   - cart|direct → 소문자 후 로깅
            //   - 서버에는 대문자('CART'|'DIRECT')로 보냄(서버 switch-case 가독성)
               const purchaseType = (
                $form.find('input[name="purchaseType"]').val() ||
                $('#purchaseType').val() || 'CART'
            ).toString().trim().toUpperCase(); // CART | DIRECT

            const payload = {
                mb_idx: mbIdx,
                // 서버 호환을 위해 두 키 모두 전송
                purchase_type: purchaseType,          // e.g. CART / DIRECT
                purchaseType:  purchaseType,
                // (선택) 클라이언트 계산치 전달 — 서버 재계산이 우선
                client_final_amount: String(finalRaw),
                client_coupon_discount: String(coupRaw),
                client_point_discount: String(pointRaw),
            };

            // 밑에 두 값은 Controller?type=checkOut에 같이 전달된다.그리고 서버에서 검증/저장까지
            // 사용자가 고른 배송지 ID
            const addrIdx = $('#addressSelect').val(); // <select name="ar_idx">의 value
            if (addrIdx) payload.ar_idx = String(addrIdx);

            // 배송 요청 메모 (드롭다운 vs 직접입력)

            const memoSelVal = $('#shippingMemo').val() || '';
            const memoCustomVal = $('#shippingMemoCustom').val() || '';
            let shippingMemo = '';
            if (memoSelVal === 'CUSTOM') shippingMemo = memoCustomVal.trim();
            else shippingMemo = memoSelVal.trim();

            if (shippingMemo) payload.shipping_memo = shippingMemo;

            // ==== 쿠폰/포인트 → 서버 표준 키로 전달 ====
            // 쿠폰: coupon_type = RATE|AMOUNT (또는 2|1 대응), coupon_value = 숫자
            // 쿠폰/포인트 → 서버 표준 키로 전달
            (function attachCouponAndPointForServer(){
                try {
                    const selOpt = $couponSel[0]?.selectedOptions?.[0];
                    if (selOpt) {
                        const $opt = $(selOpt);
                        // 정책 정보
                        const rawType = String($opt.data('type') ?? '').trim().toUpperCase(); // RATE|AMOUNT|2|1
                        const amount  = toNumber($opt.data('amount'));
                        if (amount > 0 && rawType) {
                            const normType = rawType === '2' ? 'RATE' : (rawType === '1' ? 'AMOUNT' : rawType);
                            payload.coupon_type  = normType;
                            payload.coupon_value = String(amount);
                        }
                        // ✅ 사용 쿠폰 인스턴스 PK
                        const cpIdx = $opt.data('cp_idx');     // ← option에 data-cp_idx가 있어야 함
                        if (cpIdx) payload.cp_idx = String(cpIdx);
                    }

                    const clientPoint = toNumber($pointInput.val());
                    if (clientPoint > 0) payload.client_point_discount = String(clientPoint);
                } catch (e) {
                    console.warn('[checkout] coupon/point attach failed:', e);
                }
            })();

            // 디버깅 가이드: 서버로 전달되는 필수 키/쿠폰/포인트를 한눈에 확인
            console.log('[checkout] payload keys =', Object.keys(payload));
            console.log('[checkout] coupon_type/value, point =', payload.coupon_type, payload.coupon_value, payload.client_point_discount);


            if (purchaseType === 'DIRECT') {
                // 즉시구매 필수 파라미터 (폼 hidden 우선, 없으면 대체 히든)
                const pdIdx      = ($form.find('input[name="pd_idx"]').val()      || $('input[name="direct_pd_idx"]').val()   || '').trim();
                const sizeLabel  = ($form.find('input[name="sizeLabel"]').val()   || $('input[name="direct_size"]').val()     || '').trim();
                const colorLabel = ($form.find('input[name="colorLabel"]').val()  || $('input[name="direct_color"]').val()    || '').trim();
                const quantity   = ($form.find('input[name="quantity"]').val()    || $('input[name="direct_qty"]').val()      || '').trim();

                if (!pdIdx || !sizeLabel || !colorLabel || !quantity) {
                    throw new Error("즉시구매 정보가 부족합니다. (상품/사이즈/색상/수량)");
                }
                payload.direct_pd_idx = pdIdx;
                payload.direct_size   = sizeLabel;
                payload.direct_color  = colorLabel;
                payload.direct_qty    = quantity;
            }

            // 3) ★ 서버에 checkout 요청 → 주문 초안/최신 금액/구매자정보 수신
            const checkout = await postJSON(ENDPOINTS.checkout, payload);
            if (!checkout.success) throw new Error(checkout.message || "결제 준비에 실패했습니다.");

            // amount or totalPrice → 안전 숫자화
            const amount   = toNumber(checkout.amount ?? checkout.totalPrice);
            const orderId  = String(checkout.orderId || '').trim();   // merchant_uid
            const orderName= checkout.orderName || "주문 결제";
            const buyer    = checkout.buyerInfo || { email:"", name:"", tel:"", addr:"", postcode:"" };

            // /checkOut 응답 처리 시(PortOne 호출 전에)
            (function syncPriceFromServer(d, amt){
                const n = (v) => Number(String(v).replace(/[^\d.-]/g, '')) || 0;
                const fmt = (x) => x.toLocaleString();
                const won = (v) => `${fmt(n(v))}원`;

                const $rows = $('.co-price .row'); // 0=상품금액, 1=배송비

                if (d.productTotal != null && $rows.eq(0).length) {
                    $rows.eq(0).find('dd b').text(won(d.productTotal));
                }
                if (d.shippingFee != null && $rows.eq(1).length) {
                    // 0원이면 "0원 (무료배송)" 같이 표시하고 싶다면:
                    const shipTxt = n(d.shippingFee) === 0 ? '0원 (무료배송)' : won(d.shippingFee);
                    $rows.eq(1).find('dd').text(shipTxt);
                }
                if (d.productTotal != null) baseProduct = n(d.productTotal);
                if (d.shippingFee  != null) shippingFee  = n(d.shippingFee);

                if ($('#couponDisc').length) $('#couponDisc').text(fmt(n(d.couponDisc || 0)));
                if ($('#pointDisc').length)  $('#pointDisc').text(fmt(n(d.pointDisc  || 0)));

                if ($('#finalAmount').length) $('#finalAmount').text(fmt(n(amt)));
                if ($('#payBtnText').length)  $('#payBtnText').text(`결제하기 (${fmt(n(amt))}원)`);

                // hidden도 서버 기준으로 반영(서버 검증 참고치)
                $('#checkoutForm').find('input[name="finalAmountRaw"]').val(n(amt));
                $('#checkoutForm').find('input[name="couponDiscountRaw"]').val(n(d.couponDisc || 0));
                $('#checkoutForm').find('input[name="pointDiscountRaw"]').val(n(d.pointDisc || 0));
            })(checkout, amount);

            // 이후 recalc()가 UI를 다시 덮어쓰지 않게 잠금
            isServerLocked = true;

            // 동기화된 hidden에서 다시 읽어 서버 검증에 사용
            finalRaw = Number($form.find('input[name="finalAmountRaw"]').val() || 0);
            coupRaw  = Number($form.find('input[name="couponDiscountRaw"]').val() || 0);
            pointRaw = Number($form.find('input[name="pointDiscountRaw"]').val() || 0);

            console.log("[PAY] purchaseType =", purchaseType);
            console.log("[PAY] merchant_uid =", orderId, "type:", typeof orderId);
            console.log("[PAY] amount       =", amount,  "type:", typeof amount);

            if (!orderId || !Number.isFinite(amount) || amount <= 0) {
                throw new Error("결제 금액/주문번호가 유효하지 않습니다.");
            }

            // 4) PortOne 결제
            const pay = await requestPayWithPortOne({
                merchant_uid: orderId,
                name:   orderName,
                amount: amount,
                buyer,
            });

            // 5) 서버 검증 + 주문 확정
            const verified = await postJSON(ENDPOINTS.verify, {
                mb_idx: mbIdx,
                imp_uid: pay.imp_uid,
                merchant_uid: pay.merchant_uid,
                amount: String(amount),
                coupon_discount: String(coupRaw),
                point_discount:  String(pointRaw),
                purchase_type: purchaseType,   // 서버 기록용
                purchaseType:  purchaseType,
                cp_mb_idx: payload.mc_idx || '',
                cp_idx: payload.cp_idx || ''
            });
            if (!verified.success) throw new Error(verified.message || "서버 검증에 실패했습니다.");

            // 6) 주문완료 페이지로 이동(POST redirect)
            const doneOrderId = verified.orderId || orderId;
            const go = document.createElement("form");
            go.method = "POST";
            go.action = ENDPOINTS.done;
            go.innerHTML = `<input type="hidden" name="orderId" value="${doneOrderId}">`;
            document.body.appendChild(go);
            go.submit();

        } catch (err) {
            console.error("[결제 오류]", err);
            alert(err.message || "결제 처리 중 오류가 발생했습니다.");
        } finally {
            setBusy($btn, false);
        }

    });

});