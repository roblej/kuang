<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>관리자 템플릿</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin_dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/member_manage.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin_coupon_policy.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/noticeboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/faq.css">
    <style>
        a { text-decoration: none; /* 밑줄 제거 */ }
        /* 전체 네비 박스 */
        /* 사이드바 전체 */
        .side-nav {
            width: 240px;                     /* 넓이를 키움 */
            background-color: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            padding: 18px 0;                  /* 위아래 여백 넉넉히 */
            margin-top: 33px;                 /* 화면에서 좀 더 아래로 */
            font-family: 'Noto Sans KR', sans-serif;
            position: relative;
        }

        /* 리스트 */
        .side-nav ul {
            list-style: none;
            margin: 0;
            padding: 0;
        }

        /* 항목 */
        .side-nav li {
            margin: 4px 0;                   /* 항목 간 간격 */
        }

        /* 링크 */
        .side-nav li a {
            display: block;
            padding: 8px 20px;               /* 높이 */
            color: #333;
            font-size: 17px;                  /* 글씨 키움 */
            font-weight: 600;
            border-radius: 8px;
            transition: all 0.25s ease; /*바로 안바뀌고 0.25초 간격으로 호버 변경 */
        }

    </style>
</head>
<body>

<div class="admin-header"><a href="
${pageContext.request.contextPath}/Controller?type=adminhome">  관리자 대시보드</a></div>

<div class="dashboard-container">

    <!--좌측 메뉴를 그대로 가져가기 위해 템플릿으로 만들어버림 -->
    <nav class="side-nav">
        <ul>
            <li><a href="${pageContext.request.contextPath}/Controller?type=membermanage">회원 관리</a></li>
            <li><a href="${pageContext.request.contextPath}/Controller?type=Adminmanage">관리자,판매자 관리</a></li>
            <li><a href="${pageContext.request.contextPath}/Controller?type=couponmanage">쿠폰 관리</a></li>
            <li><a href="${pageContext.request.contextPath}/Controller?type=deletedmembermanage">정지 및 탈퇴 회원관리</a></li>
            <%--공지사항 카테고리=0값 같이 전송--%>
            <li><a href="${pageContext.request.contextPath}/Controller?type=noticemanage">공지사항</a>
                <input type="hidden" name="bd_category" value="0" />
            </li>
            <li><a href="${pageContext.request.contextPath}/Controller?type=faqmanage">FAQ/정책 관리</a></li>
            <li><a href="${pageContext.request.contextPath}/Controller?type=onetomanage">1대1 문의</a></li>
        </ul>
    </nav>

    <!-- 메인 콘텐츠 부분만 페이지마다 바뀜 이거있어야함 -->
    <section class="main-dashboard">
        <jsp:include page="${contentPage}" />
    </section>
</div>
</body>
</html>
