-- =============================================
-- PostgreSQL Database Initialization for EHRBase
-- Schema: ext (user: ehrbase_restricted)
-- =============================================

-- Set schema
SET search_path TO ext;

-- =============================================
-- 1. Tao bang Khoa Phong
-- =============================================
CREATE TABLE IF NOT EXISTS khoa_phong (
    ma_khoa SERIAL PRIMARY KEY,
    ten_khoa VARCHAR(255) NOT NULL,
    loai_khoa VARCHAR(50) NOT NULL
);

INSERT INTO khoa_phong (ten_khoa, loai_khoa) VALUES
('Hanh Chinh Quan Tri', 'ke_hoach'),
('Khoa Kham Benh', 'kham_benh'),
('Khoa Xet Nghiem', 'can_lam_sang')
ON CONFLICT DO NOTHING;

-- =============================================
-- 2. Tao bang Nhan Vien
-- =============================================
CREATE TABLE IF NOT EXISTS nhan_vien (
    ma_nhan_vien SERIAL PRIMARY KEY,
    ho_ten VARCHAR(100) NOT NULL,
    ngay_sinh DATE,
    gioi_tinh VARCHAR(10),
    sdt VARCHAR(15),
    ma_khoa INTEGER,
    chuc_vu VARCHAR(50),
    CONSTRAINT fk_nv_khoa FOREIGN KEY (ma_khoa) REFERENCES khoa_phong(ma_khoa) ON DELETE SET NULL
);

INSERT INTO nhan_vien (ho_ten, ma_khoa, chuc_vu) VALUES
('Nguyen Admin', 1, 'Quan tri'),
('BS Le Van A', 2, 'Truong khoa'),
('Y Ta Tran Thi B', 2, 'Dieu duong')
ON CONFLICT DO NOTHING;

-- =============================================
-- 3. Tao bang Nhom Quyen
-- =============================================
CREATE TABLE IF NOT EXISTS nhom_quyen (
    ma_nhom SERIAL PRIMARY KEY,
    ten_nhom VARCHAR(100) NOT NULL,
    mo_ta TEXT
);

INSERT INTO nhom_quyen (ten_nhom, mo_ta) VALUES
('Quan Tri He Thong', 'Full quyen'),
('Ban Giam Doc', 'Xem bao cao, thong ke'),
('Bac Si', 'Kham benh, ke toa, chi dinh CLS'),
('Dieu Duong Tiep Nhan', 'Tiep nhan, hen kham, thu vien phi')
ON CONFLICT DO NOTHING;

-- =============================================
-- 4. Tao bang Tai Khoan
-- =============================================
CREATE TABLE IF NOT EXISTS tai_khoan (
    id_tai_khoan SERIAL PRIMARY KEY,
    ten_dang_nhap VARCHAR(50) NOT NULL UNIQUE,
    mat_khau VARCHAR(255) NOT NULL,
    trang_thai SMALLINT DEFAULT 1,
    ma_nhan_vien INTEGER NOT NULL,
    ma_nhom INTEGER NOT NULL,
    CONSTRAINT fk_tk_nv FOREIGN KEY (ma_nhan_vien) REFERENCES nhan_vien(ma_nhan_vien) ON DELETE CASCADE,
    CONSTRAINT fk_tk_nhom FOREIGN KEY (ma_nhom) REFERENCES nhom_quyen(ma_nhom)
);

INSERT INTO tai_khoan (ten_dang_nhap, mat_khau, trang_thai, ma_nhan_vien, ma_nhom) VALUES
('admin', '123456', 1, 1, 1),
('bs_a', '123456', 1, 2, 3),
('yta_b', '123456', 1, 3, 4)
ON CONFLICT DO NOTHING;

-- =============================================
-- 5. Tao bang Chuc Nang
-- =============================================
CREATE TABLE IF NOT EXISTS chuc_nang (
    ma_chuc_nang VARCHAR(50) PRIMARY KEY,
    ten_chuc_nang VARCHAR(100) NOT NULL
);

INSERT INTO chuc_nang (ma_chuc_nang, ten_chuc_nang) VALUES
('BAO_CAO', 'Bao cao thong ke'),
('CLS', 'Can lam sang'),
('KHAM_BENH', 'Kham va dieu tri'),
('SYS_USER', 'Quan ly nguoi dung'),
('TIEP_NHAN', 'Tiep nhan benh nhan')
ON CONFLICT DO NOTHING;

-- =============================================
-- 6. Tao bang Phan Quyen
-- =============================================
CREATE TABLE IF NOT EXISTS phan_quyen (
    ma_nhom INTEGER NOT NULL,
    ma_chuc_nang VARCHAR(50) NOT NULL,
    quyen_xem BOOLEAN DEFAULT FALSE,
    quyen_them BOOLEAN DEFAULT FALSE,
    quyen_sua BOOLEAN DEFAULT FALSE,
    quyen_xoa BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (ma_nhom, ma_chuc_nang),
    CONSTRAINT fk_pq_nhom FOREIGN KEY (ma_nhom) REFERENCES nhom_quyen(ma_nhom) ON DELETE CASCADE,
    CONSTRAINT fk_pq_cn FOREIGN KEY (ma_chuc_nang) REFERENCES chuc_nang(ma_chuc_nang) ON DELETE CASCADE
);

INSERT INTO phan_quyen (ma_nhom, ma_chuc_nang, quyen_xem, quyen_them, quyen_sua, quyen_xoa) VALUES
(1, 'BAO_CAO', TRUE, TRUE, TRUE, TRUE),
(1, 'SYS_USER', TRUE, TRUE, TRUE, TRUE),
(3, 'CLS', TRUE, TRUE, FALSE, FALSE),
(3, 'KHAM_BENH', TRUE, TRUE, TRUE, FALSE),
(4, 'TIEP_NHAN', TRUE, TRUE, TRUE, FALSE)
ON CONFLICT DO NOTHING;

-- =============================================
-- 7. Tao bang Benh Nhan
-- =============================================
CREATE TABLE IF NOT EXISTS benh_nhan (
    ma_benh_nhan SERIAL PRIMARY KEY,
    ma_ho_so_cu VARCHAR(50),
    ngay_dang_ky TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ho_ten VARCHAR(100) NOT NULL,
    ngay_sinh DATE,
    gioi_tinh VARCHAR(10),
    anh_ca_nhan VARCHAR(255),
    quoc_tich VARCHAR(50),
    dan_toc VARCHAR(50),
    cccd VARCHAR(20),
    dia_chi_tinh VARCHAR(50),
    dia_chi_xa VARCHAR(50),
    dia_chi_chi_tiet TEXT,
    sdt VARCHAR(15),
    ho_ten_nguoi_than VARCHAR(100),
    sdt_nguoi_than VARCHAR(15),
    tien_su_benh_ca_nhan TEXT,
    tien_su_benh_gia_dinh TEXT,
    nguoi_tao_dang_ky INTEGER,
    CONSTRAINT fk_bn_nv FOREIGN KEY (nguoi_tao_dang_ky) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 8. Tao bang Hen Kham
-- =============================================
CREATE TABLE IF NOT EXISTS hen_kham (
    ma_cuoc_hen SERIAL PRIMARY KEY,
    ma_benh_nhan INTEGER NOT NULL,
    ngay_hen DATE NOT NULL,
    thoi_gian_hen TIME,
    ma_khoa INTEGER,
    ma_bac_si INTEGER,
    muc_dich_kham TEXT,
    nhom_benh_nhan VARCHAR(50),
    bao_nhac BOOLEAN DEFAULT FALSE,
    hinh_thuc VARCHAR(20),
    trang_thai VARCHAR(20) DEFAULT 'moi',
    CONSTRAINT fk_hk_bn FOREIGN KEY (ma_benh_nhan) REFERENCES benh_nhan(ma_benh_nhan),
    CONSTRAINT fk_hk_khoa FOREIGN KEY (ma_khoa) REFERENCES khoa_phong(ma_khoa),
    CONSTRAINT fk_hk_bs FOREIGN KEY (ma_bac_si) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 9. Tao bang Tiep Nhan
-- =============================================
CREATE TABLE IF NOT EXISTS tiep_nhan (
    ma_tiep_nhan SERIAL PRIMARY KEY,
    ma_benh_nhan INTEGER NOT NULL,
    ngay_tiep_nhan TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ly_do_kham TEXT,
    doi_tuong VARCHAR(50),
    so_the_bhyt VARCHAR(50),
    cong_ty_bhyt VARCHAR(100),
    ma_khoa_kham INTEGER,
    trang_thai VARCHAR(20) DEFAULT 'cho_kham',
    CONSTRAINT fk_tn_bn FOREIGN KEY (ma_benh_nhan) REFERENCES benh_nhan(ma_benh_nhan),
    CONSTRAINT fk_tn_khoa FOREIGN KEY (ma_khoa_kham) REFERENCES khoa_phong(ma_khoa)
);

-- =============================================
-- 10. Tao bang Phieu Kham
-- =============================================
CREATE TABLE IF NOT EXISTS phieu_kham (
    ma_phieu_kham SERIAL PRIMARY KEY,
    ma_tiep_nhan INTEGER NOT NULL,
    ma_bac_si INTEGER,
    ngay_kham TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    chan_doan_so_bo TEXT,
    chan_doan_icd10 VARCHAR(50),
    trieu_chung TEXT,
    qua_trinh_benh_ly TEXT,
    huong_dieu_tri TEXT,
    ket_luan TEXT,
    CONSTRAINT fk_pk_tn FOREIGN KEY (ma_tiep_nhan) REFERENCES tiep_nhan(ma_tiep_nhan),
    CONSTRAINT fk_pk_bs FOREIGN KEY (ma_bac_si) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 11. Tao bang Chi So Sinh Ton
-- =============================================
CREATE TABLE IF NOT EXISTS chi_so_sinh_ton (
    ma_chi_so SERIAL PRIMARY KEY,
    ma_phieu_kham INTEGER NOT NULL,
    ngay_do TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    mach INTEGER,
    nhiet_do NUMERIC(4,1),
    huyet_ap VARCHAR(20),
    nhip_tho INTEGER,
    can_nang NUMERIC(5,2),
    chieu_cao NUMERIC(5,2),
    chu_vi_vong_dau NUMERIC(5,2),
    nguoi_do INTEGER,
    CONSTRAINT fk_cs_pk FOREIGN KEY (ma_phieu_kham) REFERENCES phieu_kham(ma_phieu_kham),
    CONSTRAINT fk_cs_nv FOREIGN KEY (nguoi_do) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 12. Tao bang Danh Muc Thuoc
-- =============================================
CREATE TABLE IF NOT EXISTS thuoc (
    ma_thuoc SERIAL PRIMARY KEY,
    ten_thuoc VARCHAR(255) NOT NULL,
    hoat_chat VARCHAR(255),
    don_vi_tinh VARCHAR(20),
    don_gia NUMERIC(15,2),
    so_luong_ton INTEGER DEFAULT 0
);

-- =============================================
-- 13. Tao bang Toa Thuoc
-- =============================================
CREATE TABLE IF NOT EXISTS toa_thuoc (
    ma_toa SERIAL PRIMARY KEY,
    ma_phieu_kham INTEGER NOT NULL,
    ngay_ke TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loai_toa VARCHAR(20),
    bac_si_ke_toa INTEGER,
    loi_dan TEXT,
    CONSTRAINT fk_tt_pk FOREIGN KEY (ma_phieu_kham) REFERENCES phieu_kham(ma_phieu_kham),
    CONSTRAINT fk_tt_bs FOREIGN KEY (bac_si_ke_toa) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 14. Tao bang Chi Tiet Toa Thuoc
-- =============================================
CREATE TABLE IF NOT EXISTS chi_tiet_toa_thuoc (
    ma_chi_tiet SERIAL PRIMARY KEY,
    ma_toa INTEGER NOT NULL,
    ma_thuoc INTEGER NOT NULL,
    so_luong INTEGER NOT NULL,
    lieu_dung TEXT,
    ghi_chu TEXT,
    thanh_tien NUMERIC(15,2),
    CONSTRAINT fk_cttt_toa FOREIGN KEY (ma_toa) REFERENCES toa_thuoc(ma_toa) ON DELETE CASCADE,
    CONSTRAINT fk_cttt_thuoc FOREIGN KEY (ma_thuoc) REFERENCES thuoc(ma_thuoc)
);

-- =============================================
-- 15. Tao bang Danh Muc CLS
-- =============================================
CREATE TABLE IF NOT EXISTS danh_muc_cls (
    ma_dich_vu SERIAL PRIMARY KEY,
    ten_dich_vu VARCHAR(255) NOT NULL,
    loai_dich_vu VARCHAR(50),
    gia_dich_vu NUMERIC(15,2)
);

-- =============================================
-- 16. Tao bang Yeu Cau CLS
-- =============================================
CREATE TABLE IF NOT EXISTS yeu_cau_cls (
    ma_yeu_cau SERIAL PRIMARY KEY,
    ma_phieu_kham INTEGER NOT NULL,
    ngay_yeu_cau TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    chan_doan_lam_sang TEXT,
    trang_thai VARCHAR(20) DEFAULT 'cho_thuc_hien',
    CONSTRAINT fk_yc_pk FOREIGN KEY (ma_phieu_kham) REFERENCES phieu_kham(ma_phieu_kham)
);

-- =============================================
-- 17. Tao bang Chi Tiet Yeu Cau CLS
-- =============================================
CREATE TABLE IF NOT EXISTS chi_tiet_yeu_cau_cls (
    ma_chi_tiet_yeu_cau SERIAL PRIMARY KEY,
    ma_yeu_cau INTEGER NOT NULL,
    ma_dich_vu INTEGER NOT NULL,
    CONSTRAINT fk_ctyc_yc FOREIGN KEY (ma_yeu_cau) REFERENCES yeu_cau_cls(ma_yeu_cau) ON DELETE CASCADE,
    CONSTRAINT fk_ctyc_dv FOREIGN KEY (ma_dich_vu) REFERENCES danh_muc_cls(ma_dich_vu)
);

-- =============================================
-- 18. Tao bang Ket Qua CLS
-- =============================================
CREATE TABLE IF NOT EXISTS ket_qua_cls (
    ma_ket_qua SERIAL PRIMARY KEY,
    ma_chi_tiet_yeu_cau INTEGER NOT NULL,
    ngay_thuc_hien TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ky_thuat_vien INTEGER,
    bac_si_doc_ket_qua INTEGER,
    ket_qua_mo_ta TEXT,
    ket_luan TEXT,
    duong_dan_anh TEXT,
    CONSTRAINT fk_kq_ctyc FOREIGN KEY (ma_chi_tiet_yeu_cau) REFERENCES chi_tiet_yeu_cau_cls(ma_chi_tiet_yeu_cau),
    CONSTRAINT fk_kq_ktv FOREIGN KEY (ky_thuat_vien) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- 19. Tao bang Nhap Xuat Chuyen Vien
-- =============================================
CREATE TABLE IF NOT EXISTS nhap_xuat_chuyen_vien (
    ma_ho_so SERIAL PRIMARY KEY,
    ma_tiep_nhan INTEGER NOT NULL,
    ngay_thuc_hien TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loai_ho_so VARCHAR(50),
    ly_do VARCHAR(255),
    hinh_thuc_chuyen VARCHAR(50),
    noi_chuyen_den VARCHAR(255),
    khoa_nhap INTEGER,
    phong_nhap VARCHAR(20),
    chan_doan_khi_ra_vien TEXT,
    tien_luong TEXT,
    ghi_chu TEXT,
    nguoi_duyet INTEGER,
    CONSTRAINT fk_nxc_tn FOREIGN KEY (ma_tiep_nhan) REFERENCES tiep_nhan(ma_tiep_nhan),
    CONSTRAINT fk_nxc_khoa FOREIGN KEY (khoa_nhap) REFERENCES khoa_phong(ma_khoa),
    CONSTRAINT fk_nxc_nv FOREIGN KEY (nguoi_duyet) REFERENCES nhan_vien(ma_nhan_vien)
);

-- =============================================
-- Cap nhat sequence
-- =============================================
SELECT setval('khoa_phong_ma_khoa_seq', (SELECT COALESCE(MAX(ma_khoa),0) FROM khoa_phong));
SELECT setval('nhan_vien_ma_nhan_vien_seq', (SELECT COALESCE(MAX(ma_nhan_vien),0) FROM nhan_vien));
SELECT setval('nhom_quyen_ma_nhom_seq', (SELECT COALESCE(MAX(ma_nhom),0) FROM nhom_quyen));
SELECT setval('tai_khoan_id_tai_khoan_seq', (SELECT COALESCE(MAX(id_tai_khoan),0) FROM tai_khoan));
