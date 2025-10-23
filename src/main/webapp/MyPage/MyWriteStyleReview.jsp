<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8" />
  <title>스타일 리뷰 작성</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/MyPage/mywrite_review.css" />
  <style>
    .wrap{max-width:860px;margin:32px auto;padding:8px 16px}
    .prd{display:flex;gap:14px;align-items:center;border:1px solid #eee;border-radius:12px;padding:12px;margin-bottom:16px}
    .prd img{width:90px;height:110px;object-fit:cover;border-radius:8px}
    .prd .meta{line-height:1.4}
    .row{display:flex;gap:10px;align-items:center}
    .row.space{margin:10px 0}
    .actions{margin-top:16px;display:flex;gap:8px}
    .btn{padding:10px 16px;border:1px solid #222;border-radius:10px;background:#111;color:#fff}
    .btn.light{background:#f7f7f7;color:#111;border-color:#ddd}
    .req{color:#d00;font-size:12px}
    .note{font-size:13px;color:#666}

    /* 썸네일 영역 + 삭제 버튼 */
    .thumbs{display:flex;gap:10px;flex-wrap:wrap;margin-top:8px}
    .thumb{position:relative;width:90px;height:90px}
    .thumb img{width:100%;height:100%;object-fit:cover;border-radius:8px;border:1px solid #ddd}
    .rv-del{
      position:absolute;top:-8px;right:-8px;width:22px;height:22px;border-radius:50%;
      border:none;background:#111;color:#fff;cursor:pointer;line-height:22px;text-align:center
    }

    /* 텍스트 영역을 아래로(가로 100%) */
    #cm_content{
      width:100%;min-height:160px;resize:none;padding:10px;border:1px solid #ddd;border-radius:10px;box-sizing:border-box
    }
    .counter{font-size:12px;color:#666;margin-top:6px}
  </style>
</head>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<body>
<div class="wrap">
  <h2>스타일 리뷰 작성</h2>

  <c:if test="${empty target}">
    <div>잘못된 접근입니다. (대상 주문을 찾을 수 없음)</div>
  </c:if>

  <c:if test="${not empty target}">
    <div class="prd">
      <img src="/product_img/${target.pd_img_url}" alt="${target.pd_name}" />
      <div class="meta">
        <div><strong>${target.pd_brand_name}</strong></div>
        <div>${target.pd_name}</div>
        <div class="grey">${target.oi_label} | ${target.or_date} 구매</div>
      </div>
    </div>

    <form id="styleForm" action="${pageContext.request.contextPath}/Controller" method="post">
      <input type="hidden" name="type" value="StyleReviewSubmit" />
      <input type="hidden" name="cm_category" value="5"/>
      <input type="hidden" name="cm_visible" value="1"/>
      <input type="hidden" name="oi_idx" value="${target.oi_idx}" />
      <input type="hidden" name="pd_idx" value="${target.pd_idx}" />
      <!-- 업로드된 이미지 URL 모음(JSON or 단일 문자열) -->
      <input type="hidden" name="cm_img_url" id="cm_img_url" />

      <!-- 파일 선택 -->
      <div class="row space">
        <label style="min-width:110px">착용 사진 <span class="req">(필수)</span></label>
        <input type="file" id="imgInput" accept="image/*" multiple />
      </div>

      <!-- 썸네일 + 개별 삭제 버튼 -->
      <div id="thumbs" class="thumbs"></div>

      <!-- 스타일 코멘트 (아래로 이동) -->
      <div class="row space" style="align-items:flex-start">
        <label style="min-width:110px;margin-top:6px">스타일 코멘트</label>
        <div style="flex:1">
          <textarea id="cm_content" name="cm_content"
                    placeholder="핏·코디 팁, 사이즈감, 원단감 등 자유롭게 작성해주세요." required></textarea>
          <div class="counter">글자수: <span id="cnt">0</span></div>
        </div>
      </div>

      <div class="row note" style="justify-content:flex-start">
        • 이 리뷰는 스타일 리뷰로 등록되며, 등록 시 1000포인트가 자동 지급됩니다.
      </div>

      <div class="actions">
        <button type="submit" class="btn" id="submitBtn">등록</button>
        <button type="button" class="btn light"
                onclick="location.href='${pageContext.request.contextPath}/Controller?type=MyReview#tab-list'">취소</button>
      </div>
    </form>
  </c:if>
</div>

<script>
  const CTX = '${pageContext.request.contextPath}';

  // 글자수 카운트
  (function(){
    const ta = document.getElementById('cm_content');
    const cnt = document.getElementById('cnt');
    const paint = ()=> cnt.textContent = ta.value.length;
    ta.addEventListener('input', paint);
    paint();
  })();

  // 업로드 환경
  const MAX_SIZE   = 5 * 1024 * 1024; // 5MB
  const ALLOW_EXT  = ['jpg','jpeg','png','webp'];
  const MAX_FILES  = 10;
  const uploadedUrls = []; // 최종 이미지 URL 목록

  function toFull(u){
    if(!u) return '';
    if(/^https?:\/\//i.test(u)) return u;
    if(u.startsWith('/')) return CTX + u;
    return CTX + '/' + u;
  }

  // 썸네일 렌더링(오른쪽 상단 X 버튼 포함)
  function renderThumbs(){
    const box = document.getElementById('thumbs');
    box.innerHTML = '';
    uploadedUrls.forEach((u, idx)=>{
      const cell = document.createElement('div');
      cell.className = 'thumb';
      const img = new Image();
      img.src = toFull(u);
      img.alt = 'review image ' + (idx+1);

      const del = document.createElement('button');
      del.type = 'button';
      del.className = 'rv-del';
      del.dataset.idx = String(idx);
      del.title = '삭제';
      del.textContent = '✕';

      cell.appendChild(img);
      cell.appendChild(del);
      box.appendChild(cell);
    });

    // hidden 동기화
    const hidden = document.getElementById('cm_img_url');
    hidden.value = uploadedUrls.length <= 1 ? (uploadedUrls[0] || '') : JSON.stringify(uploadedUrls);
  }

  // 삭제 클릭 핸들러(위치: 썸네일 컨테이너)
  document.getElementById('thumbs').addEventListener('click', (e)=>{
    const btn = e.target.closest('button.rv-del');
    if(!btn) return;
    const idx = Number(btn.dataset.idx);
    if(Number.isNaN(idx)) return;
    uploadedUrls.splice(idx, 1);
    renderThumbs();
  });

  // 단일 업로드
  function uploadOne(file){
    return new Promise((resolve, reject)=>{
      const ext = (file.name.split('.').pop()||'').toLowerCase();
      if(!ALLOW_EXT.includes(ext)) return reject(new Error('jpg/jpeg/png/webp만 업로드 가능합니다.'));
      if(file.size > MAX_SIZE)     return reject(new Error('파일 용량은 최대 5MB입니다.'));

      const fd = new FormData();
      fd.append('upload', file);

      $.ajax({
        url: CTX + '/Controller?type=uploadReviewImg',
        type: 'post',
        data: fd,
        contentType: false,
        processData: false,
        dataType: 'json'
      }).done(function(res){
        if(res && res.img_url){
          let u = res.img_url.trim();
          if(!/^https?:\/\//i.test(u) && !u.startsWith('/')) u = '/review_img/' + u;
          resolve(u);
        }else{
          reject(new Error('서버 응답에 img_url이 없습니다.'));
        }
      }).fail(function(){
        reject(new Error('이미지 업로드 실패'));
      });
    });
  }

  // 파일 선택 → 업로드 → 목록 반영
  (function(){
    const fileInput = document.getElementById('imgInput');
    fileInput.addEventListener('change', async function(e){
      const files = Array.from(e.target.files || []);
      if(files.length === 0) return;

      if(uploadedUrls.length + files.length > MAX_FILES){
        alert('이미지는 최대 ' + MAX_FILES + '개까지 업로드할 수 있습니다.');
        fileInput.value = '';
        return;
      }

      try{
        for(const f of files){
          const url = await uploadOne(f);
          uploadedUrls.push(url);
        }
        renderThumbs();
      }catch(err){
        alert(err.message);
      }finally{
        fileInput.value = ''; // 같은 파일 재선택 허용
      }
    });
  })();

  // 제출 전 검증: 이미지 ≥ 1, 코멘트 ≥ 10자
  (function(){
    const form = document.getElementById('styleForm');
    form.addEventListener('submit', function(e){
      const imgVal = document.getElementById('cm_img_url').value.trim();
      const content = document.getElementById('cm_content').value.trim();

      if(!imgVal){
        e.preventDefault();
        alert('스타일 리뷰는 사진이 최소 1장 필요합니다.');
        return;
      }
      if(content.length < 10){
        e.preventDefault();
        alert('스타일 코멘트는 최소 10자 이상 입력해주세요.');
        document.getElementById('cm_content').focus();
        return;
      }
    });
  })();
</script>
</body>
</html>
