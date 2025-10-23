<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>1:1 문의</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f0f0f0; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 20px auto; background-color: #fff; padding: 20px; box-shadow: 0 0 10px rgba(0,0,0,.1); }
        .header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 15px; border-bottom: 1px solid #ccc; }
        .header .title { font-size: 1.2em; font-weight: bold; }
        .header .icon { font-size: 1.5em; }
        .buttons { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-top: 20px; }
        .buttons .btn { padding: 15px 0; border: 1px solid #ccc; text-align: center; border-radius: 5px; background-color: #f9f9f9; cursor: pointer; transition: background-color .3s, color .3s; }
        .buttons .btn.active { background-color: #000; color: #fff; border-color: #000; }
        .section { margin-top: 20px; }
        .search-box { display: flex; gap: 10px; }
        .search-box input { flex-grow: 1; padding: 10px; border: 1px solid #ccc; border-radius: 5px; }
        .search-box button { padding: 10px 20px; background-color: #000; color: #fff; border: none; border-radius: 5px; cursor: pointer; }
        .description-box { border: 1px solid #ccc; padding: 15px; margin-top: 20px; line-height: 1.5; }
        .description-box textarea { width: 100%; height: 100px; padding: 10px; box-sizing: border-box; border: none; resize: none; font-family: Arial, sans-serif; font-size: 1em; }
        .photo-upload { margin-top: 20px; display: flex; flex-wrap: wrap; gap: 10px; }
        .photo-upload .title { font-weight: bold; width: 100%; }
        .photo-upload .uploaded-images-container { display: flex; flex-wrap: wrap; gap: 10px; }
        .photo-upload .uploaded-image { width: 100px; height: 100px; border: 1px solid #ccc; background-size: cover; background-position: center; position: relative; overflow: hidden; display: flex; align-items: center; justify-content: center; }
        .photo-upload .upload-area { width: 100px; height: 100px; border: 1px solid #ccc; background-color: #f9f9f9; display: flex; justify-content: center; align-items: center; font-size: 2em; color: #ccc; cursor: pointer; position: relative; overflow: hidden; }
        .info-list { margin-top: 20px; padding: 0; list-style: none; }
        .info-list li { font-size: 0.9em; color: #555; margin-bottom: 5px; }
        .footer-buttons { display: flex; margin-top: 30px; }
        .footer-buttons .btn-cancel { flex-grow: 1; padding: 15px; background-color: #ccc; border: none; cursor: pointer; }
        .footer-buttons .btn-submit { flex-grow: 1; padding: 15px; background-color: #000; color: #fff; border: none; cursor: pointer; }
        .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; overflow: auto; background-color: rgba(0,0,0,.4); justify-content: center; align-items: center; }
        .modal-content { background-color: #fefefe; padding: 20px; border: 1px solid #888; width: 90%; max-width: 600px; position: relative; }
        .modal-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 10px; margin-bottom: 10px; }
        .modal-header h2 { margin: 0; font-size: 1.2em; }
        .close { color: #aaa; font-size: 28px; font-weight: bold; cursor: pointer; }
        .close:hover, .close:focus { color: black; text-decoration: none; }
        .modal-period-buttons { display: flex; justify-content: space-between; gap: 10px; margin-bottom: 15px; }
        .modal-period-buttons .period-btn { flex-grow: 1; padding: 10px; text-align: center; border: 1px solid #ccc; border-radius: 5px; background-color: #fff; cursor: pointer; }
        .modal-period-buttons .period-btn.active { background-color: #007bff; color: #fff; border-color: #007bff; }
        .modal-order-item { display: flex; align-items: center; padding: 10px 0; border-bottom: 1px solid #eee; margin-bottom: 10px; }
        .modal-order-item:last-child { border-bottom: none; }
        .modal-order-item img { width: 80px; height: 80px; object-fit: cover; margin-right: 15px; }
        .modal-order-info h4 { margin: 0 0 5px 0; font-size: 1em; }
        .modal-order-info p { margin: 0; font-size: 0.9em; color: #555; }
        .modal-order-item button { background-color: #000; color: #fff; border: none; padding: 8px 15px; cursor: pointer; }
        #modalOrderList { max-height: 400px; overflow-y: auto; }
    </style>
</head>
<body>

<div class="container">
    <div class="header">
        <span class="icon" onclick="location.href='/Controller?type=faqlist'" style="cursor: pointer">&lt;</span>
        <span class="title">1:1문의</span>
    </div>

    <form id="oneToOneForm" action="${pageContext.request.contextPath}/Controller?type=onetoone" method="post" enctype="multipart/form-data">
        <div class="buttons">
            <div class="btn active" data-target="delivery" data-category="10" onclick="changeCategory(this)">배송</div>
            <div class="btn" data-target="delivery" data-category="40" onclick="changeCategory(this)">주문/결제</div>
            <div class="btn" data-target="delivery" data-category="50" onclick="changeCategory(this)">취소/교환/환불</div>
            <div class="btn" data-target="service" data-category="30" onclick="changeCategory(this)">회원정보</div>
            <div class="btn" data-target="delivery" data-category="60" onclick="changeCategory(this)">상품확인</div>
            <div class="btn" data-target="service" data-category="20" onclick="changeCategory(this)">서비스</div>
        </div>

        <div id="deliverySection" class="section">
            <p><b>주문번호</b> 입력 시 정확한 답변 및 처리가 가능합니다.</p>
            <div class="search-box">
                <input type="text" name="cm_oi_idx" id="orderIdInput" placeholder="주문번호">
                <button type="button" id="searchBtn" onclick="openOrderSearchModal()">조회</button>
            </div>
        </div>

        <div id="serviceSection" class="section" style="display: none;">
            <p><b>서비스</b> 관련 문의입니다.</p>
        </div>

        <div class="section">
            <p><b>내용</b></p>
            <div class="description-box">
                <textarea name="cm_content" id="contentArea" placeholder="접수된 문의는 순차적으로 답변해 드리고 있습니다. 정확한 답변을 위해 문의 내용을 상세히 작성해 주세요. 필요 시, 문의하신 내용에 대해 전화로 연락드릴 수 있습니다. - 운영 시간: 오전 9시 ~ 오후 6시 (평일)"></textarea>
            </div>
        </div>

        <!-- 사진 업로드 -->
        <div class="section photo-upload">
            <div class="title">사진</div>

            <div class="uploaded-images-container" id="uploadedImages">
                <!-- 미리보기 카드들이 들어오고, + 버튼은 항상 맨 뒤 -->
                <div class="upload-area" id="uploadArea" onclick="addFileInputAndOpen()">+</div>
            </div>

            <!-- 동적으로 추가되는 파일 인풋들이 들어갈 곳 (display:none) -->
            <div id="fileInputsHolder" style="display:none;"></div>
        </div>

        <ul class="info-list">
            <li>- 제품 사용, 오염, 전용 박스 손상, 라벨 제거, 사용품 및 부속 사용/분실 시, 교환/환불이 불가능합니다.</li>
            <li>- 교환을 원하시는 상품(사이즈)의 재고가 부족 시, 교환이 불가능합니다.</li>
            <li>- 고객님의 주문내역을 선택, 질문이 필요한 상품을 선택하시면 1:1 상담이 가능합니다.</li>
            <li>- 주문취소/교환/환불은 <b>마이페이지>주문내역</b>에서 신청하실 수 있습니다.</li>
            <li>- 1:1문의 처리 내역은 <b>마이페이지>1:1문의</b>를 통해 확인하실 수 있습니다.</li>
            <li>- 상품 정보(사이즈, 실측, 예상 배송일 등) 관련 문의는 해당 상품 문의에 남기셔야 빠른 답변이 가능합니다.</li>
        </ul>

        <div class="footer-buttons">
            <input class="btn-cancel" type="button" value="취소" onclick="javascript:history.back()"/>
            <input class="btn-submit" type="button" onclick="sendData()" value="작성하기"/>
        </div>

        <input type="hidden" name="cm_member_idx" value="<%= (String)session.getAttribute("mb_idx") %>">
        <input type="hidden" name="cm_products_idx" id="cm_products_idx">
        <input type="hidden" name="cm_category" id="cm_category_input" value="10">
    </form>
</div>

<div id="myModal" class="modal" onclick="closeModalOutside(event)">
    <div class="modal-content">
        <div class="modal-header">
            <h2>주문번호 조회</h2>
            <span class="close" onclick="closeModal()">&times;</span>
        </div>
        <div class="modal-period-buttons">
            <div class="period-btn active" data-value="1" onclick="selectPeriod(this)">1개월</div>
            <div class="period-btn" data-value="3" onclick="selectPeriod(this)">3개월</div>
            <div class="period-btn" data-value="6" onclick="selectPeriod(this)">6개월</div>
            <div class="period-btn" data-value="60" onclick="selectPeriod(this)">최대 5년</div>
        </div>
        <div id="modalOrderList"></div>
    </div>
</div>

<script>
    const modal = document.getElementById('myModal');
    const orderIdInput = document.getElementById('orderIdInput');

    function changeCategory(button) {
        const buttons = document.querySelectorAll('.buttons .btn');
        const deliverySection = document.getElementById('deliverySection');
        const serviceSection = document.getElementById('serviceSection');
        const productsIdxInput = document.getElementById('cm_products_idx');
        const orderIdInput = document.getElementById('orderIdInput');

        buttons.forEach(btn => btn.classList.remove('active'));
        button.classList.add('active');

        const target = button.getAttribute('data-target');
        const theCategory = button.getAttribute('data-category');
        document.getElementById("cm_category_input").value = theCategory;

        if (target === 'delivery') {
            deliverySection.style.display = 'block';
            serviceSection.style.display = 'none';
            productsIdxInput.value = '';
            orderIdInput.value = '';
        } else {
            deliverySection.style.display = 'none';
            serviceSection.style.display = 'block';
            productsIdxInput.value = '9999';
            orderIdInput.value = '9999';
        }
    }

    function sendData() {
        if ($("#contentArea").val().trim().length < 1) {
            alert("내용을 입력하세요");
            $("#contentArea").focus();
            return;
        }
        pruneDanglingInputs(); // 전송 전 마지막 정리
        $("#oneToOneForm").submit();
    }

    function openOrderSearchModal() {
        modal.style.display = 'flex';
        const selectedPeriod = document.querySelector('.modal-period-buttons .period-btn.active').getAttribute('data-value');
        fetchOrderList(selectedPeriod);
    }
    function closeModal() { modal.style.display = 'none'; }
    function closeModalOutside(e) { if (e.target === modal) closeModal(); }
    function selectPeriod(button) {
        document.querySelectorAll('.modal-period-buttons .period-btn').forEach(btn => btn.classList.remove('active'));
        button.classList.add('active');
        fetchOrderList(button.getAttribute('data-value'));
    }
    function fetchOrderList(period) {
        fetch('${pageContext.request.contextPath}/Controller?type=to1item&period=' + period)
            .then(r => { if (!r.ok) throw new Error('bad'); return r.json(); })
            .then(displayOrderItemsInModal)
            .catch(() => alert('주문 목록을 불러오는 데 실패했습니다.'));
    }
    function displayOrderItemsInModal(items) {
        const modalOrderList = document.getElementById('modalOrderList');
        modalOrderList.innerHTML = '';
        if (!items || items.length === 0) {
            modalOrderList.innerHTML = '<p style="text-align:center;color:#888;">주문한 상품이 없습니다.</p>';
            return;
        }
        const prefix = '${pageContext.request.contextPath}/product_img/';
        items.forEach(item => {
            const html =
                '<div class="modal-order-item">' +
                '  <img src="' + (item.pd_img_url ? prefix + item.pd_img_url : '') + '" alt="상품 이미지">' +
                '  <div class="modal-order-info">' +
                '    <p>No. ' + (item.oi_idx || 'N/A') + '</p>' +
                '    <h4>상품명: ' + (item.pd_name || '이름 없음') + '</h4>' +
                '    <p>가격: ' + (item.pd_price ? item.pd_price + '원' : '가격 정보 없음') + '</p>' +
                '    <p>브랜드: ' + (item.pd_brand_name || '브랜드 정보 없음') + '</p>' +
                '  </div>' +
                '  <span>주문날짜: ' + (item.or_date ? item.or_date.substring(0,10) : '날짜 없음') + '</span>' +
                '  <button class="select-order-btn" onclick="selectOrderItem(\'' + (item.oi_idx||'') + '\', \'' + (item.pd_idx||'') + '\')">선택</button>' +
                '</div>';
            modalOrderList.insertAdjacentHTML('beforeend', html);
        });
    }
    function selectOrderItem(orderId, productIdx) {
        orderIdInput.value = orderId;
        document.getElementById('cm_products_idx').value = productIdx;
        closeModal();
    }

    // =========================
    //  다중 파일 업로드 (COS 호환)
    // =========================
    const fileInputsHolder = document.getElementById('fileInputsHolder');
    const uploadedImagesContainer = document.getElementById('uploadedImages');

    // 고유 id 생성기
    const genId = () => 'f_' + Date.now().toString(36) + Math.random().toString(36).slice(2);

    // + 버튼 클릭 → 새로운 파일 input 생성 후 클릭
    function addFileInputAndOpen() {
        const fileId = genId();
        const input  = document.createElement('input');
        input.type   = 'file';
        input.name   = fileId;           // 서로 다른 name (COS가 여러 파일로 인식)
        input.accept = 'image/*';
        input.dataset.fileId = fileId;   // 미리보기 카드와 매칭용

        input.addEventListener('change', (e) => {
            const file = e.target.files && e.target.files[0];
            if (!file) {                 // 선택 취소 시 인풋 제거
                input.remove();
                return;
            }
            const reader = new FileReader();
            reader.onload = (ev) => addPreviewCard(ev.target.result, fileId);
            reader.readAsDataURL(file);
        });

        fileInputsHolder.appendChild(input);
        input.click();
    }

    // 프리뷰 카드 + 삭제 버튼
    function addPreviewCard(dataUrl, fileId) {
        const card = document.createElement('div');
        card.className = 'uploaded-image';
        card.dataset.fileId = fileId;

        const img = new Image();
        img.src = dataUrl;
        img.alt = 'uploaded';
        Object.assign(img.style, { maxWidth:'100%', maxHeight:'100%', objectFit:'cover' });

        const del = document.createElement('button');
        del.type = 'button';
        del.textContent = '×';
        Object.assign(del.style, {
            position:'absolute', top:'2px', right:'2px', border:'none',
            background:'rgba(0,0,0,.6)', color:'#fff', width:'20px',
            height:'20px', lineHeight:'20px', borderRadius:'50%', cursor:'pointer'
        });

        del.addEventListener('click', () => {
            // 대응되는 file input 완전 제거 (업로드 대상에서 제외)
            const inp = fileInputsHolder.querySelector(`input[type="file"][data-file-id="${fileId}"]`);
            if (inp) inp.remove();
            // 프리뷰 제거
            card.remove();
        });

        card.appendChild(img);
        card.appendChild(del);

        const uploadArea = document.getElementById('uploadArea');
        uploadedImagesContainer.insertBefore(card, uploadArea);
    }

    // 제출 직전 안전장치: 프리뷰가 없는 file input은 모두 제거
    function pruneDanglingInputs() {
        const aliveIds = new Set(
            Array.from(document.querySelectorAll('.uploaded-image'))
                .map(el => el.dataset.fileId)
        );
        Array.from(fileInputsHolder.querySelectorAll('input[type="file"]')).forEach(inp => {
            if (!aliveIds.has(inp.dataset.fileId)) inp.remove();
        });
    }
</script>
</body>
</html>
