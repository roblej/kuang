function openCouponModal() {
    $('#couponModal').fadeIn();

    // 모달 열릴 때 현재 조건값 기준으로 UI 초기화
    toggleFieldsByCondition();
}

function closeCouponModal() {
    $('#couponModal').fadeOut();
    resetCouponForm();
}

// submitCoupon 맨 위에 임시 유효성 검사

function submitCoupon() {
    // console.log('[submitCoupon] called');
    const $form = $('#couponForm');
    const cond  = $form.find('select[name="p_auto_condition"]').val();
    const $start = $form.find('input[name="p_start_date"]');
    const $end   = $form.find('input[name="p_end_date"]');
    const $vdays = $form.find('input[name="p_valid_days"]');

    // 1) 조건별 필드 제어/검증
    if (cond === 'signup' || cond === 'birthday') {
        // 시작/종료일은 안 보냄(비활성화하면 serialize 대상에서도 제외됨)
        $start.val('').prop('disabled', true).prop('required', false);
        $end.val('').prop('disabled', true).prop('required', false);
        // 유효기간(일) 없으면 기본 30일
        if (!$vdays.val()) $vdays.val(30);
    } else {
        // 전체/등급 정책: 기간 또는 유효기간(일) 중 하나는 필요
        $start.prop('disabled', false).prop('required', false);
        $end.prop('disabled', false).prop('required', false);
        if (!$start.val() && !$end.val() && !$vdays.val()) {
            alert('"시작/종료일" 또는 "유효기간(일)" 중 하나는 입력하세요.');
            return;
        }
    }

    // 전체/등급 정책인데 유효기간(일)을 비웠다면, 아예 전송하지 않게 disable
    //현재 이거때문에 유효기간이 안받와지는듯 아마도 전송할때 계속 disable 된 상태로 전송하는느낌?
    // if (cond !== 'signup' && cond !== 'birthday' && !$vdays.val()) {
    //     $vdays.prop('disabled', true);   // ← serialize에서 빠짐
    // }

    // 2) 직렬화 (disabled 필드는 자동 제외됨)
    const formData = $form.serialize();
    const editId = $form.data('edit-id');

    // 3) 기존 Ajax 흐름 그대로
    if (editId) {
        $.ajax({
            url: contextPath + '/Controller?type=couponpolicyupdate',
            type: 'POST',
            data: formData + '&policy_id=' + editId,
            success: function () {
                alert('쿠폰이 수정되었습니다!');
                closeCouponModal();
                location.reload();
            },
            error: function (xhr, status, err) {
                // console.error('UPDATE AJAX ERROR');
                // console.error('status:', xhr.status);
                // console.error('responseText:', xhr.responseText); // ★ 서버 에러 메시지 확인
                // console.error('statusText:', xhr.statusText);
                // console.error('err:', err);
                alert('쿠폰 수정에 실패했습니다. 값을 정확히 입력해주세요.');
            }
        });
    } else {
        $.ajax({
            url: contextPath + '/Controller?type=couponpolicyinsert',
            type: 'POST',
            data: formData,
            success: function () {
                alert('쿠폰이 등록되었습니다!');
                closeCouponModal();
                location.reload();
            },
            error: function (xhr, status, err) {
                // console.error('INSERT AJAX ERROR');
                // console.error('status:', xhr.status);
                // console.error('responseText:', xhr.responseText); // ★ 여기 출력 복사해서 보내줘
                // console.error('statusText:', xhr.statusText);
                // console.error('err:', err);
                alert('등록에 실패하였습니다. 값을 정확히 입력해주세요.');
            }
        });
    }
}


// 발급조건 변경 시 시작/종료일 비활성화/활성화 + 유효기간 입력 토글
function toggleFieldsByCondition() {
    const cond = $('#couponForm select[name="p_auto_condition"]').val();
    const $start = $('#couponForm input[name="p_start_date"]');
    const $end   = $('#couponForm input[name="p_end_date"]');
    const $validWrap = $('#validDaysWrap');

    if (cond === 'signup' || cond === 'birthday') {
        $start.val('').prop('disabled', true).prop('required', false);
        $end.val('').prop('disabled', true).prop('required', false);
        // 유효기간을 보이게 함
        $validWrap.show();
    } else {
        // 전체,등급 정책 기간도 가능, 유효기간(일)도 옵션
        $start.prop('disabled', false).prop('required', false); // 필요시 required 유지 원하면 true로
        $end.prop('disabled', false).prop('required', false);
        $validWrap.show(); // 옵션으로 보여지게 함 숨기려면 .hide()로 변경 가능한데 나중에 ui보고 변경예정
    }
}

//쿠폰 삭제를 위한 함수
function deleteSelectedPolicies() {
    const selectedIds = [];
    $('.coupon-table tbody tr').each(function () {
        const checkbox = $(this).find('.coupon-checkbox');
        if (checkbox.is(':checked')) {
            const policyId  = $(this).data('id');
            if (policyId) selectedIds.push(policyId);
        }
    });
    if (selectedIds.length === 0) {
        alert("삭제할 쿠폰 정책을 선택하세요");
        return;
    }
    if (!confirm("정말 삭제하시겠습니까?"))
        return;

    $.ajax({
        url: contextPath +"/Controller?type=couponpolicydelete",
        type: "POST",
        traditional: true,
        data: { policyIds: selectedIds },
        success: function () {
            alert("삭제 완료");
            location.reload();
        },
        error: function () {
            alert("삭제 실패");
        }
    });
}

$(document).ready(function () {
    $('.btn-create').on('click', openCouponModal);
    $('.btn-delete').on('click', deleteSelectedPolicies);

    // 관리(수정) 버튼 클릭 시 값 채워넣기
    $(document).on('click', '.btn-manage', function () {
        const btn = $(this);

        //모달에 넣어놓은값 일단 가져옴
        const policyId   = btn.data('policy-id');
        const name       = btn.data('name');
        const type       = btn.data('type');
        const discount   = btn.data('discount');
        const minPrice   = btn.data('min-price');
        const text       = btn.data('text');
        const targetType = btn.data('target-type');
        const startDate  = btn.data('start-date');
        const endDate    = btn.data('end-date');
        const autoCond   = btn.data('auto-condition');
        const validDays  = btn.data('valid-days'); //수정 모달에 유효기간(일) 채우기 대비


        $('#couponForm input[name="p_name"]').val(name);
        $('#couponForm select[name="p_type"]').val(type);
        $('#couponForm input[name="p_discount_value"]').val(discount);
        $('#couponForm input[name="p_min_price"]').val(minPrice);
        $('#couponForm textarea[name="p_text"]').val(text);
        $('#couponForm select[name="p_target_type"]').val(targetType);
        $('#couponForm input[name="p_start_date"]').val(startDate);
        $('#couponForm input[name="p_end_date"]').val(endDate);
        $('#couponForm select[name="p_auto_condition"]').val(autoCond);
        $('#couponForm input[name="p_valid_days"]').val(validDays); // 사용기간 추가

        // 숨겨진 policy_id도 저장 (수정 시 사용)
        $('#couponForm').data('edit-id', policyId);

        // 조건에 따라 필드 토글
        toggleFieldsByCondition();

        // 모달 열기
        $('#couponModal').fadeIn();
    });

    // 발급조건이 바뀔 때마다 토글
    $('#couponForm select[name="p_auto_condition"]').on('change', toggleFieldsByCondition);
});

//닫을때 정보 초기화 (기존 + p_valid_days 초기화 추가)
function resetCouponForm() {
    const form = $('#couponForm');
    form.find('input[type="text"], input[type="number"], input[type="date"], textarea').val('');
    form.find('select').prop('selectedIndex', 0);
    form.removeData('edit-id');

    // 비활성화 풀기 + 숨김 초기화
    $('#couponForm input[name="p_start_date"]').prop('disabled', false).prop('required', false);
    $('#couponForm input[name="p_end_date"]').prop('disabled', false).prop('required', false);
    $('#couponForm input[name="p_valid_days"]').prop('disabled',false);
    $('#validDaysWrap').hide();
}
