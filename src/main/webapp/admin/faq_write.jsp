<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:useBean id="now" class="java.util.Date" />
<html>
<head>
    <meta charset="UTF-8">
    <title>Insert title here</title>
    <link rel="stylesheet" href="<c:url value ='/css/seller_product_write.css'/>">
    <link rel="stylesheet" href="<c:url value ='/css/summernote-lite.css'/>">
    <script type="text/javascript">
        function sendData(){
            if($("#bd_faq").val() === "") {
                alert("분류를 선택하세요");
                $("#bd_faq").val("")
                $("#bd_faq").focus()
                return;
            }
            if($("#bd_subject").val().trim().length<1){
                alert("제목을 입력하세요");
                $("#bd_subject").val("")
                $("#bd_subject").focus()
                return
            }
            if($("#bd_content").val().trim().length<1){
                alert("내용을 입력하세요");
                $("#bd_content").val("")
                $("#bd_content").focus()
                return
            }
            $("#faqForm").submit();
        }
    </script>
</head>
<body>
<div id = write>
    <h3>질문 작성</h3>
    <form id="faqForm" action="Controller?type=faqWrite" method="post" enctype="multipart/form-data">
        <div class="form-row">
            <div class="form-group">
                <label for="bd_faq">분류:</label>
                <select id="bd_faq" name="bd_faq">
                    <option value="">선택하세요</option>
                    <c:forEach var="bd_faq" items="${faqCategories}">
                        <option value="${bd_faq}">${bd_faq}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="form-group">
                <label for="bd_subject">질문:</label> <input type="text" id="bd_subject" name="bd_subject" size="45"/>
            </div>
            <div class="form-group">
                <label for="bd_ad_idx">작성자:</label><input type="text" id="bd_ad_idx" name="bd_ad_idx" size="10" value="${admin.ad_idx}" readonly/>
            </div>
            <div class="form-group">
                <label for="write_date">날짜:</label> <input type="text" id="write_date" name="write_date" value="<fmt:formatDate value='${now}' pattern='yyyy-MM-dd'/>" readonly/>
            </div>
        </div>

        <textarea id = "bd_content" name="bd_content" cols="50" rows="8"></textarea>
        <div>
            <label for="file">대표 이미지:</label> <input type="file" id="file" name="file"/>
        </div>
        <div>
            <input type="button" value=작성 onclick="sendData()"/>
            <input type="button" value="취소"/>
            <input type="button" onclick="javascript:location.href='Controller?type=faqmanage'" value="목록"/>
        </div>
    </form>
</div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="./js/summernote-lite.js"></script>
<script src="./js/lang/summernote-ko-KR.js"></script>
<script>
    $(function () {
        $("#bd_content").summernote({
            lang: "ko-KR",
            height: 300,
            placeholder: '상세 설명을 입력하세요.',
            callbacks: {
                onImageUpload: function (files, editor) {
                    //공지에 이미지를 추가될 때 수행하는 곳
                    //이미지는 여러개 추가할 수 있으므로 files는 배열이다.
                    for (let i = 0; i < files.length; i++)
                        sendImage(files[i], editor)
                }
            }
        })
    })

    function sendImage(file,editor) {
        //서버로 비동기식 통신을 수행하기 위해 준비한다.
        //이미지를 서버로 보내기 위해 폼객체를 생성하자
        let frm = new FormData()
        //서버로 보낼 이미지파일을 폼객체에 파라미터로 지정
        frm.append("upload",file)
        console.log("upload")
        $.ajax({
            url:"/Controller?type=noticeimg",
            type:"post",
            data:frm,
            contentType:false,
            processData: false,
            dataType:"json",
        }).done(function (res) {
            //요청에 성공했을 때 수행
            //분명 서버의 saveImg.jsp에서 응답하는 json이 res로 들어온다.
            console.log(res.img)
            //그 json에 img_url이라는 이름으로 이미지의 결로를 보내도록 되어있다.
            //그것을 받아 ㄷditor에 img태그를 넣어주면 된다.
            $("#content").summernote("editor.insertImage",res.img)
        }).fail(function (res) {
            console.log("fail")
        })
    }
</script>
</body>

</html>
