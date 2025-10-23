// 문서 준비
$(document).ready(function () {

    // mb_idx 안전 획득 헬퍼
    function getMbIdx() {
        // 체크아웃 폼의 hidden에서 먼저 시도
        const v1 = $('#checkoutForm input[name="mb_idx"]').val();
        // 버튼 data-속성에서 시도
        const v2 = $('#btn-checkout').data('mb_idx');
        // body data-속성에서 시도
        const v3 = $('body').data('mb_idx');
        // 우선순위대로 첫 번째 truthy 값을 문자열로 반환(없으면 빈문자)
        return (v1 && String(v1).trim())
            || (v2 != null ? String(v2).trim() : '')
            || (v3 != null ? String(v3).trim() : '');
    }

    // 금액 포맷(천 단위 콤마)
    const fmt = n => n.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');

    // 한 행(아이템) 수량 변경 시: 화면만 즉시 반영
    function recalcRow($row) {
        // 현재 행의 수량 값 읽기(정수, 실패 시 0)
        const qty = parseInt($row.find('.qty-input').val(), 10) || 0;

        // 단가: 행 data → (백업) 버튼 data-unit-price
        const unit =
            parseInt($row.data('unit-price'), 10)
            || parseInt($row.find('.qty-btn.plus').data('unit-price'), 10)
            || parseInt($row.find('.qty-btn.minus').data('unit-price'), 10)
            || 0;

        const lineTotal = qty * unit;
        return { qty, lineTotal };
    }

    // 하단 합계(총 수량/총 금액) 다시 계산
    function recalcTotals() {
        let totalQty = 0;     // 총 수량 누적값
        let totalPrice = 0;   // 총 금액 누적값

        // 모든 장바구니 행 순회
        $('.cart-item').each(function () {
            // 행별로 즉시 계산한 결과 받기
            const {qty, lineTotal} = recalcRow($(this));
            // 누적
            totalQty += qty;
            totalPrice += lineTotal;
        });

        // 합계를 하단 영역에 반영
        $('#totalItemsDisplay').text(totalQty);           // 총 개수
        $('#totalPriceDisplay').text(fmt(totalPrice));    // 총 금액(천단위 포맷)
    }

    // 한 행 서버 반영(폼-인코드; 컨트롤러에 동기화)
    function syncRow($row) {
        const mbIdx = getMbIdx(); // 사용자 고유 식별자 획득
        if (!mbIdx) {
            console.warn('[cart] mb_idx 누락으로 서버 동기화 생략');
            return;
        }

        // 행 data → (백업) 버튼 data-* 순으로 안전하게
        const $plus  = $row.find('.qty-btn.plus');
        const $minus = $row.find('.qty-btn.minus');

        const pdIdx =
            String($row.data('pd-idx') || $plus.data('pd-idx') || $minus.data('pd-idx') || '');

        const sizeLabel =
            String($row.data('size') || $plus.data('size-label') || $minus.data('size-label') || '');

        const colorLabel =
            String($row.data('color') || $plus.data('color-label') || $minus.data('color-label') || '');

        const qty = parseInt($row.find('.qty-input').val(), 10) || 0;

        if (!pdIdx || !sizeLabel || !colorLabel) {
            console.warn('[cart] 필수 식별자 누락', { pdIdx, sizeLabel, colorLabel });
            return;
        }

        window.__pending = window.__pending || {};
        const key = pdIdx + '|' + sizeLabel + '|' + colorLabel;
        if (window.__pending[key]) {
            try { window.__pending[key].abort(); } catch (_) {}
        }

        const req = $.ajax({
            url: '/Controller?type=cartUpdate',
            method: 'POST',
            dataType: 'json',
            data: {
                mb_idx: mbIdx,
                pd_idx: pdIdx,
                sizeLabel: sizeLabel,
                colorLabel: colorLabel,
                quantity: qty
            }
        }).done(function () {
            recalcTotals();
        }).fail(function (xhr, status) {
            if (status !== 'abort')
                console.error('[cart] cartUpdate 실패', status, xhr.status, xhr.responseText);
        }).always(function () {
            delete window.__pending[key];
        });

        window.__pending[key] = req;
    }

    // - 버튼(수량 감소)
    $(document).on('click', '.qty-btn.minus', function (e) {
        e.preventDefault();                            // 기본 동작(폼 제출 등) 방지
        const $row = $(this).closest('.cart-item');    // 현재 버튼의 행
        const $in = $(this).siblings('.qty-input');    // 같은 행의 수량 input
        let q = parseInt($in.val(), 10) || 0;          // 현재 수량 정수화
        if (q > 1) {                                   // 최소 1개 보장
            $in.val(--q);                              // 1 감소하여 입력값 설정
            recalcTotals();                            // 화면 즉시 합계 재계산
            syncRow($row);                             // 서버 동기화(비동기)
        }
    });

    // + 버튼(수량 증가)
    $(document).on('click', '.qty-btn.plus', function (e) {
        e.preventDefault();                            // 기본 동작 방지
        const $row = $(this).closest('.cart-item');    // 현재 버튼의 행
        const $in = $(this).siblings('.qty-input');    // 같은 행의 수량 input
        let q = parseInt($in.val(), 10) || 0;          // 현재 수량
        $in.val(++q);                                  // 1 증가하여 입력값 설정
        recalcTotals();                                // 화면 즉시 합계 재계산
        syncRow($row);                                 // 서버 동기화(비동기)
    });

    // 페이지 최초 진입 시 한 번 합계 계산(초기 UI 정합성)
    recalcTotals();

    // ---------------- 기존 삭제 버튼은 그대로 사용 가능 ----------------
    $(document).on('click', '.remove-btn', function (e) {
        e.preventDefault();                          // 기본 동작 방지
        const $btn = $(this);                        // 클릭된 삭제 버튼
        const cartIdx = $btn.data('cartidx');       // 해당 행의 cart PK
        $.ajax({
            url: '/Controller?type=deleteCart',     // 삭제 액션
            method: 'POST',
            dataType: 'json',
            data: {cart_idx: cartIdx},              // 삭제 대상 PK 전달
            success: (res) => {
                if (!res.success) return alert(res.message || '삭제 실패');
                $btn.closest('.cart-item').remove(); // 화면에서 행 제거
                recalcTotals();                      // 합계 재계산
            },
            error: () => alert('삭제 중 오류가 발생했습니다.')
        });
    });

    // 주문하기 버튼(#btn-checkout) 클릭 시 실행
// 👉 화면에 보이는 장바구니 항목들을 hidden input으로 변환해서
//    기존 JSP 폼(#checkoutForm)을 통해 일반 POST 제출하는 로직
    $(document).on('click', '#btn-checkout', function (e) {
        e.preventDefault();  // a/form의 기본 동작(페이지 이동 등) 막기

        // 1) 서버에 보낼 폼 객체 가져오기
        const $form = $('#checkoutForm');
        if (!$form.length) {
            alert('주문 폼(#checkoutForm)을 찾을 수 없습니다.');
            return;
        }

        // 2) 주문 구분 플래그(order_mode) 삽입
        //    - 서버가 '즉시구매' / '장바구니주문'을 구분할 수 있도록
        let $mode = $form.find('input[name="order_mode"]');
        if (!$mode.length) {
            // 없으면 새 hidden input 생성
            $mode = $('<input>', { type: 'hidden', name: 'order_mode' }).appendTo($form);
        }
        $mode.val('CART');   // CART 주문임을 명시

        // 3) 회원 식별자(mb_idx) hidden 보장
        //    - 장바구니 테이블 조회 및 주문 생성 시 필요
        let $mbHidden = $form.find('input[name="mb_idx"]');
        if (!$mbHidden.length) {
            $mbHidden = $('<input>', { type: 'hidden', name: 'mb_idx' }).appendTo($form);
        }
        // 값 채우기: 폼 hidden → 버튼 data → body data 순서로 탐색
        $mbHidden.val((function getMbIdx() {
            const v1 = $('#checkoutForm input[name="mb_idx"]').val();
            const v2 = $('#btn-checkout').data('mb_idx');
            const v3 = $('body').data('mb_idx');
            return (v1 && String(v1).trim())
                || (v2 != null ? String(v2).trim() : '')
                || (v3 != null ? String(v3).trim() : '');
        })());

        // 4) 이전에 붙었던 장바구니 항목 hidden input 제거
        $form.find('input[name="cart_idx[]"], input[name="qty[]"]').remove();

        // 5) 현재 화면의 장바구니 행을 hidden input으로 변환
        $('.cart-item').each(function () {
            const $row = $(this);
            const crIdx = String($row.data('cartidx') || '');                 // 장바구니 PK
            const qty   = parseInt($row.find('.qty-input').val(), 10) || 0;   // 수량

            if (!crIdx || qty <= 0) return;   // 값이 없거나 수량 0 이하면 스킵

            // cart_idx[] 와 qty[] 배열 형식으로 hidden 추가
            $form.append($('<input>', { type: 'hidden', name: 'cart_idx[]', value: crIdx }));
            $form.append($('<input>', { type: 'hidden', name: 'qty[]',      value: String(qty) }));
        });

        // 6) 아무 항목도 없는 경우 주문 막기
        if (!$form.find('input[name="cart_idx[]"]').length) {
            alert('전송할 장바구니 항목이 없습니다.');
            return;
        }

        // 7) 최종적으로 폼 제출 → Controller로 POST 전송
        $form.get(0).submit();
    });

// [디버깅용] mb_idx가 주입될 위치가 아예 없으면 경고 로그 출력
    if (!$('#checkoutForm').length && !$('#btn-checkout').data('mb_idx')) {
        console.warn('[cart] mb_idx 주입 위치(#checkoutForm hidden 또는 #btn-checkout data-mb_idx) 둘 다 없음');
    }


});