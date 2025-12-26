<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Kiểm tra session, nếu chưa login thì quay về login
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Trang chủ - Quản lý Bệnh viện</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background: #f9f9f9; }
        .header { background: #007bff; color: white; padding: 20px; text-align: center; border-radius: 8px; }
        .menu { margin-top: 30px; }
        .menu a { display: block; padding: 15px; background: #e9ecef; margin: 10px 0; text-decoration: none; color: #333; font-size: 18px; border-radius: 5px; }
        .menu a:hover { background: #d4edda; }
        .logout { margin-top: 50px; text-align: center; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Xin chào <%= session.getAttribute("hoTen") %>!</h1>
        <p>Vai trò: <%= session.getAttribute("vaiTro") %></p>
    </div>

    <div class="menu">
        <h2>Chức năng chính</h2>
        <a href="tiepnhan.jsp">1. Quản lý Tiếp nhận Bệnh nhân</a>
        <a href="#">2. Quản lý Khám bệnh (sắp hoàn thiện)</a>
        <a href="#">3. Quản lý Cận lâm sàng (sắp hoàn thiện)</a>
    </div>

    <div class="logout">
        <a href="LogoutServlet">Đăng xuất</a>
    </div>
</body>
</html>