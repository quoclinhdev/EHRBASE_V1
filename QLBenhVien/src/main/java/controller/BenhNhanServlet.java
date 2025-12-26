package controller;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

// === IMPORT ZXING CHO QR CODE ===
import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.WriterException;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;
// ===============================

@WebServlet("/BenhNhanServlet")
@MultipartConfig(maxFileSize = 16177215) // 16MB
public class BenhNhanServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // ===================== DTO 1: BENH NHAN =====================
    public static class BenhNhanDTO {
        private int maBenhNhan;
        private String maHoSoCu;
        private String hoTen;
        private String ngaySinh;
        private String gioiTinh;
        private String cccd;
        private String sdt;
        private Timestamp ngayDangKy;

        public BenhNhanDTO(int maBenhNhan, String maHoSoCu, String hoTen, String ngaySinh,
                           String gioiTinh, String cccd, String sdt, Timestamp ngayDangKy) {
            this.maBenhNhan = maBenhNhan;
            this.maHoSoCu = maHoSoCu;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.cccd = cccd;
            this.sdt = sdt;
            this.ngayDangKy = ngayDangKy;
        }

        public int getMaBenhNhan() { return maBenhNhan; }
        public String getMaHoSoCu() { return maHoSoCu; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getCccd() { return cccd; }
        public String getSdt() { return sdt; }
        public Timestamp getNgayDangKy() { return ngayDangKy; }
    }

    // ===================== DTO 2: HEN KHAM =====================
    public static class HenKhamDTO {
        private int maCuocHen;
        private int maBenhNhan; // THÊM TRƯỜNG NÀY ĐỂ HIỂN THỊ QR HOẶC CHI TIẾT
        private String hoTen, ngaySinh, gioiTinh, ngayHen, thoiGianHen, tenKhoa, tenBacSi, mucDichKham, trangThai;

        public HenKhamDTO(int maCuocHen, int maBenhNhan, String hoTen, String ngaySinh, String gioiTinh, String ngayHen,
                          String thoiGianHen, String tenKhoa, String tenBacSi, String mucDichKham, String trangThai) {
            this.maCuocHen = maCuocHen;
            this.maBenhNhan = maBenhNhan;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.ngayHen = ngayHen;
            this.thoiGianHen = thoiGianHen;
            this.tenKhoa = tenKhoa;
            this.tenBacSi = tenBacSi;
            this.mucDichKham = mucDichKham;
            this.trangThai = trangThai;
        }

        public int getMaCuocHen() { return maCuocHen; }
        public int getMaBenhNhan() { return maBenhNhan; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getNgayHen() { return ngayHen; }
        public String getThoiGianHen() { return thoiGianHen; }
        public String getTenKhoa() { return tenKhoa; }
        public String getTenBacSi() { return tenBacSi; }
        public String getMucDichKham() { return mucDichKham; }
        public String getTrangThai() { return trangThai; }
    }

    // ===================== DTO MỚI CHO KHOA VÀ BÁC SĨ =====================
    public static class KhoaDTO {
        private int maKhoa;
        private String tenKhoa;
        public KhoaDTO(int maKhoa, String tenKhoa) {
            this.maKhoa = maKhoa;
            this.tenKhoa = tenKhoa;
        }
        public int getMaKhoa() { return maKhoa; }
        public String getTenKhoa() { return tenKhoa; }
    }

    public static class BacSiDTO {
        private int maNhanVien;
        private String hoTen;
        public BacSiDTO(int maNhanVien, String hoTen) {
            this.maNhanVien = maNhanVien;
            this.hoTen = hoTen;
        }
        public int getMaNhanVien() { return maNhanVien; }
        public String getHoTen() { return hoTen; }
    }
    // =====================================================================

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("timkiem".equals(action)) {
            timKiem(request, response);
        } else if ("danhsachhen".equals(action)) {
            danhSachHenHomNay(request, response);
        } else if ("chitiet".equals(action)) {
            chiTietBenhNhan(request, response);
        } else if ("danhsach".equals(action) || action == null) {
            danhSachTatCaBenhNhan(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if ("dangky".equals(action)) {
            dangKyBenhNhanMoi(request, response);
        }
    }

    // ==================== PHƯƠNG THỨC LOAD KHOA & BÁC SĨ ====================
    private void loadDanhSachKhoaVaBacSi(HttpServletRequest request) {
        List<KhoaDTO> danhSachKhoa = new ArrayList<>();
        List<BacSiDTO> danhSachBacSi = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection()) {
            String sqlKhoa = "SELECT DISTINCT ma_khoa, ten_khoa FROM ext.khoa_phong ORDER BY ten_khoa";
            try (PreparedStatement ps = conn.prepareStatement(sqlKhoa);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    danhSachKhoa.add(new KhoaDTO(rs.getInt("ma_khoa"), rs.getString("ten_khoa")));
                }
            }

            String sqlBacSi = "SELECT ma_nhan_vien, ho_ten FROM ext.nhan_vien " +
                              "WHERE LOWER(chuc_vu) LIKE '%bs%' OR LOWER(chuc_vu) LIKE '%bác sĩ%' " +
                              "ORDER BY ho_ten";
            try (PreparedStatement ps = conn.prepareStatement(sqlBacSi);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    danhSachBacSi.add(new BacSiDTO(rs.getInt("ma_nhan_vien"), rs.getString("ho_ten")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachKhoa", danhSachKhoa);
        request.setAttribute("danhSachBacSi", danhSachBacSi);
    }
    // ========================================================================

    // Tìm kiếm bệnh nhân
    private void timKiem(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<BenhNhanDTO> list = new ArrayList<>();
        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text, gioi_tinh, cccd, sdt, ngay_dang_ky " +
                     "FROM ext.benh_nhan " +
                     "WHERE ho_ten ILIKE ? OR cccd ILIKE ? OR sdt ILIKE ? OR ma_ho_so_cu ILIKE ? " +
                     "ORDER BY ngay_dang_ky DESC LIMIT 100";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String like = "%" + (keyword == null ? "" : keyword.trim()) + "%";
            for (int i = 1; i <= 4; i++) ps.setString(i, like);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new BenhNhanDTO(
                            rs.getInt("ma_benh_nhan"),
                            rs.getString("ma_ho_so_cu"),
                            rs.getString("ho_ten"),
                            rs.getString("ngay_sinh"),
                            rs.getString("gioi_tinh"),
                            rs.getString("cccd"),
                            rs.getString("sdt"),
                            rs.getTimestamp("ngay_dang_ky")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachBN", list);
        request.setAttribute("keyword", keyword);
        request.setAttribute("titleDS", null);

        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    // Danh sách tất cả bệnh nhân
    private void danhSachTatCaBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<BenhNhanDTO> list = new ArrayList<>();
        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text, gioi_tinh, cccd, sdt, ngay_dang_ky " +
                     "FROM ext.benh_nhan " +
                     "ORDER BY ngay_dang_ky DESC LIMIT 200";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new BenhNhanDTO(
                        rs.getInt("ma_benh_nhan"),
                        rs.getString("ma_ho_so_cu"),
                        rs.getString("ho_ten"),
                        rs.getString("ngay_sinh"),
                        rs.getString("gioi_tinh"),
                        rs.getString("cccd"),
                        rs.getString("sdt"),
                        rs.getTimestamp("ngay_dang_ky")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachBN", list);
        request.setAttribute("titleDS", "Toàn bộ danh sách bệnh nhân");
        request.setAttribute("keyword", "");

        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    // Đăng ký bệnh nhân mới - ĐÃ TỰ ĐỘNG TẠO QR CODE
    private void dangKyBenhNhanMoi(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "INSERT INTO ext.benh_nhan (" +
                         "ho_ten, ngay_sinh, gioi_tinh, quoc_tich, dan_toc, cccd, " +
                         "dia_chi_tinh, dia_chi_xa, dia_chi_chi_tiet, sdt, " +
                         "ho_ten_nguoi_than, sdt_nguoi_than, tien_su_benh_ca_nhan, " +
                         "tien_su_benh_gia_dinh, nguoi_tao_dang_ky, anh_ca_nhan) " +
                         "VALUES (?, ?::date, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) " +
                         "RETURNING ma_benh_nhan";

            ps = conn.prepareStatement(sql);
            ps.setString(1, request.getParameter("hoTen"));
            ps.setString(2, request.getParameter("ngaySinh"));
            ps.setString(3, request.getParameter("gioiTinh"));
            ps.setString(4, request.getParameter("quocTich"));
            ps.setString(5, request.getParameter("danToc"));
            ps.setString(6, request.getParameter("cccd"));
            ps.setString(7, request.getParameter("diaChiTinh"));
            ps.setString(8, request.getParameter("diaChiXa"));
            ps.setString(9, request.getParameter("diaChiChiTiet"));
            ps.setString(10, request.getParameter("sdt"));
            ps.setString(11, request.getParameter("hoTenNguoiThan"));
            ps.setString(12, request.getParameter("sdtNguoiThan"));
            ps.setString(13, request.getParameter("tienSuBenhCaNhan"));
            ps.setString(14, request.getParameter("tienSuBenhGiaDinh"));

            Object maNhanVienObj = request.getSession().getAttribute("maNhanVien");
            if (maNhanVienObj != null) {
                ps.setInt(15, (Integer) maNhanVienObj);
            } else {
                ps.setNull(15, Types.INTEGER);
            }

            Part filePart = request.getPart("anhCaNhan");
            if (filePart != null && filePart.getSize() > 0) {
                InputStream inputStream = filePart.getInputStream();
                ps.setBinaryStream(16, inputStream, (int) filePart.getSize());
            } else {
                ps.setNull(16, Types.BINARY);
            }

            rs = ps.executeQuery();
            if (rs.next()) {
                int maBenhNhanMoi = rs.getInt(1);

                // === TỰ ĐỘNG TẠO MÃ QR CHO BỆNH NHÂN MỚI ===
                try {
                    String qrDirPath = getServletContext().getRealPath("/resources/data/qrcode/");
                    File qrDir = new File(qrDirPath);
                    if (!qrDir.exists()) {
                        qrDir.mkdirs();
                    }

                    String hoTen = request.getParameter("hoTen");
                    String ngaySinh = request.getParameter("ngaySinh");
                    String sdt = request.getParameter("sdt");
                    String qrText = "Mã BN: " + maBenhNhanMoi +
                                    "\nHọ tên: " + hoTen +
                                    "\nNgày sinh: " + ngaySinh +
                                    "\nSĐT: " + sdt;

                    Map<EncodeHintType, Object> hints = new HashMap<>();
                    hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.H);
                    hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
                    hints.put(EncodeHintType.MARGIN, 2);

                    QRCodeWriter qrWriter = new QRCodeWriter();
                    BitMatrix matrix = qrWriter.encode(qrText, BarcodeFormat.QR_CODE, 300, 300, hints);

                    String fileName = "QR_BN" + String.format("%06d", maBenhNhanMoi) + ".png";
                    File qrFile = new File(qrDirPath + fileName);
                    MatrixToImageWriter.writeToFile(matrix, "png", qrFile);

                    System.out.println("Đã tạo QR code cho bệnh nhân " + maBenhNhanMoi);
                } catch (Exception e) {
                    e.printStackTrace();
                }
                // ======================================

                request.getSession().setAttribute("success",
                        "Đăng ký bệnh nhân mới thành công! Mã bệnh nhân: " + maBenhNhanMoi + " (Đã tạo mã QR)");
            } else {
                request.getSession().setAttribute("error", "Đăng ký thất bại: Không nhận được mã bệnh nhân.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi khi đăng ký: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }

        response.sendRedirect("BenhNhanServlet");
    }

    // Danh sách hẹn hôm nay - ĐÃ FIX ĐỂ HIỂN THỊ ĐÚNG
    private void danhSachHenHomNay(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<HenKhamDTO> list = new ArrayList<>();
        String sql = "SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, bn.ho_ten, bn.ngay_sinh::text, bn.gioi_tinh, " +
                     "hk.ngay_hen::text, hk.thoi_gian_hen::text, kp.ten_khoa, nv.ho_ten AS ten_bs, " +
                     "hk.muc_dich_kham, hk.trang_thai " +
                     "FROM ext.hen_kham hk " +
                     "JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan " +
                     "LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa " +
                     "LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien " +
                     "WHERE hk.ngay_hen = CURRENT_DATE " +
                     "ORDER BY hk.thoi_gian_hen";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new HenKhamDTO(
                        rs.getInt("ma_cuoc_hen"),
                        rs.getInt("ma_benh_nhan"), // THÊM DỮ LIỆU NÀY
                        rs.getString("ho_ten"),
                        rs.getString("ngay_sinh"),
                        rs.getString("gioi_tinh"),
                        rs.getString("ngay_hen"),
                        rs.getString("thoi_gian_hen"),
                        rs.getString("ten_khoa"),
                        rs.getString("ten_bs"),
                        rs.getString("muc_dich_kham"),
                        rs.getString("trang_thai")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachHen", list);

        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    // Chi tiết bệnh nhân
    private void chiTietBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBN");
        if (maBNStr == null || maBNStr.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Không có mã bệnh nhân!");
            response.sendRedirect("tiepnhan.jsp");
            return;
        }

        int maBN;
        try {
            maBN = Integer.parseInt(maBNStr.trim());
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("error", "Mã bệnh nhân không hợp lệ!");
            response.sendRedirect("tiepnhan.jsp");
            return;
        }

        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text AS ngay_sinh_str, gioi_tinh, " +
                     "cccd, sdt, quoc_tich, dan_toc, dia_chi_tinh, dia_chi_xa, dia_chi_chi_tiet, " +
                     "ho_ten_nguoi_than, sdt_nguoi_than, tien_su_benh_ca_nhan, tien_su_benh_gia_dinh, " +
                     "ngay_dang_ky, anh_ca_nhan " +
                     "FROM ext.benh_nhan WHERE ma_benh_nhan = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maBN);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("bn", rs);

                    byte[] anhBytes = rs.getBytes("anh_ca_nhan");
                    if (anhBytes != null && anhBytes.length > 0) {
                        String base64Image = Base64.getEncoder().encodeToString(anhBytes);
                        request.setAttribute("anhBase64", "data:image/jpeg;base64," + base64Image);
                    } else {
                        request.setAttribute("anhBase64", null);
                    }
                } else {
                    request.getSession().setAttribute("error", "Không tìm thấy bệnh nhân với mã " + maBN);
                    response.sendRedirect("tiepnhan.jsp");
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi khi tải thông tin bệnh nhân: " + e.getMessage());
            response.sendRedirect("tiepnhan.jsp");
            return;
        }

        forward(request, response, "chitiet_benhnhan.jsp");
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp, String page)
            throws ServletException, IOException {
        RequestDispatcher rd = req.getRequestDispatcher(page);
        rd.forward(req, resp);
    }
}