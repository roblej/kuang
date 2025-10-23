<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>마이페이지 -> 프로필 관리</title>
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.14.1/themes/base/jquery-ui.css">
    <link rel="stylesheet" href="../css/MyPage/MyProfile.css">
</head>
<body>
<jsp:include page="/template/header.jsp"/>
<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>
    <div class="main" id="info">
            <section class="info_section">
                <h1>프로필 관리</h1>
                <h3>프로필 정보</h3>
                <div class="info-row" id="name_row">
                    <div class="info-label">이름</div>
                    <div id="info-block">
                        <input type="text" value="${user_information.mb_name}" readonly>
                        <button class="edit-btn" id="edit_name_btn" onclick="edit_name()">변경</button>
                    </div>
                </div>
                <%--이름 변경 버튼 클릭 시 새로운 div--%>
                <div class="hide" id="edit_name_row" style="display: none;">
                    <input type="hidden" id="mb_idx" name="mb_idx" value="${user_information.mb_idx}">
                    이름<br>
                    <div id="info-block">
                        <input type="text" id="new_name" name="new_name" placeholder="이름 또는 별명" style="width: 300px">
                    </div>
                    <hr style="border: none; border-bottom: 1px solid #000000; margin-top: 10px">
                    <br>
                    <div class="edit_btn">
                        <br>
                        <button type="button" id="save_name_btn" class="edit-btn" onclick="save_name()" disabled>저장
                        </button>
                        <button type="button" class="edit-btn" onclick="cancel()">취소</button>
                    </div>
                </div>


                <div class="info-row" id="birth_row">
                    <div class="info-label">생년월일</div>
                    <div id="info-block">
                        <input type="text" value="${user_information.mb_birth}" readonly>
                    </div>
                </div>
                <div class="info-row" id="reg_date_row">
                    <div class="info-label">가입일</div>
                    <div id="info-block">
                        <div style="font-size: 16px">${user_information.mb_reg_date}</div>
                    </div>
                </div>

                <div class="info-row" id="gender_row">
                    <div class="info-label">성별</div>
                    <div id="info-block" style="display: inline-block;">
                        <c:choose>
                            <c:when test="${user_information.mb_gender == 'M'}">남자</c:when>
                            <c:otherwise>여자</c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </section>
    </div>
</div>

<jsp:include page="/template/footer.jsp" />
</body>

<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="https://code.jquery.com/ui/1.14.1/jquery-ui.js"></script><!--jQueryUI-->
<script>
    function edit_name(){
        //이름 변경 버튼 누를 때 수행
        $("#name_row").hide();
        $("#edit_name_row").show();
    }
    function save_name(){
        //새로 넣어준 이름 저장

        let newName = $("#new_name").val().trim();
        if (newName.length == 0) {
            alert("이름을 입력해주세요.");
            $("#new_name").val("");
            $("#new_name").focus();
            return;
        }else if(newName.length > 30){
            alert("이름은 30자 이내로 입력해주세요.");
            $("#new_name").val("");
            $("#new_name").focus();
            return;
        }

        const mb_idx = $("#mb_idx").val();

        $.ajax({
            url: "Controller",
            type: "post",
            data: {
                type: "MyPageEdit",
                update_type: 3,
                mb_idx: mb_idx,
                new_name: newName
            },
            success: function (res) {
                alert("이름이 성공적으로 변경되었습니다.");
                location.reload(); // ← 현재 페이지 새로고침

                $("#name_row").show();
                $("#edit_name_row").hide();
            },
            error: function () {
                alert("서버 오류 발생");
            }
        });
    }
    $("#new_name").on("input", function () {
        // 이름 수정 시 저장 버튼 활성화/비활성화
        const newVal = $("#new_name").val().trim();

        if (newVal.length > 0) {
            $("#save_name_btn").prop("disabled", false);
        } else {
            $("#save_name_btn").prop("disabled", true);
        }
    });
    function cancel() {
        // 작성중이던 input이랑 버튼 초기화
        $("#new_name").val("");
        $("#save_name_btn").prop("disabled", true);

        $("#name_row").show();
        $("#edit_name_row").hide();
    }

</script>
</html>
