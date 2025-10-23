<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<%--용준 : 하기전에 코드 분석좀 하게 리뷰좀 이것저것 달아놓겠음--%>
<html>
<head>
    <meta charset="UTF-8">
    <title>My 리뷰</title>
    <link rel="stylesheet" href="../css/MyPage/MyPage.css">
    <link rel="stylesheet" href="../css/MyPage/MyReview.css">
</head>
<body>
<c:set var="CTX" value="${pageContext.request.contextPath}" />
<jsp:include page="/template/header.jsp"/>

<div class="container">
    <jsp:include page="/MyPage/sidebar.jsp"/>

    <div class="main">
        <h2>리뷰</h2>

        <%--  탭 : 리뷰쓰기 / 내 리뷰   --%>
        <div class="tabs">
            <div class="tab active" data-tab="tab-write">리뷰 쓰기</div>
            <div class="tab" data-tab="tab-list">내 리뷰</div>
        </div>

        <!-- 리뷰 쓰기 -->
        <%--  리뷰 작성이 가능한 주문 목록임(주문확정나고 배송상태가 완료 되었을때 쓸 수 있어야할듯 이러면 배송상태도 받아와야할듯) --%>
        <div id="tab-write" class="content-area active">
            <%--       주문 내역이 없으면 아래 내역 표시고--%>
            <c:choose>
                <c:when test="${empty orderlist}">
                    <div class="empty">리뷰를 작성할 수 있는 구매내역이 없어요.</div>
                </c:when>
                <%--  여기는 위에서 한번 걸러지고 리뷰 작성가능한 구매 내역이 있어야 보이는 딴
                  만약--%>
                <c:otherwise>
                    <c:forEach var="order" items="${orderlist}" varStatus="loop">
                        <%-- 상품에 있는 정보들을 일단 저장해놓기--%>
                        <div class="item"
                             data-oi-idx="${order.oi_idx}"
                             data-pd-idx="${order.pd_idx}">
                                <%--  여긴 이미지 파일임 여기서 상품 이미지 클릭 시 상품 상세로 이동해야함
                                  a 태그로 감싼다음에 상품 식별자 전달하면 될듯 mb_idx도 넘겨야 하나? 고민해보기
                                  이건 session에 저장되어있으니 그거 사용하면 될듯--%>
                            <div class="image">
                                    <%--  상품 이미지를 클릭했을 때 상품 상세 페이지로 이동해야함 a태그로 감싸서 상품 식별자 전달 --%>
                                <a href="${pageContext.request.contextPath}/Controller?type=productDetail&pd_idx=${order.pd_idx}" class="link-product">
                                        <%-- 이미지 옆에 alt로 무슨 상품이지니 식별   --%>
                                            <img src="${CTX}/product_img/${order.pd_img_url}" alt="${order.pd_name}" style="width:72px; height:86px;"/>
                                </a>
                            </div>
                            <a class="product-link"
                               href="${pageContext.request.contextPath}/Controller?type=productDetail&pd_idx=${order.pd_idx}">
                                <div class="row">
                                    <strong>${order.pd_brand_name}</strong>
                                        <%--                                        9칸--%>
                                    &emsp;&emsp;&emsp;<small>최대 <span class="point-blue">1000</span>포인트 지급</small><br/>
                                        ${order.pd_name}_${order.oi_color}<br/>
                                    <div class="grey-font">
                                            ${order.oi_label} | ${order.or_date} 리뷰를 쓰면 구매확정됩니다.
                                    </div>
                                </div>
                            </a>
                            <div class="btn-area">
                                    <%--  리뷰 작성 클릭시 선택한 주문/상품 정보를 가지고 리뷰 작성 화면으로 전달   --%>
                                <form action="${pageContext.request.contextPath}/Controller" method="post">
                                        <%--                                    여기있는 WriteReview로 넘기면 되겠찌?--%>
                                    <input type="hidden" name="type" value="WriteReview">
                                    <input type="hidden" name="or_idx" value="${order.or_idx}">
                                    <input type="hidden" name="oi_idx" value="${order.oi_idx}">
                                    <input type="hidden" name="pd_idx" value="${order.pd_idx}">
                                        <%-- 리뷰작성시엔 위 파라미터 값들로 작성 가능하게 처리할 예정인데 상품상세 페이지 아래쪽에 있는 작성칸으로 이동?
                                         아니다 새로운 페이지를 만들어 버리려고 함 like무신사 --%>
                                    <button type="button" class="edit-btn big-btn" onclick="submitForm(this)">
                                        리뷰작성
                                    </button>
                                </form>
                                <form action="${pageContext.request.contextPath}/Controller" method="post">
                                    <input type="hidden" name="type" value="StyleReviewForm"/>
                                    <input type="hidden" name="or_idx" value="${order.or_idx}">
                                    <input type="hidden" name="oi_idx" value="${order.oi_idx}">
                                    <input type="hidden" name="pd_idx" value="${order.pd_idx}">
                                    <button type="submit" class="edit-btn big-btn">스타일 리뷰 작성</button>
                                </form>
                            </div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- 리뷰 내역 -->
        <%-- 여긴 내가 작성한 리뷰 목록 totallist 로 리뷰에 매칭되는 주문/상품 을 가져올 예정 --%>
        <div id="tab-list" class="content-area">
            <c:choose>
                <c:when test="${empty reviewlist}">
                    <div class="empty">작성한 리뷰가 아직 없어요.</div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="review" items="${reviewlist}">
                        <%--  리뷰 리스트 안 토탈리스트 중에서 주문 아이템(oi_idx)를 가진 카드만 표현 --%>
                        <c:forEach var="total" items="${totallist}">
                            <c:if test="${total.oi_idx eq review.cm_oi_idx}">

                                <%-- CommVO 주요 필드
                                    cm_visible: 0 비공개, 1 공개(공개여부)
                                    cm_status : 0 정상, 1 삭제됨(소프트삭제)
                                    cm_star   : 별점(1~5)
                                    cm_img_url: 리뷰 사진(선택 가능하게 null값 허용)
                                    cm_content: 리뷰 내용
                                    cm_date   : 작성 일시
                                    cm_oi_idx : 리뷰가 연결된 주문아이템 키--%>
                                <div class="card" id="review_item">
                                    <div class="card-title flexing">

                                        <c:choose>
                                            <c:when test="${review.cm_category eq 5}">
                                                <span>스타일 리뷰</span>
                                            </c:when>

                                            <c:otherwise>
                                        <!-- 채워진 별 -->
                                            <%-- 별= cm_star(채워진 상태) 빈 별은 5에서 빼야함   --%>
                                        <c:forEach var="i" begin="1" end="${review.cm_star}">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"
                                                 fill="black" width="20" height="20">
                                                <path d="M12 .587l3.668 7.431 8.207 1.192-5.938 5.787
                                                    1.402 8.172L12 18.896l-7.339 3.859
                                                    1.402-8.172-5.938-5.787
                                                    8.207-1.192z"/>
                                            </svg>
                                        </c:forEach>
                                        <!-- 빈 별 -->
                                        <c:forEach var="i" begin="1" end="${5 - review.cm_star}">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"
                                                 fill="none" stroke="black" stroke-width="1"
                                                 width="19" height="19">
                                                <path d="M12 .587l3.668 7.431 8.207 1.192-5.938 5.787
                                                    1.402 8.172L12 18.896l-7.339 3.859
                                                    1.402-8.172-5.938-5.787
                                                    8.207-1.192z"/>
                                            </svg>
                                        </c:forEach>
                                            </c:otherwise>

                                        </c:choose>
                                        <div class="cm_date">
                                                ${review.cm_date}
                                        </div>
                                    </div>
                                    <div class="row flexing">
                                        <div>
                                            <a href="${pageContext.request.contextPath}/Controller?type=productDetail&pd_idx=${review.pd_idx}" class="product-link">
                                                <img src="${total.pd_img_url}" alt="${total.pd_name}" style="width:72px; height:86px;"/>
                                            </a>
                                        </div>
                                        <div style="padding-left: 10px">
                                            <a href="${pageContext.request.contextPath}/Controller?type=productDetail&pd_idx=${review.pd_idx}" class="product-link">
                                                <strong>${total.pd_brand_name}</strong><br/>
                                                    ${total.pd_name}_${total.oi_color}<br/>
                                                <div class="grey-font">${total.oi_label} | ${total.or_date} 구매확정</div>
                                            </a>
                                        </div>
                                    </div>

                                    <br/>
                                        <%-- 여긴 리뷰사진(있어도 되고 없어도 되는 선택) --%>
                                        <%--                                    <c:if test="${not empty review.cm_img_url}">--%>
                                        <%--                                        <img src="${review.cm_img_url}" alt="review image" class="thumb"/>--%>
                                        <%--                                    </c:if>--%>

                                    <!-- 다중: cm_img_url 이 JSON 배열 문자열이면(대괄호 시작) -->
                                    <c:choose>
                                        <c:when test="${not empty review.cm_img_url and fn:startsWith(review.cm_img_url, '[')}">
                                            <div class="rv-gallery"
                                                 data-imgjson="<c:out value='${review.cm_img_url}'/>"
                                                 data-ctx="${CTX}">
                                            </div>
                                        </c:when>

                                        <%-- 단일: 일반 문자열 URL --%>
                                        <c:when test="${not empty review.cm_img_url}">
                                            <div class="rv-gallery"
                                                 data-single="<c:out value='${review.cm_img_url}'/>"
                                                 data-ctx="${CTX}">
                                            </div>
                                        </c:when>

                                        <%-- 이미지 없음 --%>
                                        <c:otherwise>
                                            <div class="rv-noimg">이미지 없음</div>
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="row-container">
                                        <div class="content">
                                                ${review.cm_content}
                                        </div>
                                    </div>

                                        <%-- 리뷰 수정.... 기능구현 해야겠지..?get이다용준아...--%>
                                        <%--  뺴엑 버튼 따로 뺴놓음   --%>
                                    <div class="card-actions">

                                        <%-- 리뷰 수정 분기 처리--%>
                                        <c:choose>
                                            <c:when test="${review.cm_category eq 5}">
                                                <form action="${pageContext.request.contextPath}/Controller" method="get">
                                                    <input type="hidden" name="type" value="StyleReviewEdit">
                                                    <input type="hidden" name="cm_idx" value="${review.cm_idx}">
                                                    <button type="submit" class="btn small">스타일 리뷰 수정</button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                            <form action="${pageContext.request.contextPath}/Controller" method="get">
                                                <input type="hidden" name="type" value="EditReview">
                                                <input type="hidden" name="cm_idx" value="${review.cm_idx}">
                                                <button type="submit" class="btn small">리뷰 수정</button>
                                            </form>
                                            </c:otherwise>
                                        </c:choose>

                                        <form action="${pageContext.request.contextPath}/Controller" method="post">
                                            <input type="hidden" name="type" value="DeleteReview">
                                            <input type="hidden" name="cm_idx" value="${review.cm_idx}">
                                            <button type="button" class="btn small danger"
                                                    onclick="delete_review(this.form)">리뷰 삭제</button>
                                        </form>
                                    </div>
                                </div>
                            </c:if>
                        </c:forEach>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<jsp:include page="/template/footer.jsp"/>

<script>

    // 컨텍스트 경로(예: /~~)
    const CTX = '${pageContext.request.contextPath}';
    function toFull(u){
        if(!u) return '';
        if(/^https?:\/\//i.test(u)) return u; // 절대 URL
        if(u.startsWith('/')) return CTX + u; // /review_img/.. -> /컨텍스트/review_img/..
        return CTX + '/' + u;
    }

    // 탭 전환
    document.addEventListener('DOMContentLoaded', function () {
        const tabs = document.querySelectorAll('.tab');
        const panes = document.querySelectorAll('.content-area');

        //탭전환 활성화
        function activateTab(tabName) {
            tabs.forEach(x => x.classList.remove('active'));
            panes.forEach(p => p.classList.remove('active'));
            const t = document.querySelector(`.tab[data-tab="${tabName}"]`);
            const pane = document.getElementById(tabName);
            if (t) t.classList.add('active');
            if (pane) pane.classList.add('active');
        }

        // 현재 URL의 query parameter와 hash(#) 확인
        const params = new URLSearchParams(location.search);
        const qTab = params.get('tab');

        // 기본값 계산: 해시 우선, 그다음 ?tab=, 없으면 'tab-write'
        const initial = (location.hash && location.hash.substring(1)) || qTab || 'tab-write';
        activateTab(initial);

        // 만약 ?tab=으로 들어왔다면 URL을 #hash 형태로 교체해서 유지
        if (qTab && history.replaceState) {
            history.replaceState(null, '', '#' + qTab);
        }

        // 클릭 시: 탭 전환 + 해시 갱신
        tabs.forEach(t => {
            t.addEventListener('click', () => {
                const tabName = t.dataset.tab;  // 'tab-write' | 'tab-list'
                activateTab(tabName);
                if (history.replaceState) {
                    history.replaceState(null, '', '#' + tabName);
                } else {
                    location.hash = '#' + tabName;
                }
            });
        });


        // 저장후에 리다이렉트 목록 탭 화면 보여주게
        if (location.hash === '#tab-list') {
            const t = document.querySelector('.tab[data-tab="tab-list"]');
            if (t)
                t.click();
        }
        //뒤로가및 앞으로가기했을때도 해시 변경 유지
        window.addEventListener('hashchange', () => {
            const name = (location.hash && location.hash.substring(1)) || 'tab-write';
            activateTab(name);
        });

        // 리뷰 작성 → 취소 시 → 내리뷰 탭으로 이동
        if (location.hash === '#tab-myreview') {
            activateTab('tab-myreview');
        }

        //모든 갤러리 호출 없어도 될지도
        // renderAllGalleries();
    });

    //리뷰 삭제 AJAX 방식으로 컨트롤러 호출 하고 카드 제거
    function delete_review(frm){
        if(!confirm('정말 삭제하시겠어요?'))
            return;
        $.ajax({
            url: frm.action,
            type: frm.method,
            data: $(frm).serialize(),
            success: function (res) {
                // 삭제된 리뷰 제거
                $(frm).closest('.card').remove();
            },
            error: function (err) {
                alert('삭제에 실패했습니다. 잠시 후 다시 시도해주세요.');
            }
        });
    }

    //     ===================용준: 리뷰 작성 이동  ==============
    //버튼 클릭시 해당 폼을 이동시켜버림 type 이 writereview
    //액션에서 pd_idx, oi_idx, or_idx로 상품 및 주문정보를 조회해서 작성화면구성 예정
    function submitForm(btn) {
        const frm = btn.closest('form');
        if (frm) frm.submit();
    }
    //===================================추가=======================
    //상대 및 절대 경로 보정함수
    function fixUrl(u, ctx){
        if(!u) return '';
        const isAbsolute = /^https?:\/\//i.test(u);
        if(isAbsolute) return u;
        if(u.startsWith('/')) return ctx + u;
        return ctx + '/' + u;
    }

    //개별 갤러리 렌더링
    function renderGallery(el){
        const ctx = el.dataset.ctx || '';
        const json = el.dataset.imgjson; //json배열
        const single = el.dataset.single; //단일

        //한번더 url 보정함수
        function fixUrl(u){
            if(!u) return '';
            if(/^https?:\/\//i.test(u)) return u;
            return (u.startsWith('/') ? ctx + u : ctx + '/' + u);
        }

        let urls = [];
        //json배열로 들어온경우
        if(json){
            try{
                const arr = JSON.parse(json);
                if(Array.isArray(arr)) urls = arr.filter(s => typeof s === 'string' && s.trim());
            }catch(_){}
            //단일이미지로
        }else if(single){
            urls = [single];
        }

        //이미지 없을떄
        if(urls.length === 0){
            el.textContent = '이미지 없음';
            el.classList.add('rv-noimg');
            return;
        }

        //초기화
        el.innerHTML = '';
        const MAX_SHOW = 3;
        const show = urls.slice(0, MAX_SHOW);
        const rest = urls.length - show.length;

        show.forEach((u, i)=>{
            const box = document.createElement('div');
            box.className = 'rv-thumb';

            const img = new Image();
            img.loading = 'lazy';
            img.src = fixUrl(u);
            img.alt = 'review image ' + (i+1);

            box.appendChild(img);
            el.appendChild(box);
        });

        //4장 이상일경우 마지막 이미지엔 + 처리
        if(rest > 0){
            const box = document.createElement('div');
            box.className = 'rv-thumb';

            const img = new Image();
            img.loading = 'lazy';
            img.src = fixUrl(urls[MAX_SHOW] || urls[urls.length-1]);
            const more = document.createElement('div');
            more.className = 'rv-more';
            more.textContent = '+' + rest;

            box.appendChild(img);
            box.appendChild(more);
            el.appendChild(box);
        }
    }

    //페이지 로드시 갤러리 렌더
    document.addEventListener('DOMContentLoaded', function(){
        document.querySelectorAll('.rv-gallery').forEach(renderGallery);
    });

    document.addEventListener('DOMContentLoaded', function() {
        const CTX = '${pageContext.request.contextPath}';
        document.querySelectorAll('#tab-list a.product-link img').forEach(img => {
            const raw = img.getAttribute('src') || '';
            const isAbs = /^https?:\/\//i.test(raw) || raw.startsWith('/');
            if (!isAbs) {
                // DB에는 product/...로 들어있으니 여기서 /product_img/ 붙여준다
                img.setAttribute('src', CTX + '/product_img/' + raw);
            }
        });
    });

</script>
</body>
</html>