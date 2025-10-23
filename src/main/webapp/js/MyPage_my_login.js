function withdraw(){
    // 탈퇴버튼 누를 때 수행
    location.href = "/MyPage/withDraw.jsp";
}

function edit_email(){
    // 이메일 변경 버튼 누를 때 수행
    $("#mail_row").hide();
    $("#edit_mail_row").show();
}

// 비밀번호 변경 페이지 이동
function edit_pwd() {
    location.href = "Controller?type=findAccount&tab=pw";
}

function send_mail() {
    const email = $("#new_mail").val();

    if (email.trim() === "") {
        alert("이메일을 입력하세요");
        return;
    }

    $.ajax({
        url: "Controller?type=SendMail",
        method: "POST",
        data: {
            toEmail: email
        },
        dataType: "json",
        success: function (res) {
            try {
                const json = res;
                if (json.result === "success") {
                    alert("메일 전송 완료. 이메일을 확인하세요.");
                    $("#check_btn").prop("disabled", false);
                } else {
                    alert("전송 실패: " + json.message);
                }
            } catch (e) {
                alert("응답 파싱 실패. 서버 응답: " + res);
                console.error("JSON 파싱 오류:", e);
                console.log("서버 원본 응답:", res);
            }
        },
        error: function (xhr, status, error) {
            alert("AJAX 오류 발생: " + xhr.status + " (" + status + ") - " + error + "\n서버 응답: " + xhr.responseText);
            console.error("AJAX 오류 상세:", xhr);
        }
    });
}

function check_code() {
    // 이메일 인증 코드 확인
    $.ajax({
        url: "Controller?type=CheckCode",
        method: "POST",
        data: {
            code: $("#code").val().trim()
        },
        dataType: "json",
        success: function (res) {
            if (res.result === "success") {
                alert(res.message); // 인증 성공
                $("#save_mail_btn").prop("disabled",false); // 저장 버튼 활성화
            } else {
                alert(res.message); // 실패
            }
        },
        error: function (xhr, status, error) {
            alert("오류 발생: " + xhr.status);
            try {
                const res = JSON.parse(xhr.responseText);
                alert("오류 발생! 서버에서 받은 authCode: " + res.authCode);
            } catch (e) {
                alert("응답 파싱 실패. 원본 응답:\n" + xhr.responseText);
            }
        }
    });
}

function save_mail() {
    // 이메일 변경 저장
    const mb_idx = $("#mb_idx").val();
    const new_mail = $("#new_mail").val();

    $.ajax({
        url: "Controller",
        type: "post",
        data: {
            type: "MyPageEdit",
            update_type: 0,
            mb_idx: mb_idx,
            new_mail: new_mail
        },
        success: function (res) {
            location.reload();
            alert("이메일이 성공적으로 변경되었습니다.");
            $("#mail_row").show();
            $("#edit_mail_row").hide();
        },
        error: function () {
            alert("서버 오류 발생");
        }
    });
}

// 비밀번호 입력칸 자물쇠 토글
document.querySelectorAll(".toggle-eye").forEach(function(eye) {
    eye.addEventListener("click", function() {
        const targetId = this.getAttribute("data-target");
        const input = document.getElementById(targetId);
        const isPassword = input.getAttribute("type") === "password";
        input.setAttribute("type", isPassword ? "text" : "password");
        this.textContent = isPassword ? "🔓" : "🔒";
    });
});

function cancel() {
    // input태그 초기화
    $("#old_pwd").val("");
    $("#new_pwd").val("");
    $("#new_mail").val("");
    $("#code").val("");

    // 자물쇠 초기화
    $(".toggle-eye").each(function () {
        const targetId = $(this).data("target");
        const input = $("#" + targetId);
        input.attr("type", "password");
        $(this).text("🔒");
    });
    // 버튼 상태 초기화
    $("#check_btn").prop("disabled", true);
    $("#save_mail_btn").prop("disabled", true);

    // 화면 닫기
    $("#edit_mail_row").hide();
    $("#mail_row").show();
}
