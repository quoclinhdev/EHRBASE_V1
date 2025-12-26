<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<%
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi Tiết Bệnh Nhân | HIS System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { 
            font-family: 'Inter', sans-serif; 
            background-color: #f3f6f9; 
            color: #333;
        }
        .card { 
            border-radius: 12px; 
            box-shadow: 0 0.5rem 1rem rgba(0,0,0,0.05); 
        }
        .photo-large { 
            width: 220px; 
            height: 220px; 
            object-fit: cover; 
            border-radius: 15px; 
            border: 4px solid #0d6efd; 
            box-shadow: 0 4px 15px rgba(13,110,253,0.2);
        }
        .info-label { 
            font-weight: 600; 
            color: #495057; 
        }
        .barcode-container {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            margin-top: 20px;
            text-align: center;
        }
        .barcode-img {
            max-width: 100%;
            height: auto;
            image-rendering: crisp-edges;
        }
        .barcode-text {
            margin-top: 10px;
            font-size: 1.2rem;
            font-weight: bold;
            color: #0d6efd;
            letter-spacing: 2px;
        }
    </style>
</head>
<body>

    <div class="container-fluid px-4 py-4">
        <div class="card">
            <div class="card-header bg-primary text-white">
                <h4 class="mb-0"><i class="fas fa-user-circle me-2"></i>Chi Tiết Bệnh Nhân</h4>
            </div>
            <div class="card-body">
                <div class="row g-5">
                    <!-- Cột trái: Ảnh + Mã BN + Barcode -->
                    <div class="col-lg-4 text-center">
                        <c:choose>
                            <c:when test="${not empty anhBase64}">
                                <img src="${anhBase64}" alt="Ảnh bệnh nhân" class="photo-large shadow">
                            </c:when>
                            <c:otherwise>
                                <div class="bg-light rounded d-flex align-items-center justify-content-center mx-auto photo-large">
                                    <i class="fas fa-user fa-5x text-muted"></i>
                                </div>
                                <p class="mt-3 text-muted fw-bold">Chưa có ảnh</p>
                            </c:otherwise>
                        </c:choose>

                        <h4 class="mt-4 text-primary fw-bold">
                            Mã BN: ${bn.getInt("ma_benh_nhan")}
                        </h4>

                        <!-- MÃ VẠCH LỚN -->
                        <div class="barcode-container">
                            <h5 class="text-primary mb-3">Mã vạch nhận diện</h5>
                            <img src="BarcodeServlet?maBN=${bn.getInt('ma_benh_nhan')}"
                                 alt="Barcode bệnh nhân"
                                 class="barcode-img shadow-sm">
                            <div class="barcode-text">
                                BN<%= String.format("%06d", ((java.sql.ResultSet)request.getAttribute("bn")).getInt("ma_benh_nhan")) %>
                            </div>
                            <small class="text-muted d-block mt-2">Dùng để quét tại quầy tiếp nhận, phòng khám, xét nghiệm...</small>
                        </div>
                    </div>

                    <!-- Cột phải: Thông tin chi tiết -->
                    <div class="col-lg-8">
                        <h5 class="text-primary border-bottom pb-2"><i class="fas fa-id-card me-2"></i>Thông tin cá nhân</h5>
                        <div class="row">
                            <div class="col-md-6 mb-3"><span class="info-label">Họ tên:</span> <strong>${bn.getString("ho_ten")}</strong></div>
                            <div class="col-md-6 mb-3"><span class="info-label">Mã hồ sơ cũ:</span> <c:out value="${bn.getString('ma_ho_so_cu')}" default="-"/></div>
                            <div class="col-md-6 mb-3"><span class="info-label">Ngày sinh:</span> ${bn.getString("ngay_sinh_str")}</div>
                            <div class="col-md-6 mb-3"><span class="info-label">Giới tính:</span> ${bn.getString("gioi_tinh")}</div>
                            <div class="col-md-6 mb-3"><span class="info-label">CCCD:</span> <c:out value="${bn.getString('cccd')}" default="-"/></div>
                            <div class="col-md-6 mb-3"><span class="info-label">SĐT:</span> <c:out value="${bn.getString('sdt')}" default="-"/></div>
                            <div class="col-md-6 mb-3"><span class="info-label">Quốc tịch:</span> <c:out value="${bn.getString('quoc_tich')}" default="Việt Nam"/></div>
                            <div class="col-md-6 mb-3"><span class="info-label">Dân tộc:</span> <c:out value="${bn.getString('dan_toc')}" default="Kinh"/></div>
                        </div>

                        <h5 class="text-primary border-bottom pb-2 mt-4"><i class="fas fa-home me-2"></i>Địa chỉ</h5>
                        <p class="lead">
                            ${bn.getString("dia_chi_chi_tiet")}<br>
                            <c:if test="${not empty bn.getString('dia_chi_xa')}">
                                ${bn.getString("dia_chi_xa")}, 
                            </c:if>
                            ${bn.getString("dia_chi_tinh")}
                        </p>

                        <h5 class="text-primary border-bottom pb-2 mt-4"><i class="fas fa-phone me-2"></i>Liên hệ khẩn cấp</h5>
                        <p>
                            <strong><c:out value="${bn.getString('ho_ten_nguoi_than')}" default="Chưa có thông tin"/></strong> 
                            <c:if test="${not empty bn.getString('sdt_nguoi_than')}">
                                - ${bn.getString("sdt_nguoi_than")}
                            </c:if>
                        </p>

                        <h5 class="text-primary border-bottom pb-2 mt-4"><i class="fas fa-notes-medical me-2"></i>Tiền sử bệnh</h5>
                        <p><strong>Cá nhân:</strong> <c:out value="${bn.getString('tien_su_benh_ca_nhan')}" default="Không có ghi nhận"/></p>
                        <p><strong>Gia đình:</strong> <c:out value="${bn.getString('tien_su_benh_gia_dinh')}" default="Không có ghi nhận"/></p>

                        <div class="mt-4 text-end">
                            <a href="tiepnhan.jsp" class="btn btn-secondary"><i class="fas fa-arrow-left me-2"></i>Quay lại danh sách</a>
                            <button onclick="window.print()" class="btn btn-primary"><i class="fas fa-print me-2"></i>In thông tin & mã vạch</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // In trang khi nhấn nút in (tự động ẩn navbar nếu cần)
        window.addEventListener("beforeprint", function() {
            document.querySelector(".navbar")?.style.setProperty("display", "none");
        });
        window.addEventListener("afterprint", function() {
            document.querySelector(".navbar")?.style.removeProperty("display");
        });
    </script>
</body>
</html>