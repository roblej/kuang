<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>주소록</title>
    <script src="https://t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.14.1/themes/base/jquery-ui.css">
    <link rel="stylesheet" href="../css/MyPage/MyAddr.css"/>
</head>

<body>
<jsp:include page="/template/header.jsp"/> <!-- header -->

<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <div class="info-section">
            <div id="content_title">
                <h1>주소록</h1>
                <button type="submit" class="edit-btn big-btn text_color" onclick="openDialog()" style="display: inline;">+ 추가</button>
            </div>

            <h3>저장된 주소</h3>
            <!-- 새 주소 추가 다이얼로그 폼 (숨겨진 상태) -->
            <div id="addressDialog" title="주소 추가" style="display: none;">
                <form id="addAddressForm" action="Controller" method="post">
                    <input type="hidden" name="type" value="InsertAddress" id="formType">
                    <input type="hidden" name="ar_idx" id="ar_idx">
                    <input type="hidden" name="mb_idx" value="${sessionScope.mb_idx}">

                    <label>수령인</label><br>
                    <input type="text" name="ar_name" id="ar_name" class="input-block" placeholder="수령인의 이름" required><br><br>

                    <label>휴대폰 번호</label><br>
                    <input type="text" name="ar_phone" id="ar_phone" class="input-block" placeholder="- 없이 입력" required><br><br>

                    <label>우편번호</label><br>
                    <div class="input-zip">
                        <input type="text" name="ar_zip_code" id="ar_zip_code" placeholder="우편번호를 검색하세요" class="input_none" readonly required>
                        <button type="button" class="search-zip-btn text_color" onclick="execDaumPostcode()">우편번호</button><br/><br/>
                    </div>
                    <br/>

                    <label>주소</label><br>
                    <input type="text" name="ar_addr1" id="ar_addr1" class="input_none input-block" placeholder="우편번호 검색 후, 자동입력 됩니다" readonly required><br/><br/>

                    <label>상세주소</label><br>
                    <input type="text" name="ar_addr2" id="ar_addr2" class="input-block" placeholder="건물, 아파트, 동/호수 입력" required><br><br>
                </form>
            </div>

            <div id="addressListContainer">
                <c:forEach var="addr" items="${addrlist}">
                    <div class="box">
                        <div class="info-row between">
                            <!-- 왼쪽 텍스트 -->
                            <div class="addr-text">
                                <strong>${addr.ar_name}</strong><br/>
                                    ${fn:substring(addr.ar_phone, 0, 3)}-${fn:substring(addr.ar_phone, 3, 7)}-${fn:substring(addr.ar_phone, 7, 11)}
                                <br/>
                                (${addr.ar_zip_code}) ${addr.ar_addr1}<br/> ${addr.ar_addr2}
                            </div>

                            <!-- 오른쪽 버튼 -->
                            <div class="addr-buttons">
                                <form action="Controller" method="post" style="display: inline;">
                                    <input type="hidden" name="type" value="EditAddress">
                                    <input type="hidden" name="ar_idx" value="${addr.ar_idx}">
                                    <button
                                            type="button"
                                            class="edit-btn big-btn"
                                            onclick="openEditDialog(this)"
                                            data-ar-idx="${addr.ar_idx}"
                                            data-ar-name="${addr.ar_name}"
                                            data-ar-phone="${addr.ar_phone}"
                                            data-ar-zip="${addr.ar_zip_code}"
                                            data-ar-addr1="${addr.ar_addr1}"
                                            data-ar-addr2="${addr.ar_addr2}">
                                        수정
                                    </button>
                                </form>
                                <form action="Controller" method="post" style="display: inline;">
                                    <input type="hidden" name="type" value="RemoveAddress">
                                    <input type="hidden" name="ar_idx" value="${addr.ar_idx}">
                                    <button type="submit" class="edit-btn big-btn">삭제</button>
                                </form>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</div>
<jsp:include page="/template/footer.jsp"/> <!-- footer -->
</body>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://code.jquery.com/ui/1.14.1/jquery-ui.js"></script>
<script src="//t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
<script>
    function execDaumPostcode() {
        new daum.Postcode({
            oncomplete: function(data) {
                // 팝업에서 검색결과 항목을 클릭했을때 실행할 코드를 작성하는 부분.

                // 각 주소의 노출 규칙에 따라 주소를 조합한다.
                // 내려오는 변수가 값이 없는 경우엔 공백('')값을 가지므로, 이를 참고하여 분기 한다.
                let addr = ''; //주소 변수
                let extraAddr = ''; //참고 항목 변수

                if (data.userSelectedType === 'R') { // 사용자가 도로명 주소를 선택했을 경우
                    addr = data.roadAddress;
                } else { // 사용자가 지번 주소를 선택했을 경우(J)
                    addr = data.jibunAddress;
                }
                // 사용자가 선택한 주소가 도로명 타입일때 참고항목을 조합한다.
                document.getElementById("ar_addr1").value = addr;
                if(data.userSelectedType === 'R'){
                    // 법정동명이 있을 경우 추가한다. (법정리는 제외)
                    // 법정동의 경우 마지막 문자가 "동/로/가"로 끝난다.
                    if(data.bname !== '' && /[동|로|가]$/g.test(data.bname)){
                        extraAddr += data.bname;
                    }
                    // 건물명이 있고, 공동주택일 경우 추가한다.
                    if(data.buildingName !== '' && data.apartment === 'Y'){
                        extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
                    }
                    // 표시할 참고항목이 있을 경우, 괄호까지 추가한 최종 문자열을 만든다.
                    if(extraAddr !== ''){
                        extraAddr = ' (' + extraAddr + ')';
                    }
                    // 조합된 참고항목을 해당 필드에 넣는다.
                    document.getElementById("ar_addr1").value = addr + extraAddr;
                }
                // 우편번호와 주소 정보를 해당 필드에 넣는다.
                document.getElementById('ar_zip_code').value = data.zonecode;
                // 커서를 상세주소 필드로 이동한다.
                document.getElementById("ar_addr2").focus();
            }
        }).open();
    }

    // ✅ 유효성 검사 함수
    function validateAddressForm() {
        let name = $("#ar_name").val().trim();
        let phone = $("#ar_phone").val().trim();
        let zip = $("#ar_zip_code").val().trim();
        let addr1 = $("#ar_addr1").val().trim();
        let addr2 = $("#ar_addr2").val().trim();

        if (name.length < 2 || name.length > 50) {
            alert("이름은 2자 이상 50자 이하로 입력해주세요.");
            $("#ar_name").focus();
            return false;
        }

        let phoneRegex = /^01[0-9]{8,9}$/;
        if (!phoneRegex.test(phone.replace(/-/g, ""))) {
            alert("휴대폰 번호를 올바르게 입력해주세요. (예: 01012345678)");
            $("#ar_phone").focus();
            return false;
        }

        if (zip === "") {
            alert("우편번호를 입력해주세요.");
            $("#ar_zip_code").focus();
            return false;
        }
        if (addr1 === "") {
            alert("주소를 입력해주세요.");
            $("#ar_addr1").focus();
            return false;
        }
        if (addr2 === "") {
            alert("상세주소를 입력해주세요.");
            $("#ar_addr2").focus();
            return false;
        }

        return true;
    }

    // 주소 추가 버튼
    function openDialog() {
        document.getElementById("formType").value = "InsertAddress";
        //새 주소 input 초기화
        document.getElementById("ar_name").value = "";
        document.getElementById("ar_phone").value = "";
        document.getElementById("ar_zip_code").value = "";
        document.getElementById("ar_addr1").value = "";
        document.getElementById("ar_addr2").value = "";

        //dialog 띄우기
        $("#addressDialog").dialog({
            modal: true,
            width: 400,
            position: {
                my: "center top",
                at: "center top+100",
                of: window
            },
            buttons: {
                "저장": function () {
                    //주소록 목록 부분 다시 불러오기
                    if (!validateAddressForm()) return;
                    $.ajax({
                        url: "Controller",
                        type: "post",
                        data: $("#addAddressForm").serialize(),
                        success: function (res) {
                            $("#addressListContainer").load("Controller?type=MyAddress #addressListContainer>*", function() {
                                // URL 상태를 GET 주소록 페이지로 교체 (POST 기록 제거)
                                history.replaceState(null, null, "Controller?type=MyAddress");
                            });
                        },
                        error: function () {
                            alert("오류가 발생했습니다.");
                        }
                    });
                    $(this).dialog("close");
                },
                "취소": function () {
                    $(this).dialog("close");
                }
            }
        });
    }

    function openEditDialog(button) {
        document.getElementById("formType").value = "EditAddress";
        const arIdx = button.dataset.arIdx;
        const arName = button.dataset.arName;
        const arPhone = button.dataset.arPhone;
        const arZip = button.dataset.arZip;
        const arAddr1 = button.dataset.arAddr1;
        const arAddr2 = button.dataset.arAddr2;

        // 다이얼로그 내부 input 태그에 값 주입
        document.querySelector("#addAddressForm input[name='type']").value = "EditAddress";
        document.getElementById("ar_idx").value = arIdx;
        document.getElementById("ar_name").value = arName;
        document.getElementById("ar_phone").value = arPhone;
        document.getElementById("ar_zip_code").value = arZip;
        document.getElementById("ar_addr1").value = arAddr1;
        document.getElementById("ar_addr2").value = arAddr2;

        //dialog 띄우기
        $("#addressDialog").dialog({
            modal: true,
            width: 400,
            buttons: {
                "저장": function () {
                    if (!validateAddressForm()) return;
                    $("#addAddressForm").submit();
                    $(this).dialog("close");
                },
                "취소": function () {
                    $(this).dialog("close");
                }
            }
        });
    }
</script>
</html>
