;(function ($) {
    // 메모 아이콘 클릭시 메모 모달 열기
    $(document).on('click', '.memo-icon', function (e) {
        //클릭된 메모 아이콘을 this(아이콘)을 jquery객체로 감싼거
        const $icon = $(this); //즉 클릭한 아이콘 요소임

        const $tr = $icon.closest('tr');//해당 아이콘이 포함된 가장 가까운 tr을 찾음

        //jsp에서 data-* 이런식으로 만들어놓은 idx값을 가져옴
        const adIdx = $tr.data('idx');  // 더 안전하고 명확하게 ad_idx 가져옴

        //클릭된 아이콘의 현재 위치를 계산하는함수 이게 있어야 메모를 원하는 위치에 열 수 있음
        const offset = $icon.offset();

        //모달 위치 조정및 보여주기
        $('#memoModal')
            .css({
                top: offset.top + 25,
                left: offset.left - 50
            })
            .removeClass('hidden')
            .data('ad_idx', adIdx); // 모달에 ad_idx 저장

        loadMemo(adIdx); // 메모 불러오기 호출
    });

    // 메모 불러오기 함수
    function loadMemo(adIdx) {
        $.ajax({
            url: contextPath + '/Controller',
            method: 'GET',
            data: {
                type: 'loadadMemo',
                ad_idx: adIdx
            },
            success: function (response) {
                $('#memoContent').val(response || '');
            },
            error: function () {
                console.warn('메모 불러오기에 실패했습니다.');
                $('#memoContent').val('');
            }
        });
    }
    // 메모 저장
    $(document).on('click', '#memoSaveBtn', function () {
        const memo = $('#memoContent').val().trim();
        const adIdx = $('#memoModal').data('ad_idx');  //여기서 제대로 들어와야 함

        console.log('저장 시 ad_idx:', adIdx); // 꼭 확인해보기

        if (!memo) {
            alert('메모를 입력해주세요.');
            return;
        }

        $.ajax({
            url: contextPath + '/Controller',
            method: 'POST',
            data: {
                type: 'saveadMemo',
                ad_idx: adIdx,
                memo: memo
            },
            success: function () {
                alert('메모 저장 완료!');
                closeMemoModal();
            },
            error: function () {
                alert('메모 저장에 실패했습니다.');
            }
        });
    });

    // 메모 닫기
    $(document).on('click', '#memoCloseBtn', closeMemoModal);

    function closeMemoModal() {
        $('#memoContent').val(''); //닫을때 텍스트 초기화임
        $('#memoModal').addClass('hidden');
    }

})(jQuery);
