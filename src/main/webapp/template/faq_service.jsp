<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>자주 묻는 질문</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/faqservice.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
</head>
<body>
<jsp:include page="/template/header.jsp" />

<div class="faq-container">
    <header>
        <div class="header-top">
            <i class="fas fa-chevron-left back-icon" onclick="history.back()"></i>
            <h1>자주 묻는 질문</h1>
        </div>

        <!-- 🔥 검색 박스 제거됨 -->

        <nav class="faq-nav">
            <ul>
                <li class="active">전체</li>
                <c:forEach var="bd_faq" items="${faqCategories}">
                    <li>${bd_faq}</li>
                </c:forEach>
            </ul>
        </nav>
    </header>

    <main>
        <c:forEach var="faqItems" items="${f_list}">
            <div class="faq-item">
                <div class="question">
                    <span class="category">${faqItems.bd_faq}</span>
                    <span>${faqItems.bd_subject}</span>
                    <i class="arrow"></i>
                </div>
                <div class="answer">
                    <p>${faqItems.bd_content}</p>
                </div>
            </div>
        </c:forEach>
    </main>

    <footer>
        <c:choose>
            <c:when test="${not empty sessionScope.mb_id}">
                <button class="inquiry-button"
                        onclick="location.href='${pageContext.request.contextPath}/Controller?type=goOneToOne'">
                    1:1 문의하기
                </button>
            </c:when>
            <c:otherwise>
                <button class="inquiry-button"
                        onclick="location.href='${pageContext.request.contextPath}/Controller?type=loginpage'">
                    1:1 문의하기
                </button>
            </c:otherwise>
        </c:choose>
    </footer>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        const faqNav = document.querySelector('.faq-nav ul');
        const mainContent = document.querySelector('main');

        function setupFaq() {
            const faqItems = mainContent.querySelectorAll('.faq-item');
            faqItems.forEach(item => {
                const question = item.querySelector('.question');
                if (!question.dataset.listenerAttached) {
                    question.addEventListener('click', () => {
                        item.classList.toggle('active');
                    });
                    question.dataset.listenerAttached = 'true';
                }
            });
        }

        // 초기 로드
        setupFaq();

        // 카테고리 탭 클릭 시 서버에서 해당 카테고리만 다시 로드
        faqNav.addEventListener('click', function (event) {
            const clickedLi = event.target.closest('li');
            if (!clickedLi) return;

            faqNav.querySelectorAll('li').forEach(li => li.classList.remove('active'));
            clickedLi.classList.add('active');

            const selectedCategory = clickedLi.textContent.trim();
            let url = '${pageContext.request.contextPath}/Controller?type=faqlist';
            if (selectedCategory !== '전체') {
                url += '&bd_faq=' + encodeURIComponent(selectedCategory);
            }

            fetch(url)
                .then(res => res.text())
                .then(html => {
                    const parser = new DOMParser();
                    const doc = parser.parseFromString(html, 'text/html');
                    const newMain = doc.querySelector('main');
                    if (newMain) {
                        mainContent.innerHTML = newMain.innerHTML;
                        setupFaq();
                    }
                })
                .catch(err => console.error('FAQ 로드 오류:', err));
        });
    });
</script>
</body>
</html>
