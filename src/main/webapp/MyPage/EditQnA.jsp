<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>1:1 문의</title>
  <script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
  <style>
    body { font-family: Arial, sans-serif; background-color: #f0f0f0; margin: 0; padding: 0; }
    .container { max-width: 600px; margin: 20px auto; background-color: #fff; padding: 20px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    .header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 15px; border-bottom: 1px solid #ccc; }
    .header .title { font-size: 1.2em; font-weight: bold; }
    .header .icon { font-size: 1.5em; }
    .buttons { display: grid; grid-template-columns: repeat(3,1fr); gap: 10px; margin-top: 20px; }
    .buttons .btn { padding: 15px 0; border: 1px solid #ccc; text-align: center; border-radius: 5px; background-color: #f9f9f9; cursor: pointer; transition: background-color .3s, color .3s; }
    .buttons .btn.active { background-color: #000; color: #fff; border-color: #000; }
    .buttons.grid-3 .btn:nth-child(4), .buttons.grid-3 .btn:nth-child(5) { border: 1px solid #ccc; }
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
    .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; overflow: auto; background-color: rgba(0,0,0,0.4); justify-content: center; align-items: center; }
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
    .btn.locked { pointer-events: none; opacity: .5; cursor: not-allowed; }
  </style>
</head>
<body>

<div class="container">
  <div class="header">
    <span class="icon" onclick="location.href='/Controller?type=MyQnA'" style="cursor: pointer">&lt;</span>
    <span class="title">1:1문의</span>
  </div>

  <form id="oneToOneForm" action="/Controller?type=EditQnA" method="post" enctype="multipart/form-data">
    <div class="buttons">
      <div class="btn locked" data-target="delivery" data-category="10" onclick="changeCategory(this)">배송</div>
      <div class="btn locked" data-target="delivery" data-category="40" onclick="changeCategory(this)">주문/결제</div>
      <div class="btn locked" data-target="delivery" data-category="50" onclick="changeCategory(this)">취소/교환/환불</div>
      <div class="btn locked" data-target="service" data-category="30" onclick="changeCategory(this)">회원정보</div>
      <div class="btn locked" data-target="delivery" data-category="60" onclick="changeCategory(this)">상품확인</div>
      <div class="btn locked" data-target="service" data-category="20" onclick="changeCategory(this)">서비스</div>
    </div>
    <input type="hidden" id="cm_products_idx" name="cm_products_idx" value="${qna.cm_products_idx}">

    <div id="deliverySection" class="section">
      <p><b>주문번호</b></p>
      <div class="search-box">
        <input type="text" name="cm_oi_idx" id="orderIdInput" value="${qna.cm_oi_idx}" readonly>
      </div>
    </div>

    <div id="serviceSection" class="section" style="display: none;">
      <p><b>기타</b> 문의입니다.</p>
    </div>

    <div class="section">
      <p><b>내용</b></p>
      <div class="description-box">
        <textarea name="cm_content" id="contentArea" placeholder="접수된 문의는 순차적으로 답변해 드리고 있습니다. 정확한 답변을 위해 문의 내용을 상세히 작성해 주세요. 필요 시, 문의하신 내용에 대해 전화로 연락드릴 수 있습니다. - 운영 시간: 오전 9시 ~ 오후 6시 (평일)">${qna.cm_content}</textarea>
      </div>
    </div>

    <div class="section photo-upload">
      <div class="title">사진</div>

      <div class="uploaded-images-container" id="uploadedImages" data-imgjson="<c:out value='${qna.cm_img_url}'/>">
        <div class="upload-area" id="uploadArea" onclick="addFileInputAndOpen()">+</div>
      </div>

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
      <input class="btn-submit" type="button" onclick="sendData()" value="수정하기"/>
    </div>

    <input type="hidden" name="cm_idx" id="cm_idx" value="${qna.cm_idx}">
    <input type="hidden" name="cm_img_url" id="cm_img_url" value='<c:out value="${qna.cm_img_url}"/>'>
    <input type="hidden" name="cm_date" id="cm_date" value="${qna.cm_date}">
  </form>
</div>

<script>
  const fileInputsHolder = document.getElementById('fileInputsHolder');
  const uploadedImagesContainer = document.getElementById('uploadedImages');
  let fileCount = 0; // 새롭게 추가되는 파일 input의 인덱스

  // =========================
  //  다중 파일 업로드(COS 호환)
  // =========================
  // + 버튼 클릭 → 새로운 파일 input 생성 후 클릭
  function addFileInputAndOpen() {
    const name = 'file' + (fileCount++); // ★ COS 호환을 위해 서로 다른 name으로 생성
    const input = document.createElement('input');
    input.type = 'file';
    input.name = name;
    input.accept = 'image/*';

    input.addEventListener('change', (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;

      const reader = new FileReader();
      reader.onload = (ev) => {
        addPreviewCard(ev.target.result, name);
      };
      reader.readAsDataURL(file);
    });

    fileInputsHolder.appendChild(input);
    input.click();
  }

  // 미리보기 카드 추가 + 삭제 버튼
  function addPreviewCard(dataUrl, inputName) {
    const card = document.createElement('div');
    card.className = 'uploaded-image';

    const img = new Image();
    img.src = dataUrl;
    img.alt = 'uploaded';
    Object.assign(img.style, { maxWidth: '100%', maxHeight: '100%', objectFit: 'cover' });

    const del = document.createElement('button');
    del.type = 'button';
    del.textContent = '×';
    Object.assign(del.style, {
      position: 'absolute', top: '2px', right: '2px', border: 'none',
      background: 'rgba(0,0,0,0.6)', color: '#fff', width: '20px',
      height: '20px', lineHeight: '20px', borderRadius: '50%', cursor: 'pointer'
    });

    del.addEventListener('click', () => {
      // 대응되는 파일 input 제거
      const input = fileInputsHolder.querySelector(`input[name="${inputName}"]`);
      if (input) input.remove();
      // 미리보기 제거
      card.remove();
    });

    card.appendChild(img);
    card.appendChild(del);

    // + 버튼 앞에 삽입
    const uploadArea = document.getElementById('uploadArea');
    uploadedImagesContainer.insertBefore(card, uploadArea);
  }

  // =========================
  //  기존 로직들 (변경 없음)
  // =========================
  function changeCategory(button) {
    const buttons = document.querySelectorAll('.buttons .btn');
    const deliverySection = document.getElementById('deliverySection');
    const serviceSection  = document.getElementById('serviceSection');

    buttons.forEach(btn => btn.classList.remove('active'));
    button.classList.add('active');

    const target = button.getAttribute('data-target');
    if (target === 'delivery') {
      deliverySection.style.display = 'block';
      serviceSection.style.display = 'none';
    } else {
      deliverySection.style.display = 'none';
      serviceSection.style.display = 'block';
    }
  }

  function sendData() {
    if (confirm("문의 내역을 수정하시겠습니까?")) {
      document.getElementById("oneToOneForm").submit();
      alert("수정 완료");
    }
  }

  // cm_img_url 문자열/JSON 배열 모두 지원
  function parseImgJson(raw) {
    if (!raw) return [];
    if (typeof raw === 'string') {
      const s = raw.trim().replace(/&quot;/g, '"');
      if (s.startsWith('[')) {
        try { return JSON.parse(s); } catch (_) { return []; }
      }
    }
    return [];
  }

  function renderExistingImages() {
    const cont = document.getElementById('uploadedImages');
    const uploadArea = document.getElementById('uploadArea');
    const raw = cont.getAttribute('data-imgjson') || '';
    const urls = parseImgJson(raw);

    urls.forEach(u => {
      if (!u) return;

      const card = document.createElement('div');
      card.className = 'uploaded-image';
      card.setAttribute('data-url', u); // 사진 삭제를 위한 data-url 속성 추가

      const img = new Image();
      img.src = u;
      img.alt = '문의 이미지';
      Object.assign(img.style, { maxWidth: '100%', maxHeight: '100%', objectFit: 'cover' });

      // 기존 사진은 삭제 버튼을 누르면 서버에 별도 요청 없이 그냥 DOM에서만 제거
      // 서버 전송 시 cm_img_url hidden input을 업데이트하는 로직이 필요하지만,
      // 현재 백엔드는 이 hidden input을 그대로 사용하므로 별도 로직 추가 없이
      // 단순 미리보기 삭제 기능만 구현
      const del = document.createElement('button');
      del.type = 'button';
      del.textContent = '×';
      Object.assign(del.style, {
        position: 'absolute', top: '2px', right: '2px', border: 'none',
        background: 'rgba(0,0,0,0.6)', color: '#fff', width: '20px',
        height: '20px', lineHeight: '20px', borderRadius: '50%', cursor: 'pointer'
      });
      del.addEventListener('click', () => {
        // 카드 제거
        card.remove();
        // cm_img_url hidden input의 값 업데이트
        updateHiddenInput();
      });

      card.appendChild(img);
      card.appendChild(del);
      cont.insertBefore(card, uploadArea);
    });
  }

  window.addEventListener("DOMContentLoaded", function() {
    // 카테고리 버튼 표시 상태 세팅
    const categoryValue = "${qna.cm_category}";
    const buttons = document.querySelectorAll('.buttons .btn');
    let matched = false;
    buttons.forEach(btn => {
      if (btn.getAttribute("data-category") === categoryValue) {
        btn.classList.add("active");
        changeCategory(btn);
        matched = true;
      } else {
        btn.classList.remove("active");
      }
    });
    if (!matched && buttons.length > 0) {
      buttons[0].classList.add("active");
      changeCategory(buttons[0]);
    }

    // 기존 이미지들 렌더
    renderExistingImages();
  });

  // ★ 추가된 함수: 숨겨진 입력 필드를 업데이트합니다.
  function updateHiddenInput() {
    const hiddenInput = document.getElementById('cm_img_url');
    const updatedUrls = [];

    // 현재 페이지에 남아있는 모든 'uploaded-image' 카드의 data-url을 수집
    const imageCards = document.querySelectorAll('.uploaded-image');
    imageCards.forEach(card => {
      const url = card.getAttribute('data-url');
      if (url) {
        updatedUrls.push(url);
      }
    });

    // 수집된 URL 리스트를 JSON 문자열로 변환하여 hidden input에 설정
    hiddenInput.value = JSON.stringify(updatedUrls);
  }
</script>
</body>
</html>