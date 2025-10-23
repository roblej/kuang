<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>리뷰 작성</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/MyPage/mywrite_review.css" />
    <style>
        /* 페이지 전용 최소 스타일 css도 한번에 여따 넣어놈 */
        .wrap{max-width:860px;margin:32px auto;padding:8px 16px}
        .prd{display:flex;gap:14px;align-items:center;border:1px solid #eee;border-radius:12px;padding:12px;margin-bottom:16px}
        .prd img{width:90px;height:110px;object-fit:cover;border-radius:8px}
        .prd .meta{line-height:1.4}
        /*별찍기 css 여기에 js로 active처리*/
        .rating{display:flex;gap:4px;margin:12px 0}
        .rating input{display:none}
        .rating label{cursor:pointer;font-size:28px;color:#ccc;}
        .rating label.active{color:#f5b301;}

        /**/
        .file-row, .vis-row{margin:10px 0}
        textarea{width:100%;min-height:160px;padding:10px;border:1px solid #ddd;border-radius:10px}
        .row{display:flex;justify-content:space-between;align-items:center}
        .actions{margin-top:16px;display:flex;gap:8px}
        .btn{padding:10px 16px;border:1px solid #222;border-radius:10px;background:#111;color:#fff}
        .btn.light{background:#f7f7f7;color:#111;border-color:#ddd}
        .counter{font-size:12px;color:#666}
        .preview{
            display:flex;
            flex-wrap:nowrap;        /* 줄바꿈 금지 */
            gap:10px;
            overflow-x:auto;         /* 가로 스크롤 */
            padding:8px 0 4px;
            scroll-snap-type:x mandatory; /* 스크롤 스냅(선택) */
        }
        /* 각 썸네일 고정 크기 셀 */
        .preview-cell{
            position:relative;
            width:180px;             /* 필요 시 120~200px 사이로 조절 */
            height:120px;
            flex:0 0 auto;           /* 줄바꿈 없이 일렬 배치 */
            scroll-snap-align:start; /* 스크롤 스냅(선택) */
        }
        /* 이미지 꽉 채우기 */
        .preview-cell img{
            width:100%;
            height:100%;
            object-fit:cover;
            border-radius:8px;
            border:1px solid #ddd;
        }
        /* 삭제(X) 버튼: 우상단 오버레이 */
        .preview-cell .rv-del{
            position:absolute;
            top:4px; right:4px;
            width:22px; height:22px;
            border:none;
            border-radius:50%;
            background:#111; color:#fff;
            cursor:pointer;
            line-height:22px; text-align:center;
        }
        .preview img{max-height:140px;border:1px solid #eee;border-radius:8px}
        #cm_content{
            width:100%;
            height:160px;            /* 높이 고정 */
            resize:none;             /* 크기 조절 비활성화 */
            padding:10px;
            border:1px solid #ddd;
            border-radius:10px;
            box-sizing:border-box;
        }
    </style>
</head>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<body>
<div class="wrap">
    <h2>리뷰 작성</h2>

<%--    target이 없을떄 --%>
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

        <form id="reviewForm" action="${pageContext.request.contextPath}/Controller" method="post">
            <input type="hidden" name="type" value="SubmitReview" />
            <input type="hidden" name="oi_idx" value="${target.oi_idx}" />
            <input type="hidden" name="pd_idx" value="${target.pd_idx}" />
                <%--이미지 넣기 위해  ajax처리할예정--%>
            <input type="hidden" name="cm_img_url" id="cm_img_url" />

            <!-- 별점 -->
            <div>
                <label>별점</label>
                <div class="rating" id="rating">
                    <!-- 좌측 정렬: 1 ~ 5 순서 -->
                    <input type="radio" id="star1" name="cm_star" value="1"><label for="star1" data-value="1">★</label>
                    <input type="radio" id="star2" name="cm_star" value="2"><label for="star2" data-value="2">★</label>
                    <input type="radio" id="star3" name="cm_star" value="3"><label for="star3" data-value="3">★</label>
                    <input type="radio" id="star4" name="cm_star" value="4"><label for="star4" data-value="4">★</label>
                    <input type="radio" id="star5" name="cm_star" value="5" checked><label for="star5" data-value="5">★</label>
                </div>

            </div>

            <!-- 내용 -->
            <div>
                <label for="cm_content">내용</label>
                <div class="row">
                    <span class="counter"><span id="cnt">0</span>/1000</span>
                </div>
                <textarea id="cm_content" name="cm_content" maxlength="1000" required placeholder="상품 사용 후기를 솔직하게 남겨주세요."></textarea>
            </div>

            <!-- 이미지(선택) -->
            <div class="file-row">
                <label for="cm_img_file">사진 첨부(선택)</label>
                <%--  다중 파일 입력 허용처리 --%>
                <input type="file" id="cm_img_file" accept="image/*" multiple/>
<%--                <input type="hidden" name="cm_img_url" id="cm_img_url" />--%>
                <div class="preview" id="preview"></div>
            </div>

            <!-- 공개 여부 -->
            <input type="hidden" name="cm_visible" id="cm_visible" value="1">
            <label>
                <input type="checkbox" id="visibleToggle"> 비공개
            </label>

            <div class="actions">
                <button type="submit" class="btn" id="submitBtn">등록</button>
                <button type="button" class="btn light"
                        onclick="location.href='${pageContext.request.contextPath}/Controller?type=MyReview#tab-list'">
                    취소
                </button>
            </div>
        </form>
    </c:if>
</div>

<script>

    // 컨텍스트 경로(예: /~~)
    const CTX = '${pageContext.request.contextPath}';
    function toFull(u){
        if(!u) return '';
        if(/^https?:\/\//i.test(u)) return u; // 절대 URL
        if(u.startsWith('/')) return CTX + u; // /review_img/.. -> /컨텍스트/review_img/..
        return CTX + '/' + u;
    }

    document.getElementById('visibleToggle').addEventListener('change', (e)=>{
        document.getElementById('cm_visible').value = e.target.checked ? '0' : '1';
    });

    // 별점 시각 효과 active 처리까지 완
    (function(){
        const labels = Array.from(document.querySelectorAll('#rating label'));
        const inputs = Array.from(document.querySelectorAll('#rating input'));
        function paint(){
            const checked = inputs.find(i=>i.checked);
            const val = checked ? Number(checked.value) : 0;
            labels.forEach(l=> l.classList.toggle('active', Number(l.dataset.value) <= val));
        }
        labels.forEach(l=> l.addEventListener('click', ()=>{
            const forId = l.getAttribute('for');
            const input = document.getElementById(forId);
            if(input){ input.checked = true; paint(); }
        }));
        inputs.forEach(i=> i.addEventListener('change', paint));
        paint();
    })();


    // 글자수 카운트
    (function(){
        const ta = document.getElementById('cm_content');
        const cnt = document.getElementById('cnt');
        if(ta){ ta.addEventListener('input', ()=>{ cnt.textContent = ta.value.length; }); cnt.textContent = ta.value.length; }
    })();

    // 공개/비공개 초기값 및 토글
    (function(){
        const hidden = document.getElementById('cm_visible');
        const toggle = document.getElementById('visibleToggle');
        // 서버에서 rv.cm_visible(0/1)이 넘어왔다면 반영
        <%-- rv.cm_visible==0 (비공개)면 체크되어있어얗ㅁ --%>
        <c:if test="${rv.cm_visible == 0}">
        toggle.checked = true;
        hidden.value = '0';
        </c:if>
        toggle.addEventListener('change', function(){
            hidden.value = this.checked ? '0' : '1';
        });
    })();

    //기본 세팅
    const MAX_SIZE = 5 * 1024 * 1024; // 파일 1개 최대 5MB로 지정
    const ALLOW_EXT = ['jpg','jpeg','png','webp'];//이 형태만 허용할거
    const MAX_FILES = 10; //파일 최대개수는

    const uploadedUrls = [];//URL들을 넣을걸 배열 형태로 만들거

    //유틸함수 미리보기 랜더링(여기서 지울수 있게 처리할 예정
    function renderPreview(){
        const box = document.getElementById('preview');
        box.innerHTML = "";
        uploadedUrls.forEach((u, idx)=>{
            const cell = document.createElement('div');
            cell.className = 'preview-cell';

            const img = new Image();
            img.src = toFull(u);
            img.alt = 'review image ' + (idx + 1);

            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'rv-del';
            btn.dataset.idx = String(idx);
            btn.title = '삭제';
            btn.textContent = '✕';

            cell.appendChild(img);
            cell.appendChild(btn);
            box.appendChild(cell);
        });
        syncHidden();
    }

    function syncHidden(){
        const hidden = document.getElementById('cm_img_url');
        if(uploadedUrls.length === 0) hidden.value = "";
        else if(uploadedUrls.length === 1) hidden.value = uploadedUrls[0];
        else hidden.value = JSON.stringify(uploadedUrls);
    }

    // 초기 로드: DB 값(JSON 배열 or 단일 문자열) 파싱
    (function initFromDB(){
        const raw = (document.getElementById('__raw_img_val')?.value || '').trim();
        if(raw){
            try{
                if(raw.startsWith('[')){
                    const arr = JSON.parse(raw);
                    arr.forEach(s => { if(typeof s==='string' && s.trim()) uploadedUrls.push(s.trim()); });
                }else{
                    uploadedUrls.push(raw);
                }
            }catch(_){ uploadedUrls.push(raw); }
        }
        renderPreview();
    })();

    // X 버튼 삭제(버튼 요소를 안정적으로 찾음)
    document.getElementById('preview').addEventListener('click', (e)=>{
        const btn = e.target.closest('button.rv-del');
        if(!btn) return;
        const idx = Number(btn.dataset.idx);
        if(Number.isNaN(idx)) return;
        uploadedUrls.splice(idx, 1);
        renderPreview();
    });
    
    //유틸 콜백 함수: 파일 하나 업로드 일떄 사용하고 파라미터로 file
    function uploadOne(file){
        return new Promise((resolve, reject)=>{
            const ext = (file.name.split('.').pop() || '').toLowerCase();
            if(!ALLOW_EXT.includes(ext)){
                return reject(new Error('jpg/jpeg/png/webp만 업로드 가능합니다.'));
            }
            if(file.size > MAX_SIZE){
                return reject(new Error('파일 용량은 최대 5MB입니다.'));
            }

            //이쪽은 기존 기능 최대한 유지함
            const fd = new FormData();
            fd.append('upload', file); //

            $.ajax({
                url: '${pageContext.request.contextPath}/Controller?type=uploadReviewImg',
                type: 'post',
                data: fd,
                contentType: false,
                processData: false,
                dataType: 'json'
            }).done(function(res){
                if(res && res.img_url){
                    let u = res.img_url.trim();
                    // 절대 URL이면 그대로
                    if (/^https?:\/\//i.test(u)) {
                        return resolve(u);
                    }
                    // 슬래시 없이 파일명만 오면 /review_img/ 붙임
                    if (!u.startsWith('/')) {
                        u = '/review_img/' + u;
                    }
                    // 이미 /review_img/... 같은 상대경로면 그대로
                    resolve(u);
                }else{
                    reject(new Error('서버 응답에 img_url이 없습니다.'));
                }
            }).fail(function(){
                reject(new Error('이미지 업로드 실패'));
            });
        });
    }

    //파일 선택 이벤트
    (function () {
        const fileInput = document.getElementById('cm_img_file');
        fileInput.setAttribute('multiple','multiple'); // 다중 선택 허용함

        fileInput.addEventListener('change', async function(e){
            const files = Array.from(e.target.files || []);
            if(files.length === 0)
                return;

            // 총 개수 제한 현재는 10개
            if(uploadedUrls.length + files.length > MAX_FILES){
                alert('이미지는 최대 ' + MAX_FILES + '개까지 업로드할 수 있습니다.');
                fileInput.value = '';
                return;
            }

            // 미리보기: 로컬 프리뷰 즉시 뿌리고 싶으면이거 해제 하면 되긴하는데 모르겠음
//  const prev = document.getElementById('preview');
//  files.forEach(f=>{
//    const img = document.createElement('img');
//    img.src = URL.createObjectURL(f);
//    img.style.width='120px'; img.style.height='120px'; img.style.objectFit='cover';
//    img.style.margin='4px'; img.style.border='1px solid #ddd'; img.style.borderRadius='8px';
//    prev.appendChild(img);
//  });
            try{
                // 업로드 순차 처리 서버에서 어떻게 받을지 정확히 모르지만 한개씩 들어올테니
                for(const f of files){
                    const url = await uploadOne(f);
                    uploadedUrls.push(url);
                }
                renderPreview();
            }catch(err){
                alert(err.message);
            }finally{
                // 같은 파일 다시 선택 가능하도록 리셋
                fileInput.value = '';
            }
        });
    })();


    // 업로드 성공 콜백에서 경로 정규화 + push
    function handleUploadSuccess(u){
        let url = (u||'').trim();
        if(!/^https?:\/\//i.test(url) && !url.startsWith('/')) url = '/review_img/' + url;
        uploadedUrls.push(url);
        renderPreview();
    }

    // ==== 제출 안정장치 ====
    (function(){
        const form = document.getElementById('reviewForm');
        form.addEventListener('submit', function(e){
            const fileInput = document.getElementById('cm_img_file');
            const hiddenVal = document.getElementById('cm_img_url').value;

            console.log('[submit] cm_img_file =', fileInput);
            console.log('[submit] cm_img_url =', hiddenVal);

            // 업로드 실패할 경우 : 사용자가 뉴 파일 넣었는데도 히든값을 못찾아서 안되는경우가 이경우에 해당
            if(fileInput && fileInput.files && fileInput.files.length > 0 && !hiddenVal){
                e.preventDefault();
                alert('이미지 업로드에 실패했습니다. 잠시 후 다시 시도해주세요.');
                return;
            }
            // 선택/업로드 후 전부 삭제한 경우는 hiddenVal이 빈 문자열어도 ㄱㅊ 정상임 그대로 제출
        });
    })();
</script>
</body>
</html>
