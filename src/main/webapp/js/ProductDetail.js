// ===== 페이지의 동적 기능을 위한 JavaScript 코드 =====

// 기능 1: 썸네일 클릭 시 메인 이미지 교체
// 상품 상세 페이지의 썸네일 이미지를 클릭했을 때, 메인 이미지를 해당 썸네일의 이미지로 바꾸고
// 클릭된 썸네일에 'is-active' 클래스를 추가하여 시각적으로 활성화 상태를 표시합니다.
document.querySelectorAll('.pd-media .thumb').forEach(function(btn){
    // 모든 썸네일 버튼(.thumb)에 클릭 이벤트 리스너를 추가합니다.
    btn.addEventListener('click', function(){
        // 클릭된 썸네일 버튼의 `data-src` 속성 값을 가져옵니다.
        // 이 값은 보통 메인 이미지로 교체할 이미지의 URL을 담고 있습니다.
        const src = this.dataset.src;

        // 메인 이미지 요소(`id="pdMainImg"`)의 `src` 속성을 위에서 가져온 URL로 변경합니다.
        document.getElementById('pdMainImg').src = src;

        // 모든 썸네일 버튼에서 'is-active' 클래스를 제거하여 비활성화 상태로 만듭니다.
        document.querySelectorAll('.pd-media .thumb').forEach(b => b.classList.remove('is-active'));

        // 현재 클릭된 썸네일 버튼에만 'is-active' 클래스를 추가하여 활성화 상태를 표시합니다.
        this.classList.add('is-active');
    });
});

// 기능 2: 하단 탭 전환 기능
// 상품 상세 설명, 후기 등의 탭 버튼을 클릭했을 때, 해당 내용(패널)을 보여주는 기능입니다.
document.querySelectorAll('.pd-tabs .tab').forEach(function(tab){
    // 모든 탭 버튼(.tab)에 클릭 이벤트 리스너를 추가합니다.
    tab.addEventListener('click', function(){
        // 클릭된 탭 버튼의 `data-tab` 속성 값을 가져옵니다. (예: 'detail', 'review')
        // 이 값은 어떤 패널을 보여줄지 결정하는 키 역할을 합니다.
        const key = this.dataset.tab;

        // 모든 탭 버튼을 순회하며, 클릭된 탭에만 'is-active' 클래스를 토글(추가/제거)합니다.
        // `t === tab`은 현재 순회 중인 탭 요소(`t`)가 클릭된 탭 요소(`tab`)와 동일한지 확인하는 조건입니다.
        document.querySelectorAll('.pd-tabs .tab').forEach(t => t.classList.toggle('is-active', t === tab));

        // 모든 패널(.panel)을 순회합니다.
        document.querySelectorAll('.pd-panels .panel').forEach(p => {
            // 현재 패널(`p`)의 `id`가 `panel-` + `key` 값과 일치하는지 확인하여 활성화 여부를 결정합니다.
            // 예를 들어, `key`가 'review'라면 `p.id === 'panel-review'`를 확인합니다.
            const active = p.id === 'panel-' + key;

            // 패널의 `hidden` 속성을 `!active` 값으로 설정하여 패널을 숨기거나 보이게 합니다.
            // `active`가 `true`일 경우 `hidden`은 `false`가 되어 패널이 보이고,
            // `active`가 `false`일 경우 `hidden`은 `true`가 되어 패널이 숨겨집니다.
            p.hidden = !active;

            // 활성화된 패널에만 'is-active' 클래스를 토글하여 시각적 효과를 부여합니다.
            p.classList.toggle('is-active', active);
        });
    });
});

// 기능 3: jQuery – 사이즈 선택 시 색상 목록 AJAX 로드 + 구매 버튼 활성화/비활성화
// 사이즈 선택 시 서버에서 해당 사이즈에 맞는 색상 목록을 비동기(AJAX)로 가져오고,
// 사이즈와 색상 선택 상태에 따라 구매 버튼을 활성화하거나 비활성화합니다。
$(function() {
    // 문서가 로드되면 실행되는 jQuery 코드 블록입니다。

    // 기능 4: 답글 버튼 클릭 시 답글 섹션 토글
    $(document).on('click', '.toggle-replies-btn', function() {
        const targetId = $(this).data('target');
        const $repliesContainer = $('#' + targetId);
        $repliesContainer.slideToggle(); // Use slideToggle for a smooth animation
    });

    // 관련 jQuery 요소를 변수에 저장합니다.
    let $pd = $("#pd"); // 상품 정보를 담고 있는 컨테이너
    let pdId = $pd.data("productId"); // 상품 ID를 가져옵니다. (HTML의 data-product-id 속성)
    let $size = $("#sizeSelect"); // 사이즈 선택 `<select>` 요소
    let $color = $("#colorSelect"); // 색상 선택 `<select>` 요소
    let $form = $("#buyNowForm"); // 구매 폼 요소
    let $btn = $form.find(".btn-buy"); // 구매 버튼 요소

    // 초기 상태 세팅
    setBuyState(); // 버튼 초기 비활성화/활성화 상태 반영
    // 페이지 진입 시 사이즈가 이미 선택되어 있다면 색상 목록을 불러오도록 트리거
    if ($size.val()) {
        $size.trigger("change");
    }

    // 선택된 사이즈와 색상 값을 hidden input 필드에 동기화하는 함수
    function syncHidden() {
        // 'size' 이름을 가진 hidden input 필드에 선택된 사이즈 값을 설정합니다.
        $form.find('input[name="size"]').val($size.val() || "");
        // 'color' 이름을 가진 hidden input 필드에 선택된 색상 값을 설정합니다.
        $form.find('input[name="color"]').val($color.val() || "");
    }

    // 구매 버튼의 활성화/비활성화 상태를 설정하는 함수
    function setBuyState() {
        // 사이즈가 선택되었는지 확인합니다. (값이 존재하면 true)
        let hasSize = !!$size.val();
        // 색상 선택 드롭다운이 존재하고 비활성화 상태가 아닌지 확인합니다.
        let needColor = $color.length && !$color.prop("disabled");
        // 색상 선택이 필요하지 않거나(needColor가 false) 색상이 선택되었는지 확인합니다.
        let hasColor = !needColor || !!$color.val();

        // `hasSize`와 `hasColor`가 모두 `true`일 때만 구매 버튼을 활성화합니다.
        // `!(hasSize && hasColor)`가 `true`이면 버튼이 비활성화됩니다.
        $btn.prop("disabled", !(hasSize && hasColor));
    }

    // 색상 선택 드롭다운을 초기 상태로 되돌리는 함수
    function resetColor() {
        // 색상 드롭다운을 비활성화합니다.
        $color.prop("disabled", true)
            // 내부의 모든 옵션을 비우고
            .empty()
            // "색상 선택"이라는 기본 옵션을 추가합니다.
            .append('<option value="" selected disabled>색상 선택</option>');
    }

    // 사이즈 드롭다운의 값이 변경될 때 발생하는 이벤트
    $size.on("change", function () {
        // 색상 드롭다운을 초기화합니다.
        resetColor();
        let sizeVal = $size.val();

        // 상품 ID나 사이즈 값이 없으면 더 이상 진행하지 않습니다.
        if (!pdId || !sizeVal) {
            syncHidden();
            setBuyState();
            return;
        }

        // AJAX 호출을 통해 서버로부터 해당 사이즈에 맞는 색상 목록을 가져옵니다.
        $.ajax({
            url: "/Controller", // 색상 정보를 가져올 서버의 URL
            method: "POST",    // HTTP 요청 방식
            dataType: "json",  // 서버에서 받을 데이터 형식
            data: {            // 서버로 보낼 데이터
                type: "colorsBySize",
                pd_idx: pdId,
                size: sizeVal
            }
        }).done(function (list) {
            // AJAX 호출이 성공하면 이 함수가 실행됩니다.
            // 받아온 색상 목록(list)을 순회하며 색상 드롭다운에 옵션을 추가합니다.
            $.each(list || [], function (_, c) {
                $color.append($('<option>', {value: c, text: c}));
            });
            // 받아온 목록이 존재하면 색상 드롭다운을 활성화합니다.
            $color.prop("disabled", !(list && list.length));
            // 색상 옵션이 1개뿐이면 자동 선택 후 change 트리거
            if (list && list.length === 1) {
                $color.val(list[0]).trigger("change");
            }
        }).fail(function (xhr, status, err) {
            // AJAX 호출이 실패하면 이 함수가 실행됩니다.
            // 콘솔에 에러를 기록하고, 사용자에게 알림창을 띄웁니다.
            console.error("[colorsBySize] AJAX fail", status, err);
            alert("색상 정보를 불러오지 못했습니다.");
        }).always(function () {
            // AJAX 호출 성공/실패 여부와 관계없이 항상 이 함수가 실행됩니다.
            // hidden input 값을 동기화하고 구매 버튼 상태를 업데이트합니다.
            syncHidden();
            setBuyState();
        });
    });

    // 색상 선택 드롭다운(#colorSelect)의 값이 변경될 때 발생하는 이벤트
    // 색상 선택 드롭다운 변경 이벤트
    $color.on("change", function () {
        syncHidden();   // hidden input 값 업데이트
        setBuyState();  // 버튼 상태 업데이트

        let pdId = $pd.length ? $pd.data("productId") : null;
        let size = $size.val();
        let color = $color.val();

        if (!pdId || !size || !color) return;

        $.ajax({
            url: "/Controller",
            method: "POST",
            dataType: "json",
            data: {
                type: "stockByOption",
                pd_idx: pdId,
                size: size,
                color: color
            }
        }).done(function (res) {
            let qty = (res && typeof res.stock === "number") ? res.stock : 0;
            $("#optionStock").text(qty > 0 ? "재고 있음!" : "품절");
        }).fail(function () {
            $("#optionStock").text("재고 확인 실패");
        });
    });
    // 구매 버튼 클릭 시 검증 후 제출
    $btn.on("click", function (e) {
        // 폼 내 버튼이 submit이면 기본 제출을 막고 수동으로 검증
        e.preventDefault();

        // 최신 선택값 동기화
        syncHidden();
        setBuyState();

        const hasSize = !!$size.val();
        const needColor = $color.length && !$color.prop("disabled");
        const hasColor = !needColor || !!$color.val();

        if (!hasSize) {
            alert("사이즈를 선택해 주세요.");
            $size.focus();
            return;
        }
        if (needColor && !hasColor) {
            alert("색상을 선택해 주세요.");
            $color.focus();
            return;
        }

        // 검증 통과 → 폼 제출
        $form.trigger("submit");
    });

});

// ===== 비동기 찜하기 기능 추가 =====
$(function() {
    $('#wishBtn').on('click', function() {
        const wishBtn = $(this);
        const productId = wishBtn.data('product-id');
        const memberId = $('#pd').data('member-id'); // main 태그에서 사용자 ID 가져오기

        // 로그인 여부 확인
        if (!memberId) {
            alert('로그인이 필요합니다.');
            location.href = '/Controller?type=login'; // 로그인 페이지 경로
            return;
        }

        // 서버로 보낼 데이터
        const payload = {
            wi_pd_idx: productId,
            wi_mb_idx: memberId
        };

        // AJAX 요청
        $.ajax({
            url: '/Controller?type=toggleWish', // 찜 상태를 토글하는 새로운 Action
            method: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(response) {
                if (response.status === 'success') {
                    // 응답에 따라 버튼 상태 변경
                    if (response.wished) {
                        wishBtn.addClass('active').html('♥'); // 찜 추가됨
                    } else {
                        wishBtn.removeClass('active').html('♡'); // 찜 삭제됨
                    }
                } else {
                    // 서버에서 보낸 에러 메시지 표시
                    alert(response.message || '찜 처리 중 오류가 발생했습니다.');
                }
            },
            error: function() {
                alert('서버와 통신 중 오류가 발생했습니다.');
            }
        });
    });
});
