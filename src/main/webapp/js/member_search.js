$(function () {
    $('#searchForm').on('submit', function (e) {
        const keyword = $(this).find('input[name="searchKeyword"]').val().trim();
        if (keyword === '') {
            alert('검색어를 입력하세요');
            e.preventDefault();
        }
    });
});
