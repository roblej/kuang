<%--
  Created by IntelliJ IDEA.
  User: user
  Date: 2025-08-17
  Time: 오후 1:20
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>에러 발생</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f8f8f8;
            text-align: center;
            padding-top: 100px;
        }
        .error-box {
            background-color: #fff;
            border: 1px solid #ddd;
            display: inline-block;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }
        h1 {
            color: #e74c3c;
        }
        p {
            margin: 20px 0;
            color: #555;
        }
        .btn {
            display: inline-block;
            margin: 10px;
            padding: 12px 24px;
            background-color: #3498db;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            font-weight: bold;
        }
        .btn:hover {
            background-color: #2980b9;
        }
    </style>
</head>
<body>
<div class="error-box">
    <h1>⚠️ 에러가 발생했습니다</h1>
    <p>요청을 처리하는 중 문제가 발생했습니다.<br>재로그인하시거나 잠시 후 다시 시도해주세요.</p>
    <a href="http://localhost:8080/Controller" class="btn">메인 페이지로 이동</a>
    <a href="javascript:history.back()" class="btn">이전 페이지로 돌아가기</a>
</div>
</body>
</html>
