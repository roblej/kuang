;(function($) {
    // 삭제 버튼 클릭 이벤트
    $(document).on('click', '#delfaq', function () {
        //선택한 질문 받아올 변수
        const selectedIds = CheckedFaqIds();

        if (selectedIds.length === 0) {
            alert('삭제할 질문을 선택하세요');
            return;
        }

        if (!confirm('선택한 질문을 정말 삭제하시겠습니까?'))
            return;

        // Ajax 요청
        $.ajax({
            url: contextPath + '/Controller?type=delfaq',
            method: 'POST',
            data: { bd_ids: selectedIds.join(',') },
            success: function () {
                alert('삭제가 완료되었습니다');
                location.reload();
            },
            error: function () {
                alert('삭제 중 오류가 발생했습니다.');
            }
        });
    });

    // 체크박스에서 선택된 질문 받아옴
    function CheckedFaqIds() {
        const bd_ids = [];
        $('.row-check:checked').each(function () {
            bd_ids.push($(this).val());
        });
        return bd_ids;
    }

})(jQuery);