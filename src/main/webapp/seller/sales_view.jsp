<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <title>매출 관리</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js" integrity="sha256-/JqT3SQfawRcv/BIHPThkBvs0OEvtFFmqPF/lYI/Cxo=" crossorigin="anonymous"></script>
    <link rel="stylesheet" href="<c:url value='/css/seller_dashboard.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/sales_view.css'/>">
</head>
<body>
    <div class="sales-container" style="grid-column: 1 / -1;">
        <h2>매출 관리</h2>
        <div class="date-selector">
            <select id="queryType" onchange="toggleDateSelectors()">
                <option value="daily">일별</option>
                <option value="monthly">월별</option>
                <option value="yearly">연별</option>
            </select>
            <select id="year">
                <option value="2025">2025년</option>
                <option value="2024">2024년</option>
                <option value="2023">2023년</option>
            </select>
            <select id="month">
                <c:forEach begin="1" end="12" var="m">
                    <option value="${m}">${m}월</option>
                </c:forEach>
            </select>
            <select id="day">
                 <c:forEach begin="1" end="31" var="d">
                    <option value="${d}">${d}일</option>
                </c:forEach>
            </select>
            <button onclick="viewSales()">조회</button>
        </div>
        <div id="sales-data">
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>주문번호</th>
                            <th>상품명</th>
                            <th>수량</th>
                            <th>판매가</th>
                            <th>주문일</th>
                        </tr>
                    </thead>
                    <tbody>
                        <!-- 판매 데이터가 여기에 동적으로 추가됩니다. -->
                    </tbody>
                    <tfoot>
                        <!-- 총계가 여기에 동적으로 추가됩니다. -->
                    </tfoot>
                </table>
            </div>
        </div>
    </div>

    <script>
        function toggleDateSelectors() {
            const queryType = document.getElementById('queryType').value;
            const yearSelector = document.getElementById('year');
            const monthSelector = document.getElementById('month');
            const daySelector = document.getElementById('day');

            if (queryType === 'yearly') {
                monthSelector.style.display = 'none';
                daySelector.style.display = 'none';
            } else if (queryType === 'monthly') {
                monthSelector.style.display = 'inline-block';
                daySelector.style.display = 'none';
            } else {
                monthSelector.style.display = 'inline-block';
                daySelector.style.display = 'inline-block';
            }
        }

        function viewSales() {
            const queryType = document.getElementById('queryType').value;
            const year = document.getElementById('year').value;
            const month = document.getElementById('month').value;
            const day = document.getElementById('day').value;

            let requestData = { queryType: queryType, year: year };
            if (queryType === 'monthly') {
                requestData.month = month;
            } else if (queryType === 'daily') {
                requestData.month = month;
                requestData.day = day;
            }

            $.ajax({
                url: '/Controller?type=getSalesData',
                type: 'POST',
                data: requestData,
                dataType: 'json',
                success: function(data) {
                    const tbody = document.querySelector('#sales-data tbody');
                    const tfoot = document.querySelector('#sales-data tfoot');
                    tbody.innerHTML = ''; // Clear existing data
                    tfoot.innerHTML = ''; // Clear existing data

                    if (data && data.length > 0) {
                        let totalAmount = 0;
                        data.forEach(item => {
                            const row = '<tr>' +
                                '<td>' + item.orderId + '</td>' +
                                '<td>' + item.productName + '</td>' +
                                '<td>' + item.quantity + '</td>' +
                                '<td>' + item.price + '</td>' +
                                '<td>' + item.orderDate + '</td>' +
                            '</tr>';
                            tbody.innerHTML += row;
                            totalAmount += item.quantity * item.price;
                        });

                        const totalRow = '<tr>' +
                            '<td colspan="4" style="text-align:right; font-weight:bold;">총계:</td>' +
                            '<td style="font-weight:bold;">' + totalAmount.toLocaleString() + '원</td>' +
                        '</tr>';
                        tfoot.innerHTML = totalRow;
                    } else {
                        tbody.innerHTML = '<tr><td colspan="5">해당 기간에 판매 내역이 없습니다.</td></tr>';
                    }
                },
                error: function(xhr, status, error) {
                    console.error('Error fetching sales data:', error);
                    alert('매출 데이터를 불러오는 중 오류가 발생했습니다.');
                }
            });
        }

        // Initial setup
        toggleDateSelectors();
    </script>
</body>
</html>
