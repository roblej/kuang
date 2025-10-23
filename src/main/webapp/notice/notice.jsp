
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>공지사항</title>
    <link rel="stylesheet" href="../css/notice.css">
    <style>
        .cls_paging {
            text-align: center;
        }

        .cls_paging .paging {
            list-style: none;
            padding: 0;
            display: inline-block;
        }

        .cls_paging .paging li {
            float: left;
            margin: 0 5px;
        }

        .cls_paging .paging li a {
            text-decoration: none;
            color: #333;
            padding: 5px 10px;
            border: 1px solid #ddd;
        }

        .cls_paging .paging li.now a {
            color: #fff;
            background-color: #337ab7;
            border: 1px solid #337ab7;
        }
    </style>
</head>
<body>
    <jsp:include page="../template/header.jsp"/>

    <div class="notice-container">
        <h1>공지사항</h1>
        <div class="tabs">
            <button class="tab-item active" data-tab="notices">공지</button>
            <button class="tab-item" data-tab="events">이벤트</button>
        </div>

        <div id="notices" class="tab-content active"></div>

        <div id="events" class="tab-content"></div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script>
        function openTab(evt, tabName) {
            $('.tab-content').hide();
            $('.tab-item').removeClass('active');
            $('#' + tabName).show();
            $(evt.currentTarget).addClass('active');
            loadTab(tabName, 1);
        }

        function loadTab(tabName, page) {
            $.ajax({
                url: 'Controller?type=notice&tab=' + tabName + '&cPage=' + page,
                type: 'GET',
                success: function(response) {
                    console.log(response)
                    $('#' + tabName).html(response);
                },
                error: function(xhr, status, error) {
                    console.error("AJAX Error: ", status, error, xhr.responseText);
                    // alert('콘텐츠를 불러오는 중 오류가 발생했습니다. 콘솔을 확인해주세요.');
                }
            });
        }

        $(document).ready(function() {
            // Event delegation for accordion
            $('.notice-container').on('click', '.accordion-header', function() {
                const content = $(this).next('.accordion-content');
                $(this).closest('.tab-content').find('.accordion-content').not(content).slideUp();
                content.slideToggle();
            });

            // pagination link click event
            $('.notice-container').on('click', '.cls_paging a', function(e) {
                e.preventDefault();
                const tabName = $(this).closest('.tab-content').attr('id');
                const href = $(this).attr('href');
                const page = href.split('cPage=')[1];
                loadTab(tabName, page);
            });

            // Initial tab load
            loadTab('notices', 1);

            // Tab click event
            $('.tab-item').on('click', function(e) {
                openTab(e, $(this).data('tab'));
            });
        });
    </script>
</body>
</html>
