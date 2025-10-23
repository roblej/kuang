$(function () {
    // 수정 버튼 클릭
    $(document).on('click', '.edit-btn', function () {
        //선택한 열의 값 가져옴
        const $row = $(this).closest('tr');
        // 데이터 추출
        const ad_idx = $row.data('idx');
        const ad_name = $row.data('name');
        const ad_id = $row.data('id');
        const ad_brand_name = $row.data('brand_name');
        const ad_rank = $row.data('rank');
        const ad_status = $row.data('status');

        // 모달에 값 세팅
        const $form = $('#editAdminForm');
        $form.find('input[name="ad_idx"]').val(ad_idx);
        $form.find('input[name="ad_name"]').val(ad_name);
        $form.find('input[name="ad_id"]').val(ad_id);
        $form.find('input[name="ad_brand_name"]').val(ad_brand_name);
        $form.find('input[name="ad_rank"]').val(ad_rank);
        $form.find('input[name="ad_status"]').val(ad_status);

        // 모달 열기
        $('#editAdminModal').show();

    });

    // 저장 버튼
    window.submitEditAdmin = function () {
        const $form = $('#editAdminForm');
        const ad_idx = $form.find('input[name="ad_idx"]').val();
        const ad_rank = $form.find('select[name="ad_rank"]').val();
        const ad_status = $form.find('select[name="ad_status"]').val();

        if (!ad_idx) {
            alert('관리자,판매자 정보가 올바르지 않습니다.');
            return;
        }

        const data = {
            ad_idx: ad_idx,
            ad_rank: ad_rank,
            ad_status: ad_status
        };

        $.ajax({
            url: contextPath + '/Controller?type=ajaxAdminUpdate',
            type: 'POST',
            data: data,
            success: function (res) {
                if (res === 'OK') {
                    alert('관리자,판매자 정보 수정 완료!');
                    closeEditAdminModal();
                    location.reload();
                } else {
                    alert('관리자,판매자 정보 수정 실패!');
                }
            },
            error: function () {
                alert('서버 통신 실패!');
            }
        });
    };


    //위로 통일시켰으니 나중에 지우기
    function sendAdminUpdate(data) {
        $.ajax({
            url: contextPath + '/Controller?type=ajaxAdminUpdate',
            type: 'POST',
            data: data,
            success: function () {
                alert('관리자,판매자 정보 수정 완료!');
                closeEditAdminModal();
                location.reload();
            },
            error: function () {
                alert('관리자,판매자 정보 수정 실패!!!!!');
            }
        });
    }

    // 모달 닫기
    window.closeEditAdminModal = function () {
        $('#editAdminModal').hide();
        $('#editAdminForm')[0].reset();

        //정지입력창 초기화
        $('#banSection').hide();
    };
});
