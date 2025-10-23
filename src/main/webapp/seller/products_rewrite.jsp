<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Insert title here</title>
    <link rel="stylesheet" href="<c:url value ='/css/seller_product_write.css'/>">
    <script type="text/javascript">
        function sendData(){
            if($("#name").val().trim().length<1){
                alert("제목을 입력하세요");
                $("#name").val("")
                $("#name").focus()
                return
            }
            if($("#price").val().trim().length<1){
                alert("가격을 입력하세요");
                $("#price").val("")
                $("#price").focus()
                return
            }
            if($("#seller").val().trim().length<1){
                alert("비정상적인 접근입니다");
                $("#seller").val("")
                $("#seller").focus()
                return
            }
            if($("#content").val().trim().length<1){
                alert("내용을 입력하세요");
                $("#content").val("")
                $("#content").focus()
                return
            }
            document.forms[0].submit();

        }
    </script>
</head>
<body>
<div id="write">
    <h3>상품 수정</h3>
    <form action="Controller?type=sellerProductRewrite" method="post"
          encType="multipart/form-data">
        <input type="hidden" name="bname" value="${admin.ad_brand_name}"/>
        <input type="hidden" name="seller" id="seller" value="${admin.ad_id}"/>
        <input type="hidden" name="idx" id="idx" value="${pvo.pd_idx}">
        <div class="form-row">
            <div class="form-group">
                <label for="name">상품명:</label> <input type="text" id="name" name="name" size="45" value="${pvo.pd_name}"/>
            </div>
            <div class="form-group">
                <label for="price">가격:</label> <input type="text" id="price" name="price" size="10" value="${pvo.pd_price}"/>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label for="parentCategory">상위 카테고리:</label>
                <select name="parentCategory" id="parentCategory">
                    <option value="">선택하세요</option>
                    <c:forEach var="upper" items="${cvo}" varStatus="vs">
                        <c:if test="${upper.ct_lower}==${pvo.pd_ct_lower}">
                            <option value="${upper.ct_upper}" selected>${upper.ct_upper}</option>
                        </c:if>
                        <option value="${upper.ct_upper}">${upper.ct_upper}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="form-group">
                <label for="subCategory">하위 카테고리:</label>
                <select name="subCategory" id="subCategory">
                    <option value="${pvo.pd_ct_lower}">${pvo.pd_ct_lower}</option>
                </select>
            </div>
        </div>

        <textarea id = "content" name="content" cols="50" rows="8">${pvo.pd_text}</textarea>

        <div id="stock-options">
            <label>재고 옵션:</label>
            <c:forEach var="stock" items="${stockList}" varStatus="status">
                <div class="form-row stock-group">
                    <div class="form-group">
                        <label for="st_label_${status.index}">사이즈:</label>
                        <input type="text" id="st_label_${status.index}" name="st_label" value="${stock.st_label}" placeholder="예: M" />
                    </div>
                    <div class="form-group">
                        <label for="st_color_${status.index}">색상:</label>
                        <input type="text" id="st_color_${status.index}" name="st_color" value="${stock.st_color}" placeholder="예: Black" />
                    </div>
                    <div class="form-group">
                        <label for="st_stock_${status.index}">재고:</label>
                        <input type="number" id="st_stock_${status.index}" name="st_stock" value="${stock.st_stock}" placeholder="예: 100" />
                    </div>
                    <c:if test="${status.first}">
                        <button type="button" class="add-stock-btn">+</button>
                    </c:if>
                    <c:if test="${!status.first}">
                        <button type="button" class="remove-stock-btn">-</button>
                    </c:if>
                </div>
            </c:forEach>
            <c:if test="${empty stockList}">
                <div class="form-row stock-group">
                    <div class="form-group">
                        <label for="st_label_0">사이즈:</label>
                        <input type="text" id="st_label_0" name="st_label" placeholder="예: M" />
                    </div>
                    <div class="form-group">
                        <label for="st_color_0">색상:</label>
                        <input type="text" id="st_color_0" name="st_color" placeholder="예: Black" />
                    </div>
                    <div class="form-group">
                        <label for="st_stock_0">재고:</label>
                        <input type="number" id="st_stock_0" name="st_stock" placeholder="예: 100" />
                    </div>
                    <button type="button" class="add-stock-btn">+</button>
                </div>
            </c:if>
        </div>

        <div>
            <label for="file">대표 이미지:</label> <input type="file" id="file" name="file"/> ${pvo.pd_img_url}
            <input type="hidden" name="existing_fname" value="${pvo.pd_img_url}"/>
        </div>
        <div>
            <input type="button" value="수정"
                   onclick="sendData()"/>
            <input type="button" onclick=deleteProduct() value="삭제"/>
            <input type="button" onclick="javascript:location.href='Controller?type=sellerProductView&bname=${pvo.pd_brand_name}'" value="취소"/>
        </div>
    </form>
    <form name="ff" method="post" action="Controller">
        <input type="hidden" name="type" value="deleteProduct">
        <input type="hidden" name="pd_idx" value="${pvo.pd_idx}">
    </form>
</div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
<script src="./js/summernote-lite.js"></script>
<script src="./js/lang/summernote-ko-KR.js"></script>
<script>
    function deleteProduct() {
        document.forms['ff'].submit()
    }
    $(function () {
        $("#content").summernote({
            lang : "ko-KR",
            height:300,
            placeholder: '상세 설명을 입력하세요.',

            callbacks: {
                onImageUpload: function (files,editor){
                    //에디터에 이미지를 추가될 때 수행하는 곳
                    //이미지는 여러개 추가할 수 있으므로 files는 배열이다.
                    for(let i=0;i<files.length;i++)
                        sendImage(files[i],editor)
                }
            }
        })

        // 상위 카테고리 변경 시 하위 카테고리 로드
        $("#parentCategory").change(function() {
            let parentCategory = $(this).val();
            let subCategorySelect = $("#subCategory");
            subCategorySelect.empty(); // 기존 하위 카테고리 제거
            subCategorySelect.append($('<option value="">상위 카테고리를 선택하세요</option>'));

            if (parentCategory) {
                // 서버에서 하위 카테고리 목록을 가져오는 AJAX 요청
                $.ajax({
                    url: "/Controller?type=getSubCategories", // 하위 카테고리를 가져올 Controller 경로
                    type: "GET",
                    data: { ct_upper: parentCategory },
                    dataType: "json",
                    success: function(data) {
                        $.each(data, function(index, item) {
                            subCategorySelect.append($('<option></option>').val(item.ct_lower).text(item.ct_lower));
                        });
                    },
                    error: function(xhr, status, error) {
                        console.error("하위 카테고리 로드 실패: " + error);
                    }
                });
            }
        });

        // 재고 옵션 추가/삭제
        let stockIndex = ${empty stockList ? 1 : stockList.size()};
        $('#stock-options').on('click', '.add-stock-btn', function() {
          let newStockGroup = `
            <div class="form-row stock-group">
              <div class="form-group">
                <label for="st_label_${stockIndex}">사이즈:</label>
                <input type="text" id="st_label_${stockIndex}" name="st_label" placeholder="예: M" />
              </div>
              <div class="form-group">
                <label for="st_color_${stockIndex}">색상:</label>
                <input type="text" id="st_color_${stockIndex}" name="st_color" placeholder="예: Black" />
              </div>
              <div class="form-group">
                <label for="st_stock_${stockIndex}">재고:</label>
                <input type="number" id="st_stock_${stockIndex}" name="st_stock" placeholder="예: 100" />
              </div>
              <button type="button" class="remove-stock-btn">-</button>
            </div>`;
          $('#stock-options').append(newStockGroup);
          stockIndex++;
        });

        $('#stock-options').on('click', '.remove-stock-btn', function() {
          $(this).closest('.stock-group').remove();
        });
    })
    function sendImage(file,editor) {
        //서버로 비동기식 통신을 수행하기 위해 준비한다.
        //이미지를 서버로 보내기 위해 폼객체를 생성하자
        let frm = new FormData()
        //서버로 보낼 이미지파일을 폼객체에 파라미터로 지정
        frm.append("upload",file)
        console.log("upload")
        $.ajax({
            url:"/Controller?type=saveImg",
            type:"post",
            data:frm,
            contentType:false,
            processData: false,
            dataType:"json",
        }).done(function (res) {
            //요청에 성공했을 때 수행
            //분명 서버의 saveImg.jsp에서 응답하는 json이 res로 들어온다.
            console.log(res.img_url)
            //그 json에 img_url이라는 이름으로 이미지의 결로를 보내도록 되어있다.
            //그것을 받아 ㄷditor에 img태그를 넣어주면 된다.
            $("#content").summernote("editor.insertImage",res.img_url)
        }).fail(function (res) {
            console.log("fail")
        })
    }
</script>
</body>
</html>