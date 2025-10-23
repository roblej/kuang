$(function () {
    // 모달 열고 닫기 window 전역 객체에 등록
    window.openAddUserModal = function () {
        $('#addUserModal').show();
    };

    window.closeAddUserModal = function () {
        resetAddUserForm();
        $('#addUserModal').hide();
    };

    // 중복 결과 표시용 유틸 함수
    // 중복 확인 결과를 텍스트로 표시라고 이걸 클래스로 바꿔주는 함수임
    function showCheckResult(selector, result) {
        const span = $(selector); //결과 표시용 span
        if (result === 'DUPLICATE') { //중복이면 텍스트를 바꾸고 css클래스 변경
            //기존클래스를 지우고 새로운 클래스로 바꿈
            span.text("사용불가").removeClass().addClass("check-result duplicate");
        } else {//여긴 중복이 아니면 텍스트 변경후 클래스 삭제후 새로운 클래스로 바꿈
            span.text("사용가능").removeClass().addClass("check-result available");
        }
    }
    /*클래스 설명
    - check-result : 스타일 적용을 위한 공통 클래스 ex)폰트 크기, 위치)
    - duplicate    : 중복일일때 빨강
    - available    : 사용가능일때는 초록
    css에서 정의함
  */

    // 중복 확인 Ajax 공통 함수
    function checkDuplicate(field, value) {
        return $.ajax({
            url: contextPath + "/Controller",
            type: "POST", //post타입
            data: {
                type: "checkDuplicate", //구분용 type
                field: field, //여긴 아이디 or 이메일이 들어옴
                value: value //입력한 값
            }
        });
    }
    // 입력폼 초기화 함수
    function resetAddUserForm() {
        $('#addUserForm')[0].reset(); // input, select 초기화
        $('#id-check-result').text('').removeClass(); //id 중복결과 초기화
        $('#email-check-result').text('').removeClass(); //이메일 중복결과 초기화
    }

    // debounce 유틸 (입력 후 딜레이 적용)
    // 함수호출을 바로 하는게 아니라 지연지킴 그래서 반복적으로 발생할때 마지막만 처리
    //원하는 만큼 딜레이 걸수 있음 현재는 0.3초
    function debounce(fn, delay = 300) {
        let timer;
        return function (...args) {
            clearTimeout(timer); //타이머 제거
            timer = setTimeout(() => fn.apply(this, args), delay);//지연시간 넣은거 0.3초 있다 실행
        };
    }

    // 실시간 아이디 중복 체크 이벤트 등록
    $('#mb_id').on('input', debounce(function () {
        const val = $(this).val().trim(); //입력된 값
        if (!val)  //null값이라는 소리임
            return $('#id-check-result').text('').removeClass();//빈값이면 그냥 초기화 해버림

        //중복 체크 함수 실행한 후  그 겱과를 표시함 표시 위치는 span요소
        checkDuplicate("mb_id", val).done(res => {
            showCheckResult('#id-check-result', res);
        });
    }));

    //이건 위와 마찮가지로 이메일 중복 체크임
    $('#mb_email').on('input', debounce(function () {
        const val = $(this).val().trim();
        if (!val) return $('#email-check-result').text('').removeClass();

        checkDuplicate("mb_email", val).done(res => {
            showCheckResult('#email-check-result', res);
        });
    }));
    // 저장 버튼 클릭 시 아래 폼 제출
    //먼저 window함수 써서 전역에 등록함
    window.submitAddUser = async function () {

        const form = $('#addUserForm');
        const mb_id = form.find('input[name="mb_id"]').val().trim();
        const mb_email = form.find('input[name="mb_email"]').val().trim();
        // const mb_phone = form.find('input[name="mb_phone"]').val().trim(); 이건 안쓰니 지워둠

        //awit함수는 비동기 함수인데 비동기 함수를 기다려주는 역할을 함
        //하나만 실행이 아니라 여러개를 한번에 하니 promise.all함수도 사용(병렬 실행 가능하게)
        try {
            const [idRes, emailRes] = await Promise.all([
                checkDuplicate("mb_id", mb_id),
                checkDuplicate("mb_email", mb_email),
            ]);

            //하나라도 중복이면 알람뜨게 유효성 검사
            if (idRes === 'DUPLICATE' || emailRes === 'DUPLICATE') {
                alert('중복 항목이 존재합니다. 다시 확인해주세요.');
                return;
            }

            //여기로 넘어왔다면 중복은 없는거고 비동기식 회원 등록 요청
            $.ajax({
                url: contextPath + '/Controller?type=ajaxMemberInsert',
                type: 'POST',
                data: form.serialize(), //form데이터를 직렬화 한거
                success: function () {
                    alert('사용자 등록 완료');
                    closeAddUserModal(); //모달 닫는 함수 불러오기
                    location.reload(); //페이지 새로고침 해버림
                },
                error: function () {
                    alert('등록 실패');
                }
            });
        } catch (err) {//그외 오류
            alert('중복 검사 중 오류 발생');
        }
    };
    //저장버튼을 클릭하는게 아니라 form에서 엔터키를 눌렀을때 등록 가능하게
    $('#addUserForm').on('keypress', function(e) {
        if (e.key === 'Enter') {
            submitAddUser(); //등록해주는 함수임
            e.preventDefault(); // form 기본 제출 막기
        }
    });

});
