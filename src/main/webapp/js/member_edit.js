$(function () {
    // 수정 버튼 클릭
    $(document).on('click', '.edit-btn', function () {
        //선택한 열의 값 가져옴
        const $row = $(this).closest('tr');
        // 데이터 추출
        const mb_idx = $row.data('idx');
        const mb_name = $row.data('name');
        const mb_id = $row.data('id');
        const mb_email = $row.data('email');
        const mb_gender = $row.data('gender'); // M or F임
        const mb_phone = $row.data('phone');
        const mb_birth = $row.data('birth');
        const mb_rank = $row.data('rank');
        const mb_status = $row.data('status');

        // 모달에 값 세팅
        const $form = $('#editUserForm');
        $form.find('input[name="mb_idx"]').val(mb_idx);
        $form.find('input[name="mb_name"]').val(mb_name);
        $form.find('input[name="mb_id"]').val(mb_id);
        $form.find('input[name="mb_email"]').val(mb_email);
        $form.find('select[name="mb_gender"]').val(mb_gender);
        $form.find('input[name="mb_phone"]').val(mb_phone);
        $form.find('input[name="mb_birth"]').val(mb_birth);
        $form.find('select[name="mb_rank"]').val(mb_rank);
        $form.find('select[name="mb_status"]').val(mb_status);

        // 모달 열기
        $('#editUserModal').show();

        if (mb_status === 2 || mb_status === '2') {
            $('#banSection').show();
        } else {
            $('#banSection').hide();
        }

        // 정지일때 입력창 열 수 있게 함
        $('#edit_mb_status').on('change', function () {
            if ($(this).val() === '2') {
                $('#banSection').show();
            } else {
                $('#banSection').hide();

                // 초기화
                $('#ban_reason').val('');
                $('#ban_start').val('');
                $('#ban_end').val('');
            }
        });

        // 정지회원일 경우: 기존 정지정보 세팅
        if (mb_status === 2 || mb_status === '2') {
            $('#banSection').show();

            // 여기에 data-*에서 정지 정보 꺼내서 모달 input에 채워줌
            const ban_reason = $row.data('ban-reason');
            const ban_start = $row.data('ban-start');
            const ban_end = $row.data('ban-end');

            $form.find('#ban_reason').val(ban_reason || '');
            $form.find('#ban_start').val(ban_start || '');
            $form.find('#ban_end').val(ban_end || '');
        }
    });

    // 저장 버튼
    window.submitEditMember = function () {
        const $form = $('#editUserForm');
        const mb_idx = $form.find('input[name="mb_idx"]').val();
        const mb_rank = $form.find('select[name="mb_rank"]').val();
        const mb_status = $form.find('select[name="mb_status"]').val();

        if (!mb_idx) {
            alert('회원 정보가 올바르지 않습니다.');
            return;
        }

        const data = {
            mb_idx: mb_idx,
            mb_rank: mb_rank,
            mb_status: mb_status
        };

        if (mb_status === '2') {
            data.ban_reason = $form.find('#ban_reason').val();
            data.ban_start = $form.find('#ban_start').val();
            data.ban_end = $form.find('#ban_end').val();

            if (!data.ban_reason || !data.ban_start || !data.ban_end) {
                alert('정지 사유와 기간을 모두 입력해주세요.');
                return;
            }
        }

        $.ajax({
            url: contextPath + '/Controller?type=ajaxMemberUpdate',
            type: 'POST',
            data: data,
            success: function (res) {
                if (res === 'OK') {
                    alert('회원 정보 수정 완료!');
                    closeEditMemberModal();
                    location.reload();
                } else {
                    alert('회원 정보 수정 실패!');
                }
            },
            error: function () {
                alert('서버 통신 실패!');
            }
        });
    };


    //위로 통일시켰으니 나중에 지우기
    function sendMemberUpdate(data) {
        $.ajax({
            url: contextPath + '/Controller?type=ajaxMemberUpdate',
            type: 'POST',
            data: data,
            success: function () {
                alert('회원 정보 수정 완료!');
                closeEditMemberModal();
                location.reload();
            },
            error: function () {
                alert('회원 정보 수정 실패!!!!!');
            }
        });
    }

    // 모달 닫기
    window.closeEditMemberModal = function () {
        $('#editUserModal').hide();
        $('#editUserForm')[0].reset();

        //정지입력창 초기화
        $('#banSection').hide();
    };
});
