;(function($) {
    // 삭제 버튼 클릭 이벤트
    $(document).on('click', '#delNotice', function () {
        //선택한 회원 받아올 변수
        const selectedIds = CheckedNoticeIds();

        if (selectedIds.length === 0) {
            alert('삭제할 공지를 선택하세요');
            return;
        }

        if (!confirm('선택한 공지를 정말 삭제하시겠습니까?'))
            return;

        // Ajax 요청
        $.ajax({
            url: contextPath + '/Controller?type=delNotice',
            method: 'POST',
            data: { bd_ids: selectedIds.join(',') },
            success: function () {
                alert('삭제가 완료되었습니다');
                // 기존 검색창 함수 재실행 (검색어 유지)
                location.reload();
            },
            error: function () {
                alert('삭제 중 오류가 발생했습니다.');
            }
        });
    });

    // 체크박스에서 선택된 공지 받아옴
    function CheckedNoticeIds() {
        const bd_ids = [];
        $('.row-check:checked').each(function () {
            bd_ids.push($(this).val());
        });
        return bd_ids;
    }

})(jQuery);
