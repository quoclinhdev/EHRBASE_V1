<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<%
    String maHenStr = request.getParameter("maHen");
    if (maHenStr == null || maHenStr.trim().isEmpty()) {
        response.sendRedirect("BenhNhanServlet");
        return;
    }
    int maHen = Integer.parseInt(maHenStr.trim());

    // Biến để lưu dữ liệu từ ResultSet
    Integer maCuocHen = null;
    Integer maBenhNhan = null;
    String hoTen = null;
    String ngaySinhStr = null;
    String gioiTinh = null;
    String sdt = null;
    String cccd = null;
    String ngayHenStr = null;
    String thoiGianHen = null;
    String tenKhoa = null;
    String tenBs = null;
    String mucDichKham = null;
    String nhomBenhNhan = null;
    String hinhThuc = null;
    String anhBase64 = null;

    Date ngaySinhDate = null;
    Date ngayHenDate = null;

    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd"); // Để parse String sang Date

    String sql = "SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, hk.ngay_hen, hk.thoi_gian_hen, " +
                 "hk.ma_khoa, hk.ma_bac_si, hk.muc_dich_kham, hk.nhom_benh_nhan, hk.hinh_thuc, " +
                 "bn.ho_ten, bn.ngay_sinh, bn.gioi_tinh, bn.sdt, bn.cccd, " +
                 "kp.ten_khoa, nv.ho_ten AS ten_bs, bn.anh_ca_nhan " +
                 "FROM ext.hen_kham hk " +
                 "JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan " +
                 "LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa " +
                 "LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien " +
                 "WHERE hk.ma_cuoc_hen = ?";

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setInt(1, maHen);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                maCuocHen = rs.getInt("ma_cuoc_hen");
                maBenhNhan = rs.getInt("ma_benh_nhan");
                hoTen = rs.getString("ho_ten");
                ngaySinhDate = rs.getDate("ngay_sinh"); // Lấy trực tiếp Date
                gioiTinh = rs.getString("gioi_tinh");
                sdt = rs.getString("sdt");
                cccd = rs.getString("cccd");
                ngayHenDate = rs.getDate("ngay_hen"); // Lấy trực tiếp Date
                thoiGianHen = rs.getString("thoi_gian_hen");
                tenKhoa = rs.getString("ten_khoa");
                tenBs = rs.getString("ten_bs");
                mucDichKham = rs.getString("muc_dich_kham");
                nhomBenhNhan = rs.getString("nhom_benh_nhan");
                hinhThuc = rs.getString("hinh_thuc");

                // Xử lý ảnh bệnh nhân
                byte[] anhBytes = rs.getBytes("anh_ca_nhan");
                if (anhBytes != null && anhBytes.length > 0) {
                    anhBase64 = "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(anhBytes);
                }
            } else {
                response.sendRedirect("BenhNhanServlet");
                return;
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("BenhNhanServlet");
        return;
    }

    // Set attribute cho Date
    request.setAttribute("ngaySinhDate", ngaySinhDate);
    request.setAttribute("ngayHenDate", ngayHenDate);
    request.setAttribute("maCuocHen", maCuocHen);
    request.setAttribute("maBenhNhan", maBenhNhan);
    request.setAttribute("hoTen", hoTen);
    request.setAttribute("gioiTinh", gioiTinh);
    request.setAttribute("sdt", sdt);
    request.setAttribute("cccd", cccd);
    request.setAttribute("thoiGianHen", thoiGianHen);
    request.setAttribute("tenKhoa", tenKhoa);
    request.setAttribute("tenBs", tenBs);
    request.setAttribute("mucDichKham", mucDichKham);
    request.setAttribute("nhomBenhNhan", nhomBenhNhan != null ? nhomBenhNhan : "Thường");
    request.setAttribute("hinhThuc", hinhThuc != null ? hinhThuc : "Ngoại trú");
    request.setAttribute("anhBase64", anhBase64);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Phiếu Hẹn Khám - Mã ${maCuocHen}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        @media print {
            .no-print { display: none !important; }
            body { margin: 1cm; }
        }
        body { font-family: 'Times New Roman', Times, serif; font-size: 14pt; line-height: 1.6; }
        .header { text-align: center; border-bottom: 3px double #000; padding-bottom: 15px; margin-bottom: 30px; }
        .qr { width: 220px; height: 220px; }
        .info-table th { background-color: #f0f0f0; width: 30%; text-align: left; }
        .text-bold { font-weight: bold; }
    </style>
</head>
<body onload="window.print()">

    <div class="container">
        <div class="header">
            <h2 class="mb-3 text-uppercase">BỆNH VIỆN ĐA KHOA ABC</h2>
            <h3 class="mb-2">PHIẾU HẸN KHÁM BỆNH</h3>
            <p class="mb-0">
                <span class="text-bold">Mã hẹn:</span> ${maCuocHen} &nbsp;|&nbsp;
                <span class="text-bold">Ngày in:</span> <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd/MM/yyyy HH:mm"/>
            </p>
        </div>

        <div class="row">
            <div class="col-md-8">
                <table class="table table-bordered info-table">
                    <tr><th>Họ và tên</th><td class="text-bold">${hoTen}</td></tr>
                    <tr><th>Mã bệnh nhân</th><td>${maBenhNhan}</td></tr>
                    <tr><th>Ngày sinh - Giới tính</th><td><fmt:formatDate value="${ngaySinhDate}" pattern="dd/MM/yyyy"/> - ${gioiTinh}</td></tr>
                    <tr><th>CCCD</th><td>${cccd != null ? cccd : 'Chưa cập nhật'}</td></tr>
                    <tr><th>Số điện thoại</th><td>${sdt}</td></tr>
                    <tr><th>Ngày hẹn khám</th><td><fmt:formatDate value="${ngayHenDate}" pattern="dd/MM/yyyy"/></td></tr>
                    <tr><th>Giờ hẹn</th><td class="text-bold text-primary fs-5">${thoiGianHen}</td></tr>
                    <tr><th>Khoa khám</th><td>${tenKhoa != null ? tenKhoa : 'Chưa chọn khoa'}</td></tr>
                    <tr><th>Bác sĩ yêu cầu</th><td>${tenBs != null ? tenBs : 'Bác sĩ bất kỳ'}</td></tr>
                    <tr><th>Mục đích khám</th><td>${mucDichKham}</td></tr>
                    <tr><th>Nhóm bệnh nhân</th><td>${nhomBenhNhan}</td></tr>
                    <tr><th>Hình thức</th><td>${hinhThuc}</td></tr>
                </table>
            </div>

            <div class="col-md-4 text-center">
                <p class="fw-bold mb-3 fs-4">MÃ QR BỆNH NHÂN</p>
                <img src="resources/data/qrcode/QR_BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/>.png"
                     class="qr img-fluid border border-dark shadow"
                     alt="QR Code bệnh nhân ${maBenhNhan}"
                     onerror="this.onerror=null; this.src='https://via.placeholder.com/220x220/eeeeee/999999?text=QR+Chưa+Tạo';">

                <p class="mt-3 small text-muted">Quét mã để tra cứu thông tin bệnh nhân</p>

                <c:if test="${anhBase64 != null}">
                    <p class="fw-bold mt-5 mb-2">Ảnh bệnh nhân</p>
                    <img src="${anhBase64}"
                         style="width: 150px; height: 180px; object-fit: cover; border: 3px solid #000; box-shadow: 0 4px 8px rgba(0,0,0,0.2);">
                </c:if>
            </div>
        </div>

        <div class="text-center mt-5 no-print">
            <button onclick="window.print()" class="btn btn-primary btn-lg px-5">
                <i class="fas fa-print me-2"></i>In Phiếu Hẹn
            </button>
            <a href="BenhNhanServlet" class="btn btn-secondary btn-lg ms-3">Quay lại</a>
        </div>
    </div>

    <script>
        window.onload = function() {
            window.print();
        }
    </script>
</body>
</html>