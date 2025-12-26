package controller;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                request.setAttribute("error", "Không thể kết nối cơ sở dữ liệu!");
                forwardToLogin(request, response);
                return;
            }

            String sql = "SELECT tk.id_tai_khoan, tk.ma_nhan_vien, nv.ho_ten, nq.ten_nhom " +
                         "FROM ext.tai_khoan tk " +
                         "JOIN ext.nhan_vien nv ON tk.ma_nhan_vien = nv.ma_nhan_vien " +
                         "JOIN ext.nhom_quyen nq ON tk.ma_nhom = nq.ma_nhom " +
                         "WHERE tk.ten_dang_nhap = ? AND tk.mat_khau = ? AND tk.trang_thai = 1";

            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if (rs.next()) {
                HttpSession session = request.getSession();
                session.setAttribute("userId", rs.getInt("id_tai_khoan"));           // id_tai_khoan (int)
                session.setAttribute("maNhanVien", rs.getInt("ma_nhan_vien"));      // ma_nhan_vien (int) - dùng cho nguoi_tao_dang_ky
                session.setAttribute("hoTen", rs.getString("ho_ten"));
                session.setAttribute("vaiTro", rs.getString("ten_nhom"));

                response.sendRedirect("dashboard.jsp");
            } else {
                request.setAttribute("error", "Sai tên đăng nhập hoặc mật khẩu!");
                forwardToLogin(request, response);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            forwardToLogin(request, response);
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }

    private void forwardToLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher("login.jsp");
        rd.forward(request, response);
    }
}