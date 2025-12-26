<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - Quản lý Bệnh viện</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; margin-top: 100px; background: #f4f4f4; }
        .login-box { width: 360px; margin: auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
        input[type=text], input[type=password] { width: 80%; padding: 10px; margin: 10px; font-size: 16px; }
        input[type=submit] { padding: 10px 30px; background: #007bff; color: white; border: none; cursor: pointer; font-size: 16px; }
        .error { color: red; margin-top: 15px; }
    </style>
</head>
<body>
    <div class="login-box">
        <h2>Đăng nhập hệ thống</h2>
        <form action="LoginServlet" method="post">
            Tên đăng nhập:<br>
            <input type="text" name="username" required autofocus><br>
            Mật khẩu:<br>
            <input type="password" name="password" required><br><br>
            <input type="submit" value="Đăng nhập">
        </form>
        <p class="error">${error}</p>
    </div>
</body>
</html>