;(function($) {
    $(function() {

        //이거때문에 자꾸 검색후 페이지 이동시 1페이지로 이동해버림
        // $('#btnAll').on('click', function () {
        //     // 검색폼 리셋
        //     $('#searchForm')[0].reset();
        //     // 동기 이동: 초기 목록 1페이지
        //     location.href = contextPath + '/Controller?type=couponmanage&page=1';
        // });

        // 실제 검색 요청 URL: Controller + type
        const AJAX_SEARCH_URL = contextPath + '/Controller?type=couponpolicysearch';

        // 검색 상태 전역 플래그/데이터
        //전역 탐색 정규 표현식 (/g)이거
        window.__couponSearchActive = false;
        window.__couponLastForm = '';

        // form 제출 막고 searchCoupons 실행 (Enter 포함)
        $('#searchForm').on('submit', function(e) {
            e.preventDefault();
            searchCoupons(1); // 첫 페이지부터 검색
        });

        // Enter 키 눌렀을 때에도 검색 실행
        $('#searchForm input').on('keydown', function(e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                searchCoupons(1);
            }
        });

        // 기본 페이징 링크 가로채기
        //지금 상태가 페이징이 기본폼에도 있어서 자꾸 그걸로 먹는건데
        //이걸로 그걸 가져와버림
        $(document).on('click', '.pagination a', function(e) {
            if (window.__couponSearchActive) {
                e.preventDefault();
                //attr 엘리먼트의 속성값을 가져오는 함수 이걸로 변경도 가능하게 만들어버림
                const href = $(this).attr('href') || '';
                const m = href.match(/[?&]page=(\d+)/);
                const page = m ? parseInt(m[1], 10) : 1;
                searchCoupons(page);
            }
        });

        // 검색했을때 페이징 버튼도 이렇게 처리해버리면 이제 값 서치 데이타 타입이 바뀔 일이 없음
        $(document).on('click', '.pagination button[data-page]', function() {
            const page = parseInt($(this).data('page'), 10) || 1;
            searchCoupons(page);
        });


        // 전역 함수로 노출 페이징에서 onclick으로도 호출 가능
        window.searchCoupons = function(page = 1) {

            //직렬화 시키고 상수로 바꿔서 사용 아래에서 사용 더 편하게 하기 위함
            const formQS = $('#searchForm').serialize();
            const formData = formQS  + '&page=' + page

            $.ajax({
                url: AJAX_SEARCH_URL,
                type: 'POST',
                data: formData,
                dataType: 'html',
                success: function(html) {
                    const $frag = $(html);

                    // 행 교체
                    const $rows = $frag.filter('#coupon-rows').length ? $frag.filter('#coupon-rows') : $frag.find('#coupon-rows');
                    if ($rows.length) {
                        $('.coupon-table tbody').replaceWith($rows);
                    }

                    // 페이징 교체 이건 검색했을때만 사용되는거
                    const $paging = $frag.filter('#coupon-search-paging').length ? $frag.filter('#coupon-search-paging') : $frag.find('#coupon-search-paging');
                    if ($paging.length) {
                        $('.pagination-wrapper').replaceWith($paging);
                    }

                    // 검색 모드 활성화 + 마지막 검색값 보관
                    window.__couponSearchActive = true;
                    window.__couponLastForm = formQS;

                    // URL 갱신 (새로고침/뒤로가기도 검색 상태 유지)
                    //이거 gpt가 이렇게하면 왔다갔다해도 검색값 유지 된다고 함
                    const url = new URL(location.href);
                    url.searchParams.set('s', '1'); // 검색 플래그
                    // searchType, searchKeyword, page 반영
                    const sp = new URLSearchParams(formQS);
                    url.searchParams.set('searchType', sp.get('searchType') || '');
                    url.searchParams.set('searchKeyword', sp.get('searchKeyword') || '');
                    url.searchParams.set('page', String(page));
                    history.replaceState(null, '', url.toString());
                },
                error: function(xhr, status, err) {
                    console.error('검색 실패:', status, err);
                    alert('검색 중 오류가 발생했습니다.');
                }
            });
        };

        // 페이지가 s=1로 열렸다면 자동으로 검색복원
        //  새로고침이랑, 돌아가기 등 여러 행동을 해도 검색모드 유지됨
        (function restoreSearchIfNeeded() {
            const url = new URL(location.href);
            if (url.searchParams.get('s') === '1') {
                const st = url.searchParams.get('searchType') || '';
                const sk = url.searchParams.get('searchKeyword') || '';
                const p  = parseInt(url.searchParams.get('page') || '1', 10);

                if (st && sk) {
                    // 폼에 채워두고 트리거
                    $('#searchForm [name="searchType"]').val(st);
                    $('#searchForm [name="searchKeyword"]').val(sk);
                    searchCoupons(isNaN(p) ? 1 : p);
                }
            }
        })();
        // 전체보기 버튼
        $('#btnAll').on('click', function () {
            $('#searchForm')[0].reset();
            window.__couponSearchActive = false;
            window.__couponLastForm = '';
            location.href = contextPath + '/Controller?type=couponmanage&page=1';
        });

        // 검색 모드에서 goto-form submit → AJAX 검색으로
        //이게 맞는지 모르겠다
        //이제 내코드가 아니야
        $(document).on('submit', '.goto-form', function(e) {
            if (window.__couponSearchActive) {
                e.preventDefault();

                // 입력값 읽기 + 범위 보정
                const $form = $(this);
                const $input = $form.find('input[name="page"]');
                let target = parseInt($input.val(), 10) || 1;

                // 검색 모드 페이징 래퍼에 pageCount 담아놨음
                const $wrap = $form.closest('.pagination-wrapper');
                const max = parseInt($wrap.data('pagecount'), 10) || null;

                if (target < 1) target = 1;
                if (max && target > max) target = max;

                // AJAX 검색 호출
                searchCoupons(target);
            }
            // 검색 모드가 아니면(일반 목록 화면) 동기 submit 그대로 진행
        });

        // 검색 모드에서 goto input Enter도 AJAX로
        $(document).on('keydown', '.goto-form input[name="page"]', function(e) {
            if (window.__couponSearchActive && e.key === 'Enter') {
                e.preventDefault();

                const $input = $(this);
                let target = parseInt($input.val(), 10) || 1;

                const $wrap = $input.closest('.pagination-wrapper');
                const max = parseInt($wrap.data('pagecount'), 10) || null;

                if (target < 1) target = 1;
                if (max && target > max) target = max;

                searchCoupons(target);
            }
        });


    });
})(jQuery);


