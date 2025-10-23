// ===== 공통 상태 =====
let currentTab = 'product';
let productStart = 0;
let generalStart = 0;
let perPage = 6;
let isLoading = false;

// 전역 데이터/컨텍스트 가드
window.productQnAlist = window.productQnAlist || [];
window.generalQnAlist = window.generalQnAlist || [];
var CTX = (typeof window !== 'undefined' && window.CTX) ? window.CTX : '';

// ===== 유틸 =====
function toFull(u) {
    if (!u) return '';
    if (/^https?:\/\//i.test(u)) return u;             // 절대 URL
    if (u.startsWith('/')) return (CTX ? CTX + u : u);  // /path
    return (CTX ? (CTX + '/' + u) : ('/' + u));         // 상대 → 컨텍스트 보정
}
function toProductImg(u) {
    if (!u) return '';
    if (/^https?:\/\//i.test(u)) return u;
    if (u.startsWith('/')) return (CTX ? CTX + u : u);
    // 파일명만 온 경우 product_img 하위로 보정
    return (CTX ? (CTX + '/product_img/' + u) : ('/product_img/' + u));
}
// cm_img_url: JSON 배열/단일 문자열/빈값 모두 배열로 정규화
function getImagesFrom(vo) {
    const v = vo && vo.cm_img_url;
    if (!v) return [];
    if (Array.isArray(v)) return v;
    if (typeof v === 'string') {
        const s = v.trim();
        if (s.startsWith('[')) { try { return JSON.parse(s); } catch { return []; } }
        return [s];
    }
    return [];
}

// ===== 상품 문의 렌더링 =====
// ===== 상품 문의 렌더링 =====
function renderProductQnA() {
    let container = document.getElementById('productContainer');
    let loadingDiv = document.getElementById('productLoading');
    let endDiv = document.getElementById('productEnd');

    if (productStart >= productQnAlist.length || isLoading) {
        if (productStart >= productQnAlist.length && endDiv.style.display !== 'block') {
            endDiv.style.display = 'block';
        }
        return;
    }

    isLoading = true;
    loadingDiv.style.display = 'block';

    setTimeout(() => {
        let end = Math.min(productStart + perPage, productQnAlist.length);

        for (let i = productStart; i < end; i++) {
            let w = productQnAlist[i];
            let visibilityText = w.cm_visible;
            let isPrivate = visibilityText === '비공개';
            let visibilityClass = isPrivate ? 'private' : 'public';

            // 답변 HTML
            let answersHtml = "";
            if (w.answers && Array.isArray(w.answers) && w.answers.length > 0) {
                answersHtml = '<div class="answer-section">';
                w.answers.forEach(ans => {
                    answersHtml += `
                        <div class="answer-item" style="background:#f8f9fa;padding:12px;margin:8px 0;border-left:3px solid #007bff;">
                            <div class="answer-label" style="font-weight:bold;color:#007bff;margin-bottom:5px;">📝 답변</div>
                            <div class="answer-text" style="line-height:1.5;">${ans.rc_comment || '답변 내용 없음'}</div>
                            <div class="answer-meta" style="color:#6c757d;font-size:.9em;margin-top:8px;">답변일: ${ans.rc_date || '날짜 없음'}</div>
                        </div>
                    `;
                });
                answersHtml += '</div>';
            } else {
                answersHtml = '<div class="no-answer" style="color:#6c757d;font-style:italic;padding:10px;">📭 아직 답변이 없습니다.</div>';
            }

            // ★ 첨부 이미지(여러 장) 처리 - 링크 대신 이미지 태그로 변경
            const imgs = getImagesFrom(w);
            let imgsHtml = ''; // 파일 링크 대신 이미지 태그를 담을 변수
            if (imgs.length) {
                const imgTags = imgs.map(u => {
                    const src = toFull(u);
                    // 이미지를 클릭하면 원본이 열리도록 링크 추가 가능
                    return `<a href="${src}" target="_blank" style="display:inline-block;margin-right:5px;width:80px;height:80px;overflow:hidden;border:1px solid #ddd;border-radius:4px;">
                                <img src="${src}" style="width:100%;height:100%;object-fit:cover;">
                            </a>`;
                }).join('');
                imgsHtml = `<div class="qna-images-container" style="display:flex;flex-wrap:wrap;gap:5px;margin-top:10px;">${imgTags}</div>`;
            }

            let QnACard = document.createElement('div');
            QnACard.id = 'qna_item';
            QnACard.innerHTML =
                '<div class="first-container">' +
                '<div class="left-info">' +
                '<img src="' + toProductImg(w.pd_img_url) + '" alt="' + (w.pd_name || '') + '" style="width:88px;height:88px;" />' +
                '</div>' +
                '<div class="center-info">' +
                (w.cm_date || '') + '<br/>' +
                '<strong>' + (w.pd_brand_name || '') + '</strong>' +
                (w.pd_name || '') + '<br/>' +
                '</div>' +
                '<div class="right-info ' + visibilityClass + '">' +
                visibilityText +
                '</div>' +
                '</div>' +
                '<div class="content-detail">' +
                '<div class="content-label" style="display:flex;position:relative;">문의 내용' +
                '<div class="edit-actions" style="position:absolute;right:10px;">' +
                '<button onclick="editQnA(\'' + w.cm_idx + '\')" style="color:#22222280;background:#fff;border:none;padding:5px 10px;border-radius:3px;cursor:pointer;">수정</button>' +
                '<button onclick="removeQnA(\'' + w.cm_idx + '\')" style="color:#22222280;background:#fff;border:none;padding:5px 10px;border-radius:3px;cursor:pointer;">삭제</button>' +
                '</div>' +
                '</div>' +
                '<div class="content-text" style="padding-bottom:20px">' +
                (w.cm_content || '') +
                '</div>' +
                imgsHtml + //사진 카드들 띄우는 곳
                answersHtml +
                '</div>';

            container.appendChild(QnACard);

            // 제목 블록 클릭시 상세 토글
            QnACard.querySelector('.first-container').addEventListener('click', function (e) {
                e.stopPropagation();
                let contentDetail = QnACard.querySelector('.content-detail');
                contentDetail.classList.toggle('show');
            });
        }

        productStart = end;
        isLoading = false;
        loadingDiv.style.display = 'none';

        if (productStart >= productQnAlist.length) {
            endDiv.style.display = 'block';
        }
    }, 300);
}

// ===== 기타 문의 렌더링 =====
// ===== 기타 문의 렌더링 =====
function renderGeneralQnA() {
    let container = document.getElementById('generalContainer');
    let loadingDiv = document.getElementById('generalLoading');
    let endDiv = document.getElementById('generalEnd');

    if (generalStart >= generalQnAlist.length || isLoading) {
        if (generalStart >= generalQnAlist.length && endDiv.style.display !== 'block') {
            endDiv.style.display = 'block';
        }
        return;
    }

    isLoading = true;
    loadingDiv.style.display = 'block';

    setTimeout(() => {
        let end = Math.min(generalStart + perPage, generalQnAlist.length);

        for (let i = generalStart; i < end; i++) {
            let w = generalQnAlist[i];
            let visibilityText = w.cm_visible;
            let isPrivate = visibilityText === '비공개';
            let visibilityClass = isPrivate ? 'private' : 'public';

            // 답변 HTML
            let answersHtml = "";
            if (w.answers && Array.isArray(w.answers) && w.answers.length > 0) {
                answersHtml = '<div class="answer-section">';
                w.answers.forEach(ans => {
                    answersHtml += `
                        <div class="answer-item" style="background:#f8f9fa;padding:12px;margin:8px 0;border-left:3px solid #28a745;">
                            <div class="answer-label" style="font-weight:bold;color:#28a745;margin-bottom:5px;">📝 답변</div>
                            <div class="answer-text" style="line-height:1.5;">${ans.rc_comment || '답변 내용 없음'}</div>
                            <div class="answer-meta" style="color:#6c757d;font-size:.9em;margin-top:8px;">답변일: ${ans.rc_date || '날짜 없음'}</div>
                        </div>
                    `;
                });
                answersHtml += '</div>';
            } else {
                answersHtml = '<div class="no-answer" style="color:#6c757d;font-style:italic;padding:10px;">📭 아직 답변이 없습니다.</div>';
            }

            // ★ 첨부 이미지(여러 장) 처리 - 링크 대신 이미지 태그로 변경
            const imgs = getImagesFrom(w);
            let imgsHtml = '';
            if (imgs.length) {
                const imgTags = imgs.map(u => {
                    const src = toFull(u);
                    return `<a href="${src}" target="_blank" style="display:inline-block;margin-right:5px;width:80px;height:80px;overflow:hidden;border:1px solid #ddd;border-radius:4px;">
                                <img src="${src}" style="width:100%;height:100%;object-fit:cover;">
                            </a>`;
                }).join('');
                imgsHtml = `<div class="qna-images-container" style="display:flex;flex-wrap:wrap;gap:5px;margin-top:10px;">${imgTags}</div>`;
            }

            let QnACard = document.createElement('div');
            QnACard.id = 'qna_item';
            QnACard.innerHTML =
                '<div class="first-container">' +
                '<div class="left-info">' +
                '<div style="width:88px;height:88px;background:#f0f0f0;border-radius:6px;display:flex;align-items:center;justify-content:center;color:#666;">💬</div>' +
                '</div>' +
                '<div class="center-info">' +
                (w.cm_date || '') + '<br/>' +
                '<strong>기타 문의</strong><br/>' +
                '</div>' +
                '<div class="right-info ' + visibilityClass + '">' +
                visibilityText +
                '</div>' +
                '</div>' +
                '<div class="content-detail">' +
                '<div class="content-label" style="display:flex;position:relative;">문의 내용' +
                '<div class="edit-actions" style="position:absolute;right:10px;">' +
                '<button onclick="editQnA(\'' + w.cm_idx + '\')" style="color:#22222280;background:#fff;border:none;padding:5px 10px;border-radius:3px;cursor:pointer;">수정</button>' +
                '<button onclick="removeQnA(\'' + w.cm_idx + '\')" style="color:#22222280;background:#fff;border:none;padding:5px 10px;border-radius:3px;cursor:pointer;">삭제</button>' +
                '</div>' +
                '</div>' +
                '<div class="content-text">' +
                (w.cm_content || '') +
                '</div>' +
                imgsHtml + // ★ `filesHtml` 대신 `imgsHtml`을 삽입
                answersHtml +
                '</div>';

            container.appendChild(QnACard);

            // 제목 블록 클릭시 상세 토글
            QnACard.querySelector('.first-container').addEventListener('click', function (e) {
                e.stopPropagation();
                let contentDetail = QnACard.querySelector('.content-detail');
                contentDetail.classList.toggle('show');
            });
        }

        generalStart = end;
        isLoading = false;
        loadingDiv.style.display = 'none';

        if (generalStart >= generalQnAlist.length) {
            endDiv.style.display = 'block';
        }
    }, 300);
}

// ===== 탭 전환 이벤트 =====
document.querySelectorAll('.tab-btn').forEach(btn => {
    btn.addEventListener('click', function() {
        // 탭 버튼 활성화 상태 변경
        document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
        this.classList.add('active');

        // 탭 컨텐츠 표시/숨김
        document.querySelectorAll('.tab-content').forEach(content => content.classList.remove('active'));

        let tabType = this.getAttribute('data-tab');
        currentTab = tabType;

        if (tabType === 'product') {
            document.getElementById('productTab').classList.add('active');
        } else {
            document.getElementById('generalTab').classList.add('active');
            if (generalStart === 0) {
                renderGeneralQnA();
            }
        }
    });
});

// ===== 초기 렌더링 =====
renderProductQnA();

// ===== 무한 스크롤 =====
let scrollTimeout;
window.addEventListener('scroll', () => {
    if (scrollTimeout) clearTimeout(scrollTimeout);
    scrollTimeout = setTimeout(() => {
        if (window.innerHeight + window.scrollY >= document.body.offsetHeight - 100) {
            if (currentTab === 'product') {
                renderProductQnA();
            } else {
                renderGeneralQnA();
            }
        }
    }, 100);
});

// ===== 수정/삭제 =====
function editQnA(cmIdx) {
    location.href = "/Controller?type=EditQnAPage&cm_idx=" + cmIdx;
}
function removeQnA(cmIdx){
    if (confirm("문의 내역을 삭제하시겠습니까?")) {
        location.href = "/Controller?type=RemoveQnA&cm_idx=" + cmIdx;
        alert("삭제 완료");
    }
}
