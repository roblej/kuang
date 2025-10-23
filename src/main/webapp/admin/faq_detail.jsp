<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
  <meta charset="UTF-8">
  <title>Insert title here</title>
  <link rel="stylesheet" href="<c:url value ='/css/seller_product_write.css'/>">
  <link rel="stylesheet" href="<c:url value ='/css/summernote-lite.css'/>">
  <script type="text/javascript">
    function sendData(){
      if($("#bd_subject").val().trim().length<1){
        alert("제목을 입력하세요");
        $("#bd_subject").val("")
        $("#bd_subject").focus()
        return
      }
      if($("#content").val().trim().length<1){
        alert("내용을 입력하세요");
        $("#content").val("")
        $("#content").focus()
        return
      }
      if($("#bd_faq").val() === "") {
        alert("분류를 선택하세요");
        $("#bd_faq").val("")
        $("#bd_faq").focus()
        return;
      }
      document.forms[0].submit();

    }
  </script>
</head>
<body>
<div id = write>
  <h3>질문 수정</h3>
  <form action="Controller?type=refaq" method="post"
        encType="multipart/form-data">
    <input type="hidden" name="bd_idx" id="bd_idx" value="${bvo.bd_idx}">
    <div class="form-row">
      <div class="form-group">
        <label for="bd_faq">분류:</label>
        <select id="bd_faq" name="bd_faq">
          <c:forEach var="category" items="${faqCategories}">
            <option value="${category}" <c:if test="${bvo.bd_faq == category}">selected</c:if>>
             ${category}
            </option>
          </c:forEach>
        </select>
      </div>
      <div class="form-group">
        <label for="bd_subject">자주 묻는 질문:</label> <input type="text" id="bd_subject" name="bd_subject" size="45" value="${bvo.bd_subject}"/>
      </div>
    </div>

    <textarea id = "content" name="bd_content" cols="50" rows="8">${bvo.bd_content}</textarea>

    <div>
      <input type="button" value="수정"
             onclick="sendData()"/>
      <input type="button" onclick="javascript:location.href='Controller?type=faqmanage'" value="취소"/>
    </div>
  </form>
</div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="./js/summernote-lite.js"></script>
<script src="./js/lang/summernote-ko-KR.js"></script>
<script>
  $(function () {
    $("#content").summernote({
      lang: "ko-KR",
      height: 300,
      placeholder: '상세 설명을 입력하세요.',

    })
  })

</script>
</body>

</html>
