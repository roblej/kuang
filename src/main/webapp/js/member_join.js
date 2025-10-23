// id 유효성 검사

$(document).ready(function () {
    $("#check-btn").click(function () {
        let mb_id = $("#mb_id").val().trim(); // mb_id라는 id 입력칸에 입력한 정보를 가져옴

        if(mb_id === "") {
            // 회원 가입창 아이디 입력칸에 아이디를 입력하지 않았다면?
            alert("아이디를 입력해주세요");
            return;
        }
        // 비동기식 통신
        $.ajax({
            url: "/Controller?type=idcheck",
            method: "GET",
            data: {
                type: "idcheck",
                mb_id: mb_id
            },
            success: function (response) {
                // 결과 출력
                $("#check-result").text(response);

                // 색상 바꿔줌
                if(response.includes("사용 가능")) {
                    $("#check-result").css("color", "green");
                } else {
                    $("#check-result").css("color", "red");
                }
            },
            error: function () {
                alert("서버 요청 중 오류 발생")
            }
        });
    });

    // 사용자가 비밀번호를 입력할 때, 비밀번호 확인란과의 일치 여부를 실시간으로 알려주는 jQuery 코드
    // DB의 값과 확인할 필요없이 회원가입 페이지에 있는 두 input의 값과 비교하면 되기 때문에 비동기식을 사용하지 않았다.
    // 여기서 .on은 두개의 input 칸에 무언가 입력될 때마다 아래의 함수를 실행한다(이벤트 리스너 등록).
    $("#mb_pwd, #mb_check_pwd").on("input", function () {
        let pwd = $("#mb_pwd").val(); // 사용자가 입력한 비밀번호 값
        let confirmPwd = $("#mb_check_pwd").val(); // 사용자가 입력한 비밀번호 확인 값

        // 둘다 빈칸이 아닐 경우에만 비교를 시작한다.
        if (pwd && confirmPwd) {
            // 두 갑이 정확히 값과 타입까지 모두 일치한다면?
            if (pwd === confirmPwd) {
                // 결과 메시지를 출력한다. input 밑에 만들어 두었던 <span>태그에서 이 값이 출력된다.
                $("#pwd-match-msg").text("비밀번호가 일치합니다.").css("color", "green");
                // 두 입력값이 일치하지 않는다면?
            } else {
                // 위와 마찬가지
                $("#pwd-match-msg").text("비밀번호가 일치하지 않습니다.").css("color", "red");
            }
        } else {
            // 둘중 하나라도 입력하지 않았을 경우 공백으로 처리한다.
            $("#pwd-match-msg").text("");
        }
    });
});

function findAddress() {
    new daum.Postcode({
        oncomplete: function (data) {
            // 주소 선택 후에 실행
            const postcode = data.zonecode;
            const address = data.address;

            // 원하는 input에 값 넣기
            document.getElementById("ar_zip_code").value = postcode;
            document.getElementById("ar_addr1").value = address;
        },
        onclose: function (state) {
            if (state === 'FORCE_CLOSE') {
                console.log("사용자가 팝업을 강제로 닫았습니다.");
            } else if (state === 'COMPLETE_CLOSE') {
                console.log("주소 선택 완료 후 닫힘.");
                // 보통은 여기서는 따로 처리할 게 없습니다.
            }
        }
    }).open();
}
