;(function($) {
    // 삭제 버튼 클릭 이벤트
    $(document).on('click', '#MemberDelete', function () {
        //선택한 회원 받아올 변수
        const selectedIds = CheckedMemberIds();

        if (selectedIds.length === 0) {
            alert('삭제할 회원을 선택하세요');
            return;
        }

        if (!confirm('선택한 회원을 정말 삭제하시겠습니까?'))
            return;

        // Ajax 요청
        $.ajax({
            url: contextPath + '/Controller?type=deleteMembers',
            method: 'POST',
            data: { ids: selectedIds.join(',') },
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

    // 체크박스에서 선택된 회원 받아옴
    function CheckedMemberIds() {
        const ids = [];
        //each() 메서드는 매개 변수로 받은 것을 사용해 for in 반복문과 같이
        // 배열이나 객체의 요소를 검사할 수 있는 메서드
        $('.row-check:checked').each(function () {
            ids.push($(this).val());
        });
        return ids;
    }

})(jQuery);
