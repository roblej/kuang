<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="search-modal-container">
    <div class="search_container">
        <div class="search_wrap">
            <div class="search_area">
                <input class="input_search" type="text" placeholder="브랜드, 상품, 프로필, 태그 등" title="검색창">
                <button class="btn_search_delete" style="display: none;">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                        <circle cx="12" cy="12" r="10" fill="#F4F4F4"></circle>
                        <path fill="#222" fill-opacity=".8" fill-rule="evenodd" d="m10.94 12-3.47 3.47 1.06 1.06L12 13.06l3.47 3.47 1.06-1.06L13.06 12l3.47-3.47-1.06-1.06L12 10.94 8.53 7.47 7.47 8.53 10.94 12z" clip-rule="evenodd"></path>
                    </svg>
                </button>
            </div>
            <button class="btn_close">취소</button>
        </div>
    </div>
    <div class="search_content_wrap">
        <c:if test="${not empty recentSearches}">
            <div class="recent_area">
                <div class="layer_search_item recent_keywords">
                    <div class="layer_search_title_wrap">
                        <span class="title">최근 검색어</span>
                        <div class="title_sub_text"><a href="/search.do?action=clear_recent">지우기</a></div>
                    </div>
                    <div class="layer_search_item_content_wrap">
                        <div class="recent_box">
                            <div class="search_list">
                                <c:forEach var="recent" items="${recentSearches}">
                                    <c:url var="searchUrl" value="../Controller">
                                        <c:param name="type" value="searchProduct"/>
                                        <c:param name="query" value="${recent.rs_content}"/>
                                    </c:url>
                                    <a href="${searchUrl}" class="search_item"><span>${recent.rs_content}</span></a>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>
        <c:if test="${not empty popularSearches}">
            <div class="search_card_items">
                <div class="layer_search_item ranking">
                    <div class="layer_search_title_wrap">
                        <span class="title">인기 검색어</span>
                        <span class="title_sub_text">${requestScope.now}</span>
                    </div>
                    <div class="layer_search_item_content_wrap">
                        <ol class="search_card_ranking">
                            <c:forEach var="popular" items="${popularSearches}" varStatus="status">
                                <li class="search_card_ranking_item">
                                    <span class="ranking_idx">${status.count}</span>
                                    <c:url var="searchUrl" value="../Controller">
                                        <c:param name="type" value="searchProduct"/>
                                        <c:param name="query" value="${popular.keyword}"/>
                                    </c:url>
                                    <a href="${searchUrl}"><span class="ranking_title">${popular.keyword}</span></a>
                                </li>
                            </c:forEach>
                        </ol>
                    </div>
                </div>
            </div>
        </c:if>
    </div>
</div>