<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
<%--     용준 :스타일이 안쳐먹어서 여기다 넣어봄
 여기다 넣으니깐 먹네 그럼 나중에 프로덕트 디테일.css에 있는건 지울게--%>
    <style id="rv-inline-style">
        /* 썸네일 가로 스크롤 + 동일 크기 */
        .rv-gallery{
            display:flex !important;
            gap:8px !important;
            flex-wrap:nowrap !important;
            overflow-x:auto !important;
            padding-bottom:4px !important;
        }
        .rv-thumb{
            position:relative !important;
            flex:0 0 auto !important;
            width:90px !important;  /* ← 필요하면 80~100으로 조절 */
            height:90px !important;
            border:1px solid #ddd !important;
            border-radius:8px !important;
            overflow:hidden !important;
            background:#f8f8f8 !important;
        }
        .rv-thumb img{
            width:100% !important;
            height:100% !important;
            object-fit:cover !important;
            display:block !important;
        }
        .rv-more{
            position:absolute !important;
            right:0; bottom:0;
            padding:2px 6px;
            background:rgba(0,0,0,.55);
            color:#fff;
            font-size:12px;
            border-top-left-radius:8px;
        }

        /* 라이트박스 */
        #rv-lightbox{
            position:fixed; inset:0;
            background:rgba(0,0,0,.84);
            display:none;
            align-items:center; justify-content:center;
            z-index:2000;
        }
        #rv-lightbox.show{ display:flex; }
        #rv-lightbox img{
            max-width:90vw; max-height:90vh;
            box-shadow:0 10px 40px rgba(0,0,0,.6);
            border-radius:10px;
        }
        #rv-lightbox .rv-close{
            position:absolute; top:16px; right:16px;
            width:36px; height:36px; border:none; border-radius:50%;
            background:rgba(255,255,255,.15);
            color:#fff; font-size:22px; cursor:pointer;
        }
        #rv-lightbox .rv-prev,
        #rv-lightbox .rv-next{
            position:absolute; top:50%; transform:translateY(-50%);
            background:rgba(255,255,255,.15);
            border:0; color:#fff; width:44px; height:60px;
            font-size:28px; border-radius:8px; cursor:pointer;
        }
        #rv-lightbox .rv-prev{ left:16px; }
        #rv-lightbox .rv-next{ right:16px; }
        #rv-lightbox .rv-counter{
            position:absolute; bottom:16px; left:50%;
            transform:translateX(-50%);
            color:#fff; background:rgba(0,0,0,.35);
            padding:6px 10px; border-radius:6px; font-size:12px;
        }
    </style>
    <meta charset="UTF-8">
    <title>Main Page</title>
    <link rel="stylesheet" href="<c:url value="../css/product-detail.css"/>">
</head>
<%--용준: 컨텍스트 경로 변수 아 아래에 이미 있네 ㅈㅅㅈㅅ--%>
<%--<c:set var="CTX" value="${pageContext.request.contextPath}" />--%>
<%-- 공통 헤더 파일을 현재 페이지에 포함시킵니다. --%>
<jsp:include page="../template/header.jsp"/>
<main id="pd" class="kream-like container" data-product-id="${pvo.pd_idx}" data-member-id="${sessionScope.mb_idx}">
    <section class="pd-top">
        <div class="pd-media">
            <c:choose>
                <c:when test="${empty pvo.pd_img_url}">
                    <c:url var="mainImgSrc" value="/img/placeholder-image.png"/>
                </c:when>
                <c:otherwise>
                    <c:url var="mainImgSrc" value="/product_img/${pvo.pd_img_url}"/>
                </c:otherwise>
            </c:choose>
            <div class="pd-media__main">
                <img id="pdMainImg" src="${mainImgSrc}" alt="${pvo.pd_name}"/>
            </div>

            <ul class="pd-media__thumbs" role="list">
                <!-- 썸네일이 한 장뿐이면 메인과 동일하게 노출 -->
                <li>
                    <button type="button" class="thumb is-active" data-src="${mainImgSrc}" aria-label="이미지 1">
                        <img src="${mainImgSrc}" alt="${pvo.pd_name} 썸네일"/>
                    </button>
                </li>
            </ul>
        </div>

        <aside class="pd-panel">
            <header class="pd-head">
                <h1 class="pd-title">
                    <c:if test="${not empty pvo.pd_brand_name}">
                        <span class="pd-brand"><c:out value="${pvo.pd_brand_name}"/></span>
                    </c:if>
                    <span class="pd-name"><c:out value="${pvo.pd_name}"/></span>
                </h1>
            </header>

            <div class="pd-price">
                <div class="now"><fmt:formatNumber value="${pvo.pd_price}" type="number"/>원</div>
            </div>

            <!-- 옵션 셀렉트 (KREAM 스타일: ‘옵션 선택’ 드롭다운) -->
            <div class="pd-optionbox">
                <label class="sr-only" for="sizeSelect">사이즈 선택</label>
                <select id="sizeSelect" class="pd-select">
                    <option value="" selected disabled>사이즈 선택</option>
                    <c:forEach var="sz" items="${sizeList}">
                        <option value="${sz}">${sz}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="pd-optionbox">
                <label class="sr-only" for="colorSelect">색상 선택</label>
                <select id="colorSelect" class="pd-select" disabled>
                    <option value="" selected disabled>색상 선택</option>
                </select>
            </div>


            <!-- 구매하기, 관심상품 버튼 영역 -->
            <div class="pd-cta">
                <%-- '구매하기' 버튼을 포함하는 폼. 제출 시 Controller로 데이터를 전송합니다. --%>
                <!-- 구매(바로구매) 폼 -->
                <form id="buyNowForm" method="post" action="${pageContext.request.contextPath}/Controller">
                    <input type="hidden" name="order_mode" value="DIRECT"/>
                    <input type="hidden" name="type" value="buyNow"/>
                    <input type="hidden" name="qty" id="buyQty" value="1"/>
                    <input type="hidden" name="pd_idx" value="${pvo.pd_idx}"/>
                    <input type="hidden" name="size" id="buySize"/>
                    <input type="hidden" name="color" id="buyColor"/>
                </form>

                <!-- 장바구니 담기 폼 -->
                <form id="addToCartForm" method="post" action="${pageContext.request.contextPath}/Controller">
                    <input type="hidden" name="type" value="addCart"/>
                    <input type="hidden" name="qty" id="cartQty" value="1"/>
                    <input type="hidden" name="pd_idx" value="${pvo.pd_idx}"/>
                    <input type="hidden" name="size" id="cartSize"/>
                    <input type="hidden" name="color" id="cartColor"/>
                </form>

                <div class="pd-cta__row">
                    <button type="button" class="btn btn-primary btn-buy" id="buyBtn" form="buyNowForm" disabled>구매하기
                    </button>
                    <button type="button" class="btn btn-secondary add-cart" id="addCart" form="addToCartForm" disabled>
                        장바구니에 담기
                    </button>
                    <button type="button" id="wishBtn" class="btn-like ${isWished ? 'active' : ''}" data-product-id="${pvo.pd_idx}" aria-label="찜하기">${isWished ? '♥' : '♡'}</button>
                </div>

            </div>

            <!-- 추가 혜택, 배송 정보, 판매자 정보 등을 담는 영역 -->
            <section class="pd-meta">
                <div class="block">
                    <h3>추가 혜택</h3>
                    <ul>
                        <li>구매적립 <strong>최대 3%</strong> 적립</li>
                        <li>거래 안전결제 <strong>세이프 확대</strong></li>
                        <li>크레딧/쿠폰 적용 시 추가 할인</li>
                    </ul>
                </div>

                <div class="block">
                    <h3>배송 정보</h3>
                    <ul>
                        <li>브랜드배송 <strong>3,000원</strong> (도서산간 별도)</li>
                        <li><strong>50,000</strong>원 이상 구매시 배송비 무료</li>
                        <li>주문 후 <strong>영업일 1~2일</strong> 내 출고</li>
                    </ul>
                </div>

                <%--        <div class="block seller">--%>
                <%--          <h3>판매자</h3>--%>
                <%--          <div class="seller-row">--%>
                <%--            &lt;%&ndash; 판매자 이름 표시. 브랜드가 있으면 브랜드명을, 없으면 '공식 스토어'를 표시 &ndash;%&gt;--%>
                <%--            <div class="seller-name"><c:out value="${pvo.pd_brand_name != null ? pvo.pd_brand_name : '공식 스토어'}"/></div>--%>
                <%--            &lt;%&ndash; 판매자의 다른 상품 수와 판매 지수 표시 &ndash;%&gt;--%>
                <%--              <div class="seller-meta">--%>
                <%--                누적 판매--%>
                <%--                <strong><fmt:formatNumber value="${empty totalSoldCount ? 0 : totalSoldCount}" type="number"/></strong>개 ·--%>
                <%--                <span id="optionStock" class="stock-indicator">--%>
                <%--                  <c:choose>--%>
                <%--                    <c:when test="${not empty param.size and not empty param.color}">--%>
                <%--                      옵션 재고 확인 중…--%>
                <%--                    </c:when>--%>
                <%--                    <c:otherwise>--%>
                <%--                      옵션을 선택하면 재고가 표시됩니다.--%>
                <%--                    </c:otherwise>--%>
                <%--                  </c:choose>--%>
                <%--                </span>--%>
                <%--              </div>--%>
                <%--          </div>--%>
                <%--        </div>--%>
            </section>
        </aside>
    </section>

    <!-- ===== 하단: 상품 상세, 리뷰, 추천상품 등을 보여주는 탭 영역 ===== -->
    <section class="pd-bottom">
        <%-- 탭 버튼들을 담는 컨테이너 --%>
        <div class="pd-tabs">
            <button type="button" class="tab is-active" data-tab="detail">상품 상세정보</button>
            <button type="button" class="tab" data-tab="review">리뷰</button>
            <button type="button" class="tab" data-tab="QnA">Q&A</button>
            <button type="button" class="tab" data-tab="policy">교환/반품</button>
            <button type="button" class="tab" data-tab="reco">추천상품</button>
        </div>

        <%-- 각 탭에 해당하는 콘텐츠 패널들을 담는 컨테이너 --%>
        <div class="pd-panels">
            <%-- '상품 상세정보' 탭의 콘텐츠. 기본적으로 활성화(is-active)되어 보여집니다. --%>
            <article id="panel-detail" class="panel is-active">
                <div class="desc">
                    <%-- 상품 설명 표시. escapeXml="false"는 HTML 태그를 그대로 렌더링하게 해줍니다. (DB에 저장된 데이터가 안전할 때만 사용) --%>
                    <c:out value="${empty pvo.pd_text ? '상세 설명 준비중입니다.' : pvo.pd_text}" escapeXml="false"/>
                </div>
            </article>

            <%-- '리뷰' 탭의 콘텐츠. 기본적으로는 숨겨져(hidden) 있습니다. --%>
            <article id="panel-review" class="panel" hidden>
                <h3>일반 리뷰 <fmt:formatNumber value="${fn:length(reviewList)}" type="number"/></h3>
                <!-- 리뷰 리스트 영역 -->
                <c:choose>
                    <c:when test="${empty reviewList}">
                        <p class="review-empty">아직 등록된 리뷰가 없습니다.</p>
                    </c:when>
                    <c:otherwise>
                        <ul class="review-list">
                            <c:forEach var="c" items="${reviewList}">
                                <li class="review-item">
                                    <c:if test="${c.cm_visible == 1}">
                                        <div class="comment-header"> <!-- New wrapper for meta and button -->
                                            <div class="review-meta">
                                            <span class="author"><c:out
                                                    value="${not empty c.authorName ? c.authorName : (not empty c.memberId ? c.memberId : c.m_id)}"/></span>
                                                <span class="date">
                    <c:out value="${c.cm_date}"/>
                  </span>
                                            </div>
                                            <c:if test="${c.rc_list != null}">
                                                <button type="button" class="toggle-replies-btn"
                                                        data-target="replies-${c.cm_idx}">답글 보기
                                                </button>
                                            </c:if>
                                        </div>
                                        <div class="review-body">

                                            <c:set var="imgVal" value="${fn:trim(c.cm_img_url)}" />
                                            <c:choose>
                                                <%--   다중일땐 json배열 문자열 처리--%>
                                                <c:when test="${not empty imgVal and fn:startsWith(imgVal, '[')}">
                                                    <div class="rv-gallery" data-imgjson="<c:out value='${imgVal}'/>"></div>
                                                </c:when>

                                                <%--  단일일땐 일반 문자열 처리--%>
                                                <c:when test="${not empty imgVal}">
                                                    <div class="rv-gallery" data-single="<c:out value='${imgVal}'/>"></div>
                                                </c:when>

                                                <%-- 이미지 없음--%>
                                                <c:otherwise>
<%--                                                    <div class="rv-noimg">이미지 없음</div>--%>
                                                </c:otherwise>
                                            </c:choose>
                                            <c:out value="${c.cm_content}"/>
                                        </div>
                                    </c:if>
                                    <c:if test="${c.cm_visible == 0}">
                                        <c:if test="${c.cm_member_idx!=sessionScope.mb_idx}">
                                            <div class="review-meta">
                                                <span class="author">익명</span>
                                                <span class="date"><c:out value="${c.cm_date}"/></span>
                                            </div>
                                            <div class="review-body">
                                                비공개 리뷰입니다
                                            </div>
                                        </c:if>
                                        <c:if test="${c.cm_member_idx==sessionScope.mb_idx}">
                                            <div class="comment-header"> <!-- New wrapper for meta and button -->
                                                <div class="review-meta">
                                            <span class="author"><c:out
                                                    value="${not empty c.authorName ? c.authorName : (not empty c.memberId ? c.memberId : c.m_id)}"/></span>
                                                    <span class="date">
                    <c:out value="${c.cm_date}"/>
                  </span>
                                                </div>
                                                <c:if test="${c.rc_list != null}">
                                                    <button type="button" class="toggle-replies-btn"
                                                            data-target="replies-${c.cm_idx}">답글 보기
                                                    </button>
                                                </c:if>
                                            </div>
                                            <div class="review-body">

                                                <c:set var="imgVal" value="${fn:trim(c.cm_img_url)}" />
                                                <c:choose>
                                                    <%--   다중일땐 json배열 문자열 처리--%>
                                                    <c:when test="${not empty imgVal and fn:startsWith(imgVal, '[')}">
                                                        <div class="rv-gallery" data-imgjson="<c:out value='${imgVal}'/>"></div>
                                                    </c:when>

                                                    <%--  단일일땐 일반 문자열 처리--%>
                                                    <c:when test="${not empty imgVal}">
                                                        <div class="rv-gallery" data-single="<c:out value='${imgVal}'/>"></div>
                                                    </c:when>

                                                    <%-- 이미지 없음--%>
                                                    <c:otherwise>
                                                        <div class="rv-noimg">이미지 없음</div>
                                                    </c:otherwise>
                                                </c:choose>
                                                <br/>
                                                <c:out value="${c.cm_content}"/>
                                            </div>
                                            <div class="replies-container" id="replies-${c.cm_idx}"
                                                 style="display: none;">
                                                <c:forEach var="rc" items="${c.rc_list}">
                                                    <div class="review-reply">
                                                        <div class="review-meta">
                                                            <span class="reply-author">관리자</span>
                                                            <!-- Assuming rc_ad_idx means admin reply -->
                                                            <span class="reply-date"><c:out
                                                                    value="${rc.rc_date}"/></span>
                                                        </div>
                                                        <div class="reply-content">
                                                            <c:out value="${rc.rc_comment}"/>
                                                        </div>
                                                    </div>
                                                </c:forEach>
                                            </div>
                                        </c:if>
                                    </c:if>
                                    <c:if test="${c.cm_visible == 1}">
                                        <div class="replies-container" id="replies-${c.cm_idx}" style="display: none;">
                                            <c:forEach var="rc" items="${c.rc_list}">
                                                <div class="review-reply">
                                                    <div class="review-meta">
                                                        <span class="reply-author">관리자</span>
                                                        <!-- Assuming rc_ad_idx means admin reply -->
                                                        <span class="reply-date"><c:out value="${rc.rc_date}"/></span>
                                                    </div>
                                                    <div class="reply-content">
                                                        <c:out value="${rc.rc_comment}"/>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:otherwise>
                </c:choose>
            </article>
            <%-- 'Q&A' 탭의 콘텐츠. 기본적으로는 숨겨져(hidden) 있습니다. --%>
            <article id="panel-QnA" class="panel" hidden>
                <div style="display: flex; align-items: center">
                <h3>Q&A <fmt:formatNumber value="${fn:length(qaList)}" type="number"/></h3>
                <button type="button" id="QnAWrite">Q&A작성</button>
                </div>
                <div id="qnaWriteForm" style="display: none; margin-top: 15px; padding: 15px; border: 1px solid #eee; border-radius: 12px;">
                    <form action="/Controller" method="post">
                        <input type="hidden" name="type" value="qnaWrite">
                        <input type="hidden" name="pd_idx" value="${pvo.pd_idx}">
                        <textarea name="cm_content" rows="5" style="resize: none; width: 100%; border: 1px solid #e7e7e7; border-radius: 12px; padding: 14px 12px;" placeholder="질문 내용을 입력해주세요."></textarea>
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 10px;">
                            <div>
                                <input type="checkbox" id="qnaPrivate" name="cm_visible" value="0">
                                <label for="qnaPrivate">비공개</label>
                            </div>
                            <div>
                                <button type="submit" class="btn btn-primary" style="margin-right: 5px;">보내기</button>
                                <button type="button" id="cancelQnA" class="btn btn-secondary">취소</button>
                            </div>
                        </div>
                    </form>
                </div>
                <!-- 리뷰 리스트 영역 -->
                <c:choose>
                    <c:when test="${empty qaList}">
                        <p class="review-empty">아직 등록된 Q&A가 없습니다.</p>
                    </c:when>
                    <c:otherwise>
                        <ul class="review-list">
                            <c:forEach var="c" items="${qaList}">
                                <li class="review-item">
                                    <c:if test="${c.cm_visible == 1}">
                                        <div class="comment-header"> <!-- New wrapper for meta and button -->
                                            <div class="review-meta">
                                            <span class="author"><c:out
                                                    value="${not empty c.authorName ? c.authorName : (not empty c.memberId ? c.memberId : c.m_id)}"/></span>
                                                <span class="date">
                                                    <c:out value="${c.cm_date}"/>
                                                </span>
                                            </div>
                                            <c:if test="${c.rc_list != null}">
                                                <button type="button" class="toggle-replies-btn"
                                                        data-target="replies-${c.cm_idx}">답변 보기
                                                </button>
                                            </c:if>
                                        </div>
                                        <div class="review-body">

                                            <c:set var="imgVal" value="${fn:trim(c.cm_img_url)}" />
                                            <c:choose>
                                                <%--   다중일땐 json배열 문자열 처리--%>
                                                <c:when test="${not empty imgVal and fn:startsWith(imgVal, '[')}">
                                                    <div class="rv-gallery" data-imgjson="<c:out value='${imgVal}'/>"></div>
                                                </c:when>

                                                <%--  단일일땐 일반 문자열 처리--%>
                                                <c:when test="${not empty imgVal}">
                                                    <div class="rv-gallery" data-single="<c:out value='${imgVal}'/>"></div>
                                                </c:when>

                                                <%-- 이미지 없음--%>
                                                <c:otherwise>
                                                    <div class="rv-noimg">이미지 없음</div>
                                                </c:otherwise>
                                            </c:choose>
                                            <br/>
                                            <c:out value="${c.cm_content}"/>
                                        </div>
                                    </c:if>
                                    <c:if test="${c.cm_visible == 0}">
                                        <c:if test="${c.cm_member_idx!=sessionScope.mb_idx}">
                                            <div class="review-meta">
                                                <span class="author">익명</span>
                                                <span class="date"><c:out value="${c.cm_date}"/></span>
                                            </div>
                                            <div class="review-body">
                                                비공개 질문입니다
                                            </div>
                                        </c:if>
                                        <c:if test="${c.cm_member_idx==sessionScope.mb_idx}">
                                            <div class="comment-header"> <!-- New wrapper for meta and button -->
                                                <div class="review-meta">
                                            <span class="author"><c:out
                                                    value="${not empty c.authorName ? c.authorName : (not empty c.memberId ? c.memberId : c.m_id)}"/></span>
                                                    <span class="date">
                                                        <c:out value="${c.cm_date}"/>
                                                    </span>
                                                </div>
                                                <c:if test="${c.rc_list != null}">
                                                    <button type="button" class="toggle-replies-btn"
                                                            data-target="replies-${c.cm_idx}">답변 보기
                                                    </button>
                                                </c:if>
                                            </div>
                                            <div class="review-body">

                                                <c:set var="imgVal" value="${fn:trim(c.cm_img_url)}" />
                                                <c:choose>
                                                    <%--   다중일땐 json배열 문자열 처리--%>
                                                    <c:when test="${not empty imgVal and fn:startsWith(imgVal, '[')}">
                                                        <div class="rv-gallery" data-imgjson="<c:out value='${imgVal}'/>"></div>
                                                    </c:when>

                                                    <%--  단일일땐 일반 문자열 처리--%>
                                                    <c:when test="${not empty imgVal}">
                                                        <div class="rv-gallery" data-single="<c:out value='${imgVal}'/>"></div>
                                                    </c:when>

                                                    <%-- 이미지 없음--%>
                                                    <c:otherwise>
                                                        <div class="rv-noimg">이미지 없음</div>
                                                    </c:otherwise>
                                                </c:choose>
                                                <br/>
                                                <c:out value="${c.cm_content}"/>
                                            </div>
                                            <div class="replies-container" id="replies-${c.cm_idx}"
                                                 style="display: none;">
                                                <c:forEach var="rc" items="${c.rc_list}">
                                                    <div class="review-reply">
                                                        <div class="review-meta">
                                                            <span class="reply-author">관리자</span>
                                                            <!-- Assuming rc_ad_idx means admin reply -->
                                                            <span class="reply-date"><c:out
                                                                    value="${rc.rc_date}"/></span>
                                                        </div>
                                                        <div class="reply-content">
                                                            <c:out value="${rc.rc_comment}"/>
                                                        </div>
                                                    </div>
                                                </c:forEach>
                                            </div>
                                        </c:if>
                                    </c:if>
                                    <c:if test="${c.cm_visible == 1}">
                                        <div class="replies-container" id="replies-${c.cm_idx}" style="display: none;">
                                            <c:forEach var="rc" items="${c.rc_list}">
                                                <div class="review-reply">
                                                    <div class="review-meta">
                                                        <span class="reply-author">관리자</span>
                                                        <!-- Assuming rc_ad_idx means admin reply -->
                                                        <span class="reply-date"><c:out value="${rc.rc_date}"/></span>
                                                    </div>
                                                    <div class="reply-content">
                                                        <c:out value="${rc.rc_comment}"/>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:otherwise>
                </c:choose>
            </article>

            <%-- '교환/반품' 탭의 콘텐츠. --%>
            <article id="panel-policy" class="panel" hidden>
                <ul class="policy">
                    <li>수령 후 7일 이내 교환/반품 가능</li>
                    <li>단순 변심 왕복배송비 5,000원</li>
                    <li>사용 흔적/훼손 시 불가</li>
                </ul>
            </article>

            <%-- '추천상품' 탭의 콘텐츠. --%>
            <article id="panel-reco" class="panel" hidden>
                <div class="reco-grid">
                    <p>추천 상품이 준비중입니다.</p>
                </div>
            </article>
        </div>
    </section>
</main>
<%-- 공통 푸터 파일을 현재 페이지에 포함시킵니다. --%>
<jsp:include page="../template/footer.jsp"/>



<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="<c:url value='/js/ProductDetail.js'/>"></script>
<script>
    
    $(function () {
        /** ******************************************************************
         * ProductDetail.jsp 전용 스크립트
         * - 옵션(사이즈/색상) 선택 상태를 두 개의 폼(hidden)에 동기화
         * - 장바구니 담기: JSON 기반 AJAX로 서버(AddCartAction) 호출
         * - 바로구매: 일반 form POST 제출(컨트롤러에서 buyNow 흐름 처리)
         ******************************************************************* */
            // 0) 컨텍스트 루트 (예: "/ShoppingMall")
            //    JSP의 pageContext를 통해 런타임 컨텍스트 경로를 얻어 서버 요청 URL을 안정적으로 구성
        const ctx = '${pageContext.request.contextPath}';

        // 1) 자주 쓰는 DOM 요소 캐싱 (매번 선택하지 않도록 성능/가독성 향상)
        const $buyForm = $('#buyNowForm');     // 바로구매 폼
        const $buyBtn = $('#buyBtn');         // 바로구매 버튼
        const $cartForm = $('#addToCartForm');  // 장바구니 폼(액션은 사용하지 않고 hidden만 재활용)
        const $addBtn = $('#addCart');        // 장바구니 담기 버튼

        const $sizeSel = $('#sizeSelect');     // 옵션: 사이즈
        const $colorSel = $('#colorSelect');    // 옵션: 색상

        // 두 폼이 공유할 hidden 필드들 (옵션/수량 동기화 대상)
        const $buySize = $('#buySize');
        const $buyColor = $('#buyColor');
        const $cartSize = $('#cartSize');
        const $cartColor = $('#cartColor');
        const $cartQty = $('#cartQty');       // 현재 수량(기본 1)

        // 2) 옵션 동기화 함수
        // - 셀렉트에서 선택된 값을 두 폼의 hidden들에 복사
        // - 두 옵션(사이즈/색상)이 모두 선택되면 버튼 활성화
        function syncOption() {
            const size = $sizeSel.val() || '';
            const color = $colorSel.val() || '';

            // 바로구매 폼 hidden
            $buySize.val(size);
            $buyColor.val(color);

            // 장바구니 폼 hidden
            $cartSize.val(size);
            $cartColor.val(color);

            // 두 옵션이 모두 선택된 경우에만 CTA 버튼 활성화
            const ready = !!(size && color);
            $buyBtn.prop('disabled', !ready);
            $addBtn.prop('disabled', !ready);
        }

        // 옵션 변경 시마다 동기화
        $sizeSel.on('change', syncOption);
        $colorSel.on('change', syncOption);
        // 초기 1회 동기화(페이지 로드 직후 기본 상태 반영)
        syncOption();

        // 3) [장바구니 담기] 클릭 핸들러
        // - AJAX(JSON)로 /Controller?type=addCart 호출
        // - 서버는 JSON으로만 응답(redirect/HTML 금지), {success:Boolean, message?:String, cartCount?:Number}
        $addBtn.on('click', function () {
            // 이미 비활성화 상태거나, 처리중(data-busy="1")이면 중복 호출 방지
            if ($addBtn.prop('disabled') || $addBtn.data('busy') === '1') return;

            // 옵션이 완전한지 재확인 (사용자 경험 보호)
            const size = $sizeSel.val();
            const color = $colorSel.val();
            if (!size || !color) {
                alert('사이즈와 색상을 모두 선택하세요.');
                return;
            }

            // 서버에 보낼 JSON 페이로드 (폼에서 안전하게 값 수집)
            const payload = {
                type  : 'addCart', // 컨트롤러 라우팅을 위해 명시(서버에서 참고만)
                pd_idx: String($cartForm.find('[name="pd_idx"]').val() || ''), // 상품 PK
                qty   : Number($cartQty.val() || 1), // 수량
                size  : String(size),  // 사이즈
                color : String(color) // 색상
            };

            // 중복 클릭 방지: 버튼 잠금 + busy 플래그
            $addBtn.prop('disabled', true).data('busy', '1');

            // JSON POST
            fetch(ctx + '/Controller?type=addCart', {
                method     : 'POST',
                headers    : {'Content-Type': 'application/json; charset=UTF-8'},
                body       : JSON.stringify(payload),
                credentials: 'include' // 세션 쿠키 포함
            })
                .then(async (res) => {
                    // 서버 응답을 항상 JSON으로 가정하고 파싱(HTML이 오면 예외로 처리)
                    const text = await res.text();
                    let data;
                    try {
                        data = JSON.parse(text);
                    } catch (e) {
                        console.error('[addCart] JSON 파싱 실패:', text);
                        throw new Error('서버 응답 형식이 올바르지 않습니다.');
                    }

                    // HTTP 상태코드 또는 비즈니스 실패 처리
                    if (!res.ok || !data.success) {
                        throw new Error(data.message || '장바구니 담기에 실패했습니다.');
                    }

                    // 성공 처리: 간단 알림 + (선택) 헤더 카트 카운트 갱신
                    alert('장바구니에 담겼습니다.');
                    // 예: $('#cartCount').text(data.cartCount);
                })
                .catch((err) => {
                    // 네트워크/서버/비즈니스 에러 공통 처리
                    console.error('addCart ajax error', err);
                    alert(err.message || '서버 통신 중 오류가 발생했습니다.');
                })
                .finally(() => {
                    // 언제나 버튼을 원상복구하여 재시도 가능하게
                    $addBtn.prop('disabled', false).data('busy', '0');
                });
        });

        // 4) [바로구매] 클릭 핸들러
        // - 일반 form POST 제출 방식 (컨트롤러에서 buyNow 액션 처리)
        $buyBtn.on('click', function () {
            if ($buyBtn.prop('disabled')) return; // 옵션 미선택 등

            // 전송 직전에도 hidden에 최신 옵션값을 보장
            $buySize.val($sizeSel.val() || '');
            $buyColor.val($colorSel.val() || '');

            // 네이티브 submit 호출 (jQuery .submit() 말고 prototype 직접 호출: 이벤트 루프 불필요)
            HTMLFormElement.prototype.submit.call($buyForm.get(0));
        });

        $('#QnAWrite').on('click', function() {
            $('#qnaWriteForm').slideToggle();
        });

        $('#cancelQnA').on('click', function() {
            $('#qnaWriteForm').slideUp();
        });
    });

    (function(){
        // 이미 페이지에 ctx존재함 그 변수로 쓸려고 삼항연산자로 유효성 검사함
        var CTX = (typeof ctx !== 'undefined' && ctx) ? ctx : '${pageContext.request.contextPath}';

        //url보정함수임 절대경로면 그대로 사용할거고 상대경로면 CTX붙여줌
        //지금은 절대경로 상태지만 만약을 위한 상태
        function fixUrl(u){
            if(!u) return '';
            if(/^https?:\/\//i.test(u)) return u;
            return (u.charAt(0)==='/' ? CTX + u : CTX + '/' + u);
        }

        //용준 : 라이트 박스 슬라이드 도전!!!!!!!!!!!!!

        // 라이트박스 생성(이미지 클릭할때 보여줄 화면)
        var lb = document.getElementById('rv-lightbox');

        //먼저 현재 갤러리의 전체 이미지의 URL을 배열로 만들고
        //지금 보고 있는 이미지의 인덱스를 받아옴
        var state ={
            urls:[],
            index :0
        };
        if(!lb){
            lb = document.createElement('div');
            lb.id = 'rv-lightbox';


            var img = document.createElement('img'); //큰 이미지거
            //이건 닫기버튼
            var btnClose = document.createElement('button');
            btnClose.type = 'button';
            btnClose.className = 'rv-close';
            btnClose.textContent = '×';

            //먼저 슬라이드 이전 과 다음버튼 부터 만듬
            //이전 버튼 < 이형태
            var btnPrev = document.createElement('button');
            btnPrev.type = 'button';
            btnPrev.className = 'rv-prev';
            btnPrev.textContent = '‹';

            //이건 다음 버튼 > 이형태
            var btnNext = document.createElement('button');
            btnNext.type = 'button';
            btnNext.className = 'rv-next';
            btnNext.textContent = '›';

            //보여줄 카운트 표시 몇번째 사진인지
            var counter = document.createElement('div');
            counter.className = 'rv-counter';


            //한번만 열림
            lb.appendChild(img);
            lb.appendChild(btnClose);
            lb.appendChild(btnPrev);
            lb.appendChild(btnNext);
            lb.appendChild(counter);
            document.body.appendChild(lb);

            function close(){ lb.classList.remove('show'); }

            function show(index){
                if(!state.urls.length)
                    return;
                // 끝으로 가면 순환하게하는 처리
                if(index < 0) index = state.urls.length - 1;
                if(index >= state.urls.length) index = 0;
                state.index = index;

                img.src = fixUrl(state.urls[state.index]);
                counter.textContent = (state.index + 1) + ' / ' + state.urls.length;
            }
            //이전및 다음 함수
            function next(){ show(state.index + 1); }
            function prev(){ show(state.index - 1); }

            // 외부에서 쓸 수 있게 바인딩
            lb._rv = { close, show, next, prev };

            // 이벤트 바인딩
            btnClose.addEventListener('click', close);
            btnNext.addEventListener('click', next);
            btnPrev.addEventListener('click', prev);

            lb.addEventListener('click', function(e){
                // 배경 클릭 시 닫기
                if(e.target === lb) close();
            });

            document.addEventListener('keydown', function(e){
                if(!lb.classList.contains('show')) return;
                if(e.key === 'Escape') lb._rv.close();
                if(e.key === 'ArrowRight') lb._rv.next();
                if(e.key === 'ArrowLeft') lb._rv.prev();
            });
        }
        //라이트박스 오픈 함수임 + 슬라이드 기능까지
        function openLightbox(urls, startIndex){
            state.urls = (urls || []).map(fixUrl);
            state.index = Math.max(0, Math.min(startIndex|0, state.urls.length-1));
            lb.classList.add('show');
            lb._rv.show(state.index);
        }

        // 갤러리 렌더링 함수인데 최대 보여줄건 3이고
        function renderGallery(el){
            var json = el.getAttribute('data-imgjson');//다중이미지 파일은 json배열로 처리
            var single = el.getAttribute('data-single');//단일 이미지는 그냥 문자열 처리
            var urls = [];

            //json파싱이고
            if(json){
                // json이스케이프 방어
                json = json.replace(/&quot;/g, '"').replace(/&#39;/g, "'");
                try{
                    var arr = JSON.parse(json);
                    if(Array.isArray(arr)){
                        for(var i=0;i<arr.length;i++){
                            var s = arr[i];
                            if(typeof s==='string' && s.trim()) urls.push(s.trim());
                        }
                    }
                }catch(_){}
            }else if(single){//이경우는 단일이미지일때
                urls = [single];
            }

            el._rvUrls =urls.slice();// 이갤러 전체 url저장

            el.innerHTML = ''; //비워주기 초기화역할
            if(urls.length===0){
                el.textContent='이미지 없음';
                el.classList.add('rv-noimg');
                return; }

            var MAX_SHOW = 3; // 3개만 보이게 함 그 이상은 + 처리할건데 되려나
            var showCnt = Math.min(urls.length, MAX_SHOW);

            //이게 썸네일 보여주는거
            for(var i=0;i<showCnt;i++){
                var box = document.createElement('div');
                box.className = 'rv-thumb';
                box.setAttribute('data-url', urls[i]);
                box.setAttribute('data-index',i);//시작 즉 누른 인덱스

                var img = new Image();
                img.loading = 'lazy'; //이미지 로딩 레이지 함수
                img.src = fixUrl(urls[i]);
                img.alt = 'review image ' + (i+1);

                box.appendChild(img);
                el.appendChild(box);
            }

            //이쪽부분이 3개까지 나오고 거기에 +1,+2이런식으로 보여주게 함
            var rest = urls.length - showCnt;
            if(rest>0){
                var plus = document.createElement('div');
                plus.className = 'rv-thumb';
                plus.setAttribute('data-url', urls[showCnt] || urls[urls.length-1]);
                plus.setAttribute('data-index',showCnt);//4번째 즉 + 버튼을 눌러서 시작일때

                var ph = new Image();
                ph.loading = 'lazy';
                ph.src = fixUrl(urls[showCnt] || urls[urls.length-1]);

                var more = document.createElement('div');
                more.className = 'rv-more';
                more.textContent = '+' + rest; //+N 표시임

                plus.appendChild(ph);
                plus.appendChild(more);
                el.appendChild(plus);
            }
        }

        //  썸네일( rv tumb임) 클릭하면 라이트박스열림
        document.addEventListener('click', function(e){
            var t = e.target;
            var cell = t.classList.contains('rv-thumb') ? t : t.closest('.rv-thumb');
            if(!cell) return;

            var gallery = cell.closest('.rv-gallery');
            if(!gallery || !gallery._rvUrls || !gallery._rvUrls.length) return;

            var startIndex = parseInt(cell.getAttribute('data-index') || '0', 10);
            openLightbox(gallery._rvUrls, startIndex);
        });

        //페이지 로드하고 모든 갤러리 렌더링
        document.addEventListener('DOMContentLoaded', function(){
            var list = document.querySelectorAll('.rv-gallery');
            for(var i=0;i<list.length;i++) renderGallery(list[i]);
        });
    })();
</script>
