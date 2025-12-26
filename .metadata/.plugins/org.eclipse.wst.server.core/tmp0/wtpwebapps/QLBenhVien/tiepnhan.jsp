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
    <title>Tiếp Nhận Bệnh Nhân | HIS System</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --primary-color: #0d6efd;
            --secondary-color: #6c757d;
            --bg-color: #f3f6f9;
            --card-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.05);
        }
        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--bg-color);
            color: #333;
        }
        .navbar {
            background: white;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            padding: 1rem 0;
        }
        .navbar-brand {
            font-weight: 700;
            color: var(--primary-color);
        }
        .card {
            border: none;
            border-radius: 12px;
            box-shadow: var(--card-shadow);
            margin-bottom: 24px;
            transition: transform 0.2s;
        }
        .card-header {
            background: white;
            border-bottom: 1px solid #eee;
            font-weight: 600;
            padding: 1.2rem 1.5rem;
            border-radius: 12px 12px 0 0 !important;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .card-title { margin: 0; color: #2c3e50; }
        .btn {
            border-radius: 8px;
            padding: 8px 16px;
            font-weight: 500;
            transition: all 0.3s;
        }
        .btn-primary { background-color: var(--primary-color); border-color: var(--primary-color); }
        .btn-primary:hover { background-color: #0b5ed7; box-shadow: 0 4px 12px rgba(13, 110, 253, 0.2); }
        .table thead th {
            background-color: #f8f9fa;
            border-bottom: 2px solid #e9ecef;
            color: #6c757d;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.85rem;
        }
        .table tbody td {
            vertical-align: middle;
            font-size: 0.95rem;
        }
        .avatar-circle {
            width: 40px;
            height: 40px;
            background-color: #e9ecef;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary-color);
            font-weight: bold;
        }
        .photo-preview-box {
            width: 150px;
            height: 150px;
            border: 2px dashed #ccc;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-top: 10px;
            background: #fafafa;
        }
        .photo-preview-box img { width: 100%; height: 100%; object-fit: cover; }

        /* Style cho QR Code trong bảng */
        .qr-img {
            width: 80px;
            height: 80px;
            object-fit: contain;
            border: 2px solid #e9ecef;
            border-radius: 10px;
            padding: 5px;
            background: white;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body>

    <nav class="navbar navbar-expand-lg navbar-light sticky-top">
        <div class="container-fluid px-4">
            <a class="navbar-brand" href="dashboard.jsp">
                <i class="fas fa-hospital-user me-2"></i>HIS SYSTEM
            </a>
            <div class="collapse navbar-collapse justify-content-end">
                <ul class="navbar-nav align-items-center">
                    <li class="nav-item me-3">
                        <span class="text-muted small">Xin chào,</span>
                        <span class="fw-bold text-dark"><%= session.getAttribute("hoTen") %></span>
                        <span class="badge bg-info text-dark ms-1"><%= session.getAttribute("vaiTro") %></span>
                    </li>
                    <li class="nav-item">
                        <a href="LogoutServlet" class="btn btn-outline-danger btn-sm">
                            <i class="fas fa-sign-out-alt me-1"></i> Đăng xuất
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container-fluid px-4 py-4">

        <c:if test="${not empty sessionScope.success}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i> ${sessionScope.success}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("success"); %>
        </c:if>
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i> ${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("error"); %>
        </c:if>

        <div class="row g-4">
            <div class="col-lg-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="card-title"><i class="fas fa-search me-2 text-primary"></i>Tra cứu & Tiếp nhận</h5>
                        <div>
                            <a href="BenhNhanServlet?action=danhsach" class="btn btn-outline-secondary btn-sm me-2">
                                <i class="fas fa-list-ul me-1"></i> Tất cả bệnh nhân
                            </a>
<a href="danhsach_henkham.jsp" class="btn btn-outline-primary btn-sm me-2">
    <i class="fas fa-calendar-check me-1"></i> DS Hẹn hôm nay
</a>
                            <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalDangKy">
                                <i class="fas fa-user-plus me-1"></i> Đăng ký mới
                            </button>
                        </div>
                    </div>
                    <div class="card-body">
                        <form action="BenhNhanServlet" method="get" class="row g-3 align-items-center">
                            <input type="hidden" name="action" value="timkiem">
                            <div class="col-md-10">
                                <div class="input-group input-group-lg">
                                    <span class="input-group-text bg-light border-end-0"><i class="fas fa-search text-muted"></i></span>
                                    <input type="text" class="form-control border-start-0 ps-0" name="keyword" value="${keyword}"
                                           placeholder="Nhập Mã hồ sơ, Họ tên, CCCD, SĐT...">
                                </div>
                            </div>
                            <div class="col-md-2">
                                <button type="submit" class="btn btn-primary w-100 btn-lg">Tìm kiếm</button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- DANH SÁCH BỆNH NHÂN - HIỂN THỊ MÃ QR -->
                <c:if test="${not empty danhSachBN}">
                    <div class="card mt-4">
                        <div class="card-header">
                            <h5 class="card-title">
                                <c:choose>
                                    <c:when test="${not empty titleDS}">
                                        ${titleDS}
                                    </c:when>
                                    <c:otherwise>
                                        Kết quả tìm kiếm
                                        <c:if test="${not empty keyword && keyword != ''}">
                                            cho "<strong>${keyword}</strong>"
                                        </c:if>
                                    </c:otherwise>
                                </c:choose>
                                <span class="badge bg-secondary rounded-pill ms-2">${danhSachBN.size()}</span>
                            </h5>
                        </div>
                        <div class="card-body p-0 table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead>
                                    <tr>
                                        <th class="ps-4">Mã BN</th>
                                        <th>Họ tên</th>
                                        <th>Thông tin cơ bản</th>
                                        <th>Liên hệ</th>
                                        <th>Ngày đăng ký</th>
                                        <th class="text-center">Mã QR</th>
                                        <th class="text-end pe-4">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${danhSachBN}" var="bn">
                                        <tr>
                                            <td class="ps-4">
                                                <span class="fw-bold text-primary">${bn.maBenhNhan}</span><br>
                                                <small class="text-muted">${bn.maHoSoCu}</small>
                                            </td>
                                            <td>
                                                <div class="d-flex align-items-center">
                                                    <div class="avatar-circle me-3">${bn.hoTen.charAt(0)}</div>
                                                    <div><div class="fw-bold">${bn.hoTen}</div></div>
                                                </div>
                                            </td>
                                            <td>
                                                <i class="fas fa-birthday-cake text-muted me-1"></i> ${bn.ngaySinh}<br>
                                                <i class="fas fa-venus-mars text-muted me-1"></i> ${bn.gioiTinh}
                                            </td>
                                            <td>${bn.sdt}</td>
                                            <td><fmt:formatDate value="${bn.ngayDangKy}" pattern="dd/MM/yyyy"/></td>

                                            <!-- HIỂN THỊ MÃ QR TỪ FILE TĨNH -->
                                            <td class="text-center">
                                                <%
                                                    int ma = ((controller.BenhNhanServlet.BenhNhanDTO)pageContext.findAttribute("bn")).getMaBenhNhan();
                                                    String code = "QR_BN" + String.format("%06d", ma);
                                                %>
                                                <img src="resources/data/qrcode/<%= code %>.png"
                                                     alt="QR Code <%= code %>"
                                                     class="qr-img"
                                                     title="Quét mã QR của bệnh nhân BN<%= String.format("%06d", ma) %>">
                                            </td>

                                            <td class="text-end pe-4">
                                                <button type="button" onclick="fillHenKham('${bn.maBenhNhan}','${bn.hoTen}','${bn.ngaySinh}','${bn.gioiTinh}')"
                                                        class="btn btn-warning btn-sm text-dark" data-bs-toggle="modal" data-bs-target="#modalHenKham">
                                                    <i class="fas fa-calendar-plus"></i> Hẹn khám
                                                </button>
                                                <a href="BenhNhanServlet?action=chitiet&maBN=${bn.maBenhNhan}" class="btn btn-info btn-sm text-white">
                                                    <i class="fas fa-info-circle"></i>
                                                </a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:if>

                <!-- Danh sách hẹn hôm nay -->
                <c:if test="${not empty danhSachHen}">
                    <div class="card mt-4 border-info">
                        <div class="card-header bg-info bg-opacity-10 text-info">
                            <h5 class="card-title"><i class="fas fa-clock me-2"></i>Danh sách hẹn khám hôm nay</h5>
                        </div>
                        <div class="card-body p-0 table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead>
                                    <tr>
                                        <th class="ps-4">Giờ hẹn</th>
                                        <th>Bệnh nhân</th>
                                        <th>Khoa / Bác sĩ</th>
                                        <th>Mục đích</th>
                                        <th>Trạng thái</th>
                                        <th class="text-end pe-4">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${danhSachHen}" var="hk">
                                        <tr>
                                            <td class="ps-4 fw-bold text-primary">${hk.thoiGianHen}</td>
                                            <td><strong>${hk.hoTen}</strong><br><small class="text-muted">${hk.ngaySinh} - ${hk.gioiTinh}</small></td>
                                            <td>
                                                <span class="badge bg-light text-dark border">${hk.tenKhoa != null ? hk.tenKhoa : 'Chưa chọn'}</span><br>
                                                <small>${hk.tenBacSi != null ? hk.tenBacSi : 'Chưa chọn'}</small>
                                            </td>
                                            <td>${hk.mucDichKham}</td>
                                            <td>
                                                <span class="badge bg-${hk.trangThai == 'moi' ? 'success' : 'secondary'}">
                                                    ${hk.trangThai == 'moi' ? 'Mới' : hk.trangThai}
                                                </span>
                                            </td>
                                            <td class="text-end pe-4">
                                                <a href="TiepNhanServlet?action=nhan&maHen=${hk.maCuocHen}" class="btn btn-success btn-sm"><i class="fas fa-check"></i> Nhận</a>
                                                <a href="HenKhamServlet?action=huy&maHen=${hk.maCuocHen}" class="btn btn-outline-danger btn-sm"><i class="fas fa-times"></i></a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:if>
            </div>
        </div>
    </div>

    <!-- ==================== MODAL ĐĂNG KÝ BỆNH NHÂN MỚI ==================== -->
    <div class="modal fade" id="modalDangKy" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-xl modal-dialog-scrollable">
            <form action="BenhNhanServlet" method="post" enctype="multipart/form-data" class="modal-content needs-validation" novalidate>
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title"><i class="fas fa-user-plus me-2"></i>Đăng Ký Bệnh Nhân Mới</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body bg-light">
                    <input type="hidden" name="action" value="dangky">

                    <div class="row g-4">
                        <div class="col-lg-8">
                            <div class="card shadow-sm border-0">
                                <div class="card-body">
                                    <h6 class="text-primary border-bottom pb-2 mb-3">Thông tin hành chính</h6>
                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <label class="form-label fw-bold">Họ và tên <span class="text-danger">*</span></label>
                                            <input type="text" name="hoTen" class="form-control" required placeholder="Nhập chữ in hoa...">
                                        </div>
                                        <div class="col-md-3">
                                            <label class="form-label">Ngày sinh</label>
                                            <input type="date" name="ngaySinh" class="form-control">
                                        </div>
                                        <div class="col-md-3">
                                            <label class="form-label">Giới tính</label>
                                            <select name="gioiTinh" class="form-select">
                                                <option value="Nam">Nam</option>
                                                <option value="Nữ">Nữ</option>
                                                <option value="Khác">Khác</option>
                                            </select>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label">CCCD/CMND</label>
                                            <input type="text" name="cccd" class="form-control">
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label">Số điện thoại</label>
                                            <input type="text" name="sdt" class="form-control">
                                        </div>

                                        <div class="col-md-4">
                                            <label class="form-label">Quốc tịch</label>
                                            <input type="text" name="quocTich" class="form-control" value="Việt Nam">
                                        </div>
                                        <div class="col-md-4">
                                            <label class="form-label">Dân tộc</label>
                                            <input type="text" name="danToc" class="form-control" value="Kinh">
                                        </div>

                                        <div class="col-md-6">
                                            <label class="form-label fw-bold">Tỉnh/Thành phố <span class="text-danger">*</span></label>
                                            <select name="diaChiTinh" id="tinhThanh" class="form-select" required>
                                                <option value="">-- Chọn Tỉnh/Thành phố --</option>
                                            </select>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label fw-bold">Phường/Xã/Thị trấn <span class="text-danger">*</span></label>
                                            <select name="diaChiXa" id="xaPhuong" class="form-select" required disabled>
                                                <option value="">-- Trước tiên chọn Tỉnh/Thành phố --</option>
                                            </select>
                                        </div>

                                        <div class="col-12">
                                            <label class="form-label">Địa chỉ chi tiết (Số nhà, đường, thôn...)</label>
                                            <input type="text" name="diaChiChiTiet" class="form-control" placeholder="Số nhà, tên đường, thôn/ấp...">
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-lg-4">
                            <div class="card mb-3 shadow-sm border-0">
                                <div class="card-body text-center">
                                    <h6 class="text-primary border-bottom pb-2 mb-3 text-start">Ảnh nhận diện</h6>
                                    <div class="photo-preview-box mx-auto mb-3">
                                        <img id="photoPreview" src="#" alt="" style="display:none;">
                                        <span id="placeholderText" class="text-muted small">Chưa có ảnh</span>
                                    </div>
                                    <input type="file" name="anhCaNhan" class="form-control form-control-sm" accept="image/*" onchange="previewPhoto(this)">
                                </div>
                            </div>
                            <div class="card shadow-sm border-0">
                                <div class="card-body">
                                    <h6 class="text-primary border-bottom pb-2 mb-3">Thông tin y tế & Liên hệ</h6>
                                    <div class="mb-3">
                                        <label class="form-label small fw-bold">Người báo tin</label>
                                        <input type="text" name="hoTenNguoiThan" class="form-control form-control-sm mb-2" placeholder="Họ tên">
                                        <input type="text" name="sdtNguoiThan" class="form-control form-control-sm" placeholder="SĐT">
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label small fw-bold">Tiền sử bệnh cá nhân</label>
                                        <textarea name="tienSuBenhCaNhan" class="form-control form-control-sm" rows="2"></textarea>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label small fw-bold">Tiền sử bệnh gia đình</label>
                                        <textarea name="tienSuBenhGiaDinh" class="form-control form-control-sm" rows="2"></textarea>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy bỏ</button>
                    <button type="submit" class="btn btn-primary px-4"><i class="fas fa-save me-2"></i>Lưu hồ sơ</button>
                </div>
            </form>
        </div>
    </div>

    <!-- ==================== MODAL HẸN KHÁM (ĐÃ FIX ĐẦY ĐỦ) ==================== -->
    <div class="modal fade" id="modalHenKham" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form action="HenKhamServlet" method="post">
                    <div class="modal-header bg-warning">
                        <h5 class="modal-title text-dark"><i class="far fa-calendar-alt me-2"></i>Tạo Phiếu Hẹn Khám</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="action" value="tao">
                        <input type="hidden" name="maBenhNhan" id="hn_maBN_hidden">

                        <div class="alert alert-secondary d-flex align-items-center mb-4" role="alert">
                            <i class="fas fa-user-circle fa-2x me-3 text-secondary"></i>
                            <div>
                                <h6 class="mb-0 fw-bold" id="hn_display_name">Tên Bệnh Nhân</h6>
                                <small class="text-muted">Mã: <span id="hn_display_id">---</span> | Ngày sinh: <span id="hn_display_dob">---</span> | Giới tính: <span id="hn_display_sex">---</span></small>
                            </div>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-bold">Ngày hẹn <span class="text-danger">*</span></label>
                                <input type="date" name="ngayHen" class="form-control" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold">Thời gian <span class="text-danger">*</span></label>
                                <input type="time" name="thoiGianHen" class="form-control" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold">Khoa khám <span class="text-danger">*</span></label>
                                <select name="maKhoa" class="form-select" required>
                                    <option value="" disabled selected>-- Chọn khoa --</option>
                                    <c:forEach items="${danhSachKhoa}" var="k">
                                        <option value="${k.maKhoa}">${k.tenKhoa}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Bác sĩ yêu cầu</label>
                                <select name="maBacSi" class="form-select">
                                    <option value="">-- Mặc định --</option>
                                    <c:forEach items="${danhSachBacSi}" var="bs">
                                        <option value="${bs.maNhanVien}">${bs.hoTen}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-12">
                                <label class="form-label fw-bold">Lý do / Mục đích khám <span class="text-danger">*</span></label>
                                <textarea name="mucDichKham" class="form-control" rows="2" required placeholder="VD: Đau bụng, tái khám, kiểm tra định kỳ..."></textarea>
                            </div>

                            <!-- CÁC TRƯỜNG MỚI THEO ĐẶC TẢ -->
                            <div class="col-md-6">
                                <label class="form-label">Nhóm bệnh nhân</label>
                                <select name="nhomBenhNhan" class="form-select">
                                    <option value="">Thường</option>
                                    <option value="Người già">Người già</option>
                                    <option value="Người khuyết tật">Người khuyết tật</option>
                                    <option value="Phụ nữ mang thai">Phụ nữ mang thai</option>
                                    <option value="Trẻ em dưới 6 tuổi">Trẻ em dưới 6 tuổi</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Hình thức khám chữa bệnh</label>
                                <select name="hinhThuc" class="form-select">
                                    <option value="Ngoại trú">Ngoại trú</option>
                                    <option value="Nội trú">Nội trú</option>
                                </select>
                            </div>
                            <div class="col-12">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" name="baoNhac" value="true" id="baoNhacCheck">
                                    <label class="form-check-label" for="baoNhacCheck">
                                        Báo nhắc bệnh nhân (gửi SMS/Email nhắc hẹn)
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                        <button type="submit" class="btn btn-warning text-dark fw-bold">
                            <i class="fas fa-print me-2"></i>Lưu & In Phiếu
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function fillHenKham(ma, ten, ngaysinh, gioitinh) {
            document.getElementById('hn_display_name').textContent = ten;
            document.getElementById('hn_display_id').textContent = ma;
            document.getElementById('hn_display_dob').textContent = ngaysinh;
            document.getElementById('hn_display_sex').textContent = gioitinh;
            document.getElementById('hn_maBN_hidden').value = ma;
        }

        function previewPhoto(input) {
            const preview = document.getElementById('photoPreview');
            const placeholder = document.getElementById('placeholderText');
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                    placeholder.style.display = 'none';
                }
                reader.readAsDataURL(input.files[0]);
            } else {
                preview.src = '#';
                preview.style.display = 'none';
                placeholder.style.display = 'block';
            }
        }

        const DVHC_JSON_URL = 'resources/data/dvhcvn-2025.json';

        let divisions = [];

        document.addEventListener('DOMContentLoaded', function () {
            fetch(DVHC_JSON_URL)
                .then(response => {
                    if (!response.ok) throw new Error('Không tải được dữ liệu hành chính');
                    return response.json();
                })
                .then(data => {
                    divisions = data;

                    const tinhSelect = document.getElementById('tinhThanh');
                    divisions.sort((a, b) => a.name.localeCompare(b.name));

                    divisions.forEach(prov => {
                        const opt = document.createElement('option');
                        opt.value = prov.name;
                        opt.textContent = prov.name + (prov.division_type ? ` (${prov.division_type})` : '');
                        opt.dataset.code = prov.code;
                        tinhSelect.appendChild(opt);
                    });
                })
                .catch(err => {
                    console.error(err);
                    alert('Không tải được danh sách tỉnh/thành phố. Kiểm tra file JSON hoặc đường dẫn: ' + DVHC_JSON_URL);
                });

            document.getElementById('tinhThanh').addEventListener('change', function () {
                const selectedCode = this.selectedOptions[0]?.dataset.code;
                const xaSelect = document.getElementById('xaPhuong');

                xaSelect.innerHTML = '<option value="">-- Chọn Phường/Xã/Thị trấn --</option>';
                xaSelect.disabled = true;

                if (!selectedCode) return;

                const selectedProv = divisions.find(p => p.code == selectedCode);
                if (selectedProv && selectedProv.wards) {
                    selectedProv.wards.sort((a, b) => a.name.localeCompare(b.name));
                    selectedProv.wards.forEach(ward => {
                        const opt = document.createElement('option');
                        opt.value = ward.name;
                        opt.textContent = ward.name + (ward.division_type ? ` (${ward.division_type})` : '');
                        xaSelect.appendChild(opt);
                    });
                    xaSelect.disabled = false;
                }
            });
        });
    </script>
</body>
</html>