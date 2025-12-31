﻿-- =============================================
-- TẠO CƠ SỞ DỮ LIỆU QUẢN LÝ SINH VIÊN - ĐIỂM - LỚP HỌC
-- Dùng cho SQL Server (đã thay toàn bộ VARCHAR → NVARCHAR)
-- Chỉ cần paste 1 lần → F5 là xong!
-- =============================================

USE master
GO

-- Xóa CSDL nếu đã tồn tại
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'QuanLySinhVien')
    DROP DATABASE QuanLySinhVien
GO

-- Tạo lại CSDL mới + Collation tiếng Việt tốt nhất
CREATE DATABASE QuanLySinhVien
COLLATE Vietnamese_CI_AS
GO

USE QuanLySinhVien
GO

-- 1. Khoa
-- 1. Bảng Người dùng (thay thế bảng TaiKhoan)
CREATE TABLE NguoiDung (
    MaNguoiDung NVARCHAR(10) PRIMARY KEY,
    MatKhau NVARCHAR(255) NOT NULL,
    SDT NVARCHAR(15),
    Email NVARCHAR(100),
    Loai INT NOT NULL, -- 1: Admin, 2: Giảng viên, 3: Sinh viên
    DiaChi NVARCHAR(200),
    CONSTRAINT CHK_Loai CHECK (Loai IN (1, 2, 3))
)
GO
-- Bước 1: Xóa ràng buộc UNIQUE trên cột TaiKhoan
-- Tên ràng buộc có thể khác nhau tùy theo lần tạo bảng, 
-- nên dùng đoạn code sau để tự động tìm và xóa tất cả UNIQUE liên quan đến TaiKhoan

DECLARE @ConstraintName NVARCHAR(128)

SELECT @ConstraintName = name 
FROM sys.key_constraints 
WHERE parent_object_id = OBJECT_ID('NguoiDung') 
  AND type = 'UQ' 
  AND OBJECTPROPERTY(OBJECT_ID(name), 'IsSystemNamed') = 1  -- Thường là tên hệ thống
  AND EXISTS (
      SELECT 1 
      FROM sys.columns c 
      JOIN sys.index_columns ic ON c.object_id = ic.object_id AND c.column_id = ic.column_id
      JOIN sys.indexes i ON ic.object_id = i.object_id AND ic.index_id = i.index_id
      WHERE c.object_id = OBJECT_ID('NguoiDung') 
        AND c.name = 'TaiKhoan'
        AND i.name = @ConstraintName
  )

IF @ConstraintName IS NOT NULL
BEGIN
    EXEC('ALTER TABLE NguoiDung DROP CONSTRAINT [' + @ConstraintName + ']')
    PRINT 'Đã xóa ràng buộc UNIQUE: ' + @ConstraintName
END
ELSE
BEGIN
    PRINT 'Không tìm thấy ràng buộc UNIQUE trên cột TaiKhoan (hoặc đã xóa trước đó)'
END
GO

-- Bước 2: Xóa cột TaiKhoan
ALTER TABLE NguoiDung DROP CONSTRAINT UQ__NguoiDun__D5B8C7F029D3144A;
GO

ALTER TABLE NguoiDung DROP COLUMN TaiKhoan;
GO
-- Bước 3: Kiểm tra cấu trúc bảng sau khi sửa
EXEC sp_help 'NguoiDung';
-- Hoặc xem danh sách cột
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'NguoiDung'
ORDER BY ORDINAL_POSITION;
GO-- 2. Khoa
CREATE TABLE Khoa (
    maKhoa NVARCHAR(10) PRIMARY KEY,
    tenKhoa NVARCHAR(100) NOT NULL,
    sdt NVARCHAR(15),
    email NVARCHAR(100),
    TruongKhoa NVARCHAR(100)
)
GO

-- 3. Ngành
CREATE TABLE Nganh (
    maNganh NVARCHAR(10) PRIMARY KEY,
    tenNganh NVARCHAR(100) NOT NULL,
    maKhoa NVARCHAR(10) NOT NULL,
    trinhDoDaoTao NVARCHAR(50),
    soTinChi INT,
    FOREIGN KEY (maKhoa) REFERENCES Khoa(maKhoa)
)
GO

-- 4. Môn học
CREATE TABLE MonHoc (
    maMonHoc NVARCHAR(10) PRIMARY KEY,
    tenMonHoc NVARCHAR(100) NOT NULL,
    soTinChi INT NOT NULL,
    soTiet INT,
    thuTuUtien INT,
    maNganh NVARCHAR(10),
    FOREIGN KEY (maNganh) REFERENCES Nganh(maNganh)
)
GO

-- 5. Lớp hành chính
CREATE TABLE LopHanhChinh (
    MaLopHC NVARCHAR(10) PRIMARY KEY,
    TenLop NVARCHAR(50) NOT NULL,
    khoaHoc NVARCHAR(20),
    NganhHoc NVARCHAR(10) NOT NULL,
    SISO INT,
    FOREIGN KEY (NganhHoc) REFERENCES Nganh(maNganh)
)
GO

-- 6. Giảng viên (ĐÃ XÓA: sdt, email, DiaChi - lấy từ NguoiDung)
CREATE TABLE GiangVien (
    maGiangVien NVARCHAR(10) PRIMARY KEY,
    MaNguoiDung NVARCHAR(10) UNIQUE NOT NULL,
    TenGiangVien NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    NgaySinh DATE,
    TrinhDo NVARCHAR(50),
    Khoa NVARCHAR(10) NOT NULL,
    Mon NVARCHAR(100),
    FOREIGN KEY (Khoa) REFERENCES Khoa(maKhoa),
    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung)
)
GO

-- 7. Sinh viên (ĐÃ XÓA: sdt, email, DiaChi - lấy từ NguoiDung)
CREATE TABLE SinhVien (
    maSV NVARCHAR(10) PRIMARY KEY,
    MaNguoiDung NVARCHAR(10) UNIQUE NOT NULL,
    Hoten NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    NgaySinh DATE,
    NganhHoc NVARCHAR(10) NOT NULL,
    KhoaHoc NVARCHAR(20),
    MaLopHC NVARCHAR(10),
    TrangThai NVARCHAR(20),
    FOREIGN KEY (NganhHoc) REFERENCES Nganh(maNganh),
    FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    FOREIGN KEY (MaLopHC) REFERENCES LopHanhChinh(MaLopHC) -- ĐÃ THÊM KHÓA NGOẠI
)
GO

-- 8. Lớp học phần (ĐÃ SỬA: GiangVienPhuTrach từ text sang khóa ngoại)
CREATE TABLE LopHocPhan (
    maLopHP NVARCHAR(10) PRIMARY KEY,
    tenLop NVARCHAR(50),
    MaLopHocPhan NVARCHAR(20),
    MaMonHoc NVARCHAR(10) NOT NULL,
    maGiangVien NVARCHAR(10) NOT NULL, -- ĐÃ ĐỔI TÊN từ GiangVienPhuTrach
    ThoigianMo DATE,
    thoigianDong DATE,
    soLuongSinhVien INT,
    thuTuUuTien INT,
    FOREIGN KEY (MaMonHoc) REFERENCES MonHoc(maMonHoc),
    FOREIGN KEY (maGiangVien) REFERENCES GiangVien(maGiangVien) -- ĐÃ THÊM KHÓA NGOẠI
)
GO

-- 9. Lịch học (ĐÃ SỬA: GiaoThi không cần thiết, đã xóa)
CREATE TABLE LichHoc (
    maLichHoc NVARCHAR(10) PRIMARY KEY,
    maLopPhan NVARCHAR(10) NOT NULL,
    NgayHoc DATE,
    soTiet INT,
    phongHoc NVARCHAR(20),
    FOREIGN KEY (maLopPhan) REFERENCES LopHocPhan(maLopHP)
)
GO

-- 10. Lịch thi
CREATE TABLE LichThi (
    maLichThi NVARCHAR(10) PRIMARY KEY,
    MaLopPhan NVARCHAR(10) NOT NULL,
    NgayThi DATE,
    gioThi TIME,
    maPhong NVARCHAR(20),
    phongHoc NVARCHAR(20),
    hinhThucThi NVARCHAR(50),
    GiamThi NVARCHAR(100), -- Tạm giữ dạng text, nên tách bảng riêng sau
    FOREIGN KEY (MaLopPhan) REFERENCES LopHocPhan(maLopHP)
)
GO

-- 11. Phòng học
CREATE TABLE PhongHoc (
    maPhongHoc NVARCHAR(10) PRIMARY KEY,
    TenPhong NVARCHAR(50),
    sucChua INT,
    trangThai NVARCHAR(20)
)
GO

-- 12. Đăng ký học phần (ĐÃ SỬA: liên kết với LopHocPhan thay vì MonHoc)
CREATE TABLE DangKyHocPhan (
    maSV NVARCHAR(10),
    maLopHP NVARCHAR(10), -- ĐÃ ĐỔI từ maMonHoc
    ngayDK DATE,
    TrangThaiDK NVARCHAR(20),
    PRIMARY KEY (maSV, maLopHP),
    FOREIGN KEY (maSV) REFERENCES SinhVien(maSV),
    FOREIGN KEY (maLopHP) REFERENCES LopHocPhan(maLopHP) -- ĐÃ SỬA từ MonHoc
)
GO

-- 13. Đầu điểm (Giữa kỳ, Cuối kỳ, BT, ...)
CREATE TABLE DauDiem (
    MaDD NVARCHAR(10) PRIMARY KEY,
    TenDD NVARCHAR(50) NOT NULL,
    HeSoDiem FLOAT,
    loaiDiem NVARCHAR(50),
    moTa NVARCHAR(200)
)
GO

-- 14. Bảng điểm chi tiết (ĐÃ SỬA: thêm maLopHP để rõ ràng hơn)
CREATE TABLE BangDiem (
    MaBD NVARCHAR(10) PRIMARY KEY,
    MaSinhVien NVARCHAR(10) NOT NULL,
    MaMonHoc NVARCHAR(10) NOT NULL,
    maLopHP NVARCHAR(10), -- THÊM MỚI để biết điểm của lớp học phần nào
    MaDD NVARCHAR(10) NOT NULL,
    Diem FLOAT,
    FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(maSV),
    FOREIGN KEY (MaMonHoc) REFERENCES MonHoc(maMonHoc),
    FOREIGN KEY (maLopHP) REFERENCES LopHocPhan(maLopHP), -- THÊM KHÓA NGOẠI
    FOREIGN KEY (MaDD) REFERENCES DauDiem(MaDD)
)
GO

-- 15. Điểm danh
CREATE TABLE DiemDanh (
    maDiemDanh NVARCHAR(10) PRIMARY KEY,
    NgayDiemDanh DATE,
    maSinhVien NVARCHAR(10) NOT NULL,
    maLichHoc NVARCHAR(10) NOT NULL,
    trangThai NVARCHAR(20), -- Có mặt / Vắng / Nghỉ phép
    FOREIGN KEY (maSinhVien) REFERENCES SinhVien(maSV),
    FOREIGN KEY (maLichHoc) REFERENCES LichHoc(maLichHoc)
)
GO

INSERT INTO NguoiDung VALUES
('ND01','123456','0901000001','gv01@edu.vn',2,N'Hà Nội'),
('ND02','123456','0901000002','gv02@edu.vn',2,N'Hà Nội'),
('ND03','123456','0901000003','gv03@edu.vn',2,N'Hà Nội'),
('ND04','123456','0901000004','gv04@edu.vn',2,N'Hà Nội'),
('ND05','123456','0901000005','gv05@edu.vn',2,N'Hà Nội'),
('ND06','123456','0901000006','gv06@edu.vn',2,N'Hà Nội'),
('ND07','123456','0901000007','gv07@edu.vn',2,N'Hà Nội'),
('ND08','123456','0901000008','gv08@edu.vn',2,N'Hà Nội'),
('ND09','123456','0901000009','gv09@edu.vn',2,N'Hà Nội'),
('ND10','123456','0901000010','gv10@edu.vn',2,N'Hà Nội'),

('ND11','123456','0911000001','sv01@edu.vn',3,N'Hà Nội'),
('ND12','123456','0911000002','sv02@edu.vn',3,N'Hà Nội'),
('ND13','123456','0911000003','sv03@edu.vn',3,N'Hà Nội'),
('ND14','123456','0911000004','sv04@edu.vn',3,N'Hà Nội'),
('ND15','123456','0911000005','sv05@edu.vn',3,N'Hà Nội'),
('ND16','123456','0911000006','sv06@edu.vn',3,N'Hà Nội'),
('ND17','123456','0911000007','sv07@edu.vn',3,N'Hà Nội'),
('ND18','123456','0911000008','sv08@edu.vn',3,N'Hà Nội'),
('ND19','123456','0911000009','sv09@edu.vn',3,N'Hà Nội'),
('ND20','123456','0911000010','sv10@edu.vn',3,N'Hà Nội');


INSERT INTO Khoa VALUES
('K01', N'Công nghệ thông tin', '0123456789', 'cntt@edu.vn', N'Nguyễn Văn A'),
('K02', N'Kinh tế', '0123456790', 'kt@edu.vn', N'Trần Văn B'),
('K03', N'Cơ khí', '0123456791', 'ck@edu.vn', N'Lê Văn C'),
('K04', N'Điện - Điện tử', '0123456792', 'ddt@edu.vn', N'Phạm Văn D'),
('K05', N'Xây dựng', '0123456793', 'xd@edu.vn', N'Hoàng Văn E'),
('K06', N'Ngoại ngữ', '0123456794', 'nn@edu.vn', N'Vũ Văn F'),
('K07', N'Du lịch', '0123456795', 'dl@edu.vn', N'Đặng Văn G'),
('K08', N'Luật', '0123456796', 'luat@edu.vn', N'Bùi Văn H'),
('K09', N'Y dược', '0123456797', 'yd@edu.vn', N'Ngô Văn I'),
('K10', N'Nông nghiệp', '0123456798', 'nnong@edu.vn', N'Doãn Văn K');

INSERT INTO Nganh VALUES
('N01', N'CNTT', 'K01', N'Đại học', 140),
('N02', N'Khoa học máy tính', 'K01', N'Đại học', 145),
('N03', N'Kế toán', 'K02', N'Đại học', 135),
('N04', N'Quản trị kinh doanh', 'K02', N'Đại học', 140),
('N05', N'Cơ khí chế tạo', 'K03', N'Cao đẳng', 120),
('N06', N'Điện công nghiệp', 'K04', N'Cao đẳng', 120),
('N07', N'Xây dựng dân dụng', 'K05', N'Đại học', 140),
('N08', N'Tiếng Anh', 'K06', N'Đại học', 130),
('N09', N'Du lịch lữ hành', 'K07', N'Cao đẳng', 120),
('N10', N'Luật kinh tế', 'K08', N'Đại học', 135);

INSERT INTO MonHoc VALUES
('MH01', N'Lập trình C#', 3, 45, 1, 'N01'),
('MH02', N'Cơ sở dữ liệu', 3, 45, 2, 'N01'),
('MH03', N'Java nâng cao', 3, 45, 3, 'N02'),
('MH04', N'Kế toán tài chính', 3, 45, 1, 'N03'),
('MH05', N'Marketing căn bản', 3, 45, 1, 'N04'),
('MH06', N'Cơ khí đại cương', 3, 45, 1, 'N05'),
('MH07', N'Điện cơ bản', 3, 45, 1, 'N06'),
('MH08', N'Kỹ thuật xây dựng', 3, 45, 1, 'N07'),
('MH09', N'Tiếng Anh 1', 3, 45, 1, 'N08'),
('MH10', N'Luật thương mại', 3, 45, 1, 'N10');

INSERT INTO LopHanhChinh VALUES
('LHC01', 'CNTT01', '2022', 'N01', 50),
('LHC02', 'CNTT02', '2022', 'N01', 48),
('LHC03', 'KT01', '2022', 'N03', 45),
('LHC04', 'QTKD01', '2022', 'N04', 50),
('LHC05', 'CK01', '2022', 'N05', 40),
('LHC06', 'DD01', '2022', 'N06', 42),
('LHC07', 'XD01', '2022', 'N07', 46),
('LHC08', 'TA01', '2022', 'N08', 50),
('LHC09', 'DL01', '2022', 'N09', 38),
('LHC10', 'LUAT01', '2022', 'N10', 44);

INSERT INTO GiangVien VALUES
('GV01','ND01',N'Nguyễn Văn A',N'Nam','1980-01-01',N'TS','K01',N'C#'),
('GV02','ND02',N'Trần Văn B',N'Nam','1982-02-02',N'TS','K01',N'Java'),
('GV03','ND03',N'Lê Văn C',N'Nam','1981-03-03',N'ThS','K02',N'Kế toán'),
('GV04','ND04',N'Phạm Văn D',N'Nam','1983-04-04',N'ThS','K03',N'Cơ khí'),
('GV05','ND05',N'Hoàng Văn E',N'Nam','1984-05-05',N'ThS','K04',N'Điện'),
('GV06','ND06',N'Vũ Văn F',N'Nam','1985-06-06',N'ThS','K05',N'Xây dựng'),
('GV07','ND07',N'Đặng Văn G',N'Nam','1986-07-07',N'ThS','K06',N'Anh văn'),
('GV08','ND08',N'Bùi Văn H',N'Nữ','1987-08-08',N'ThS','K07',N'Du lịch'),
('GV09','ND09',N'Ngô Văn I',N'Nam','1988-09-09',N'ThS','K08',N'Luật'),
('GV10','ND10',N'Doãn Văn K',N'Nam','1989-10-10',N'ThS','K01',N'CSDL');

INSERT INTO SinhVien VALUES
('SV01','ND11',N'Nguyễn A',N'Nam','2004-01-01','N01','2022','LHC01',N'Đang học'),
('SV02','ND12',N'Trần B',N'Nữ','2004-02-02','N01','2022','LHC01',N'Đang học'),
('SV03','ND13',N'Lê C',N'Nam','2004-03-03','N02','2022','LHC02',N'Đang học'),
('SV04','ND14',N'Phạm D',N'Nữ','2004-04-04','N03','2022','LHC03',N'Đang học'),
('SV05','ND15',N'Hoàng E',N'Nam','2004-05-05','N04','2022','LHC04',N'Đang học'),
('SV06','ND16',N'Vũ F',N'Nam','2004-06-06','N05','2022','LHC05',N'Đang học'),
('SV07','ND17',N'Đặng G',N'Nữ','2004-07-07','N06','2022','LHC06',N'Đang học'),
('SV08','ND18',N'Bùi H',N'Nữ','2004-08-08','N07','2022','LHC07',N'Đang học'),
('SV09','ND19',N'Ngô I',N'Nam','2004-09-09','N08','2022','LHC08',N'Đang học'),
('SV10','ND20',N'Doãn K',N'Nam','2004-10-10','N10','2022','LHC10',N'Đang học');

INSERT INTO LopHocPhan VALUES
('LHP01','C#01','HP01','MH01','GV01','2024-01-01','2024-05-01',50,1),
('LHP02','CSDL01','HP02','MH02','GV10','2024-01-01','2024-05-01',50,1),
('LHP03','Java01','HP03','MH03','GV02','2024-01-01','2024-05-01',45,1),
('LHP04','KT01','HP04','MH04','GV03','2024-01-01','2024-05-01',45,1),
('LHP05','MK01','HP05','MH05','GV04','2024-01-01','2024-05-01',45,1),
('LHP06','CK01','HP06','MH06','GV05','2024-01-01','2024-05-01',40,1),
('LHP07','DD01','HP07','MH07','GV06','2024-01-01','2024-05-01',40,1),
('LHP08','XD01','HP08','MH08','GV07','2024-01-01','2024-05-01',45,1),
('LHP09','TA01','HP09','MH09','GV08','2024-01-01','2024-05-01',50,1),
('LHP10','LUAT01','HP10','MH10','GV09','2024-01-01','2024-05-01',44,1);

INSERT INTO DauDiem VALUES
('DD01',N'Chuyên cần',0.1,N'Thường xuyên',N'Điểm danh'),
('DD02',N'Bài tập',0.2,N'Thường xuyên',N'BT'),
('DD03',N'Giữa kỳ',0.3,N'Định kỳ',N'GK'),
('DD04',N'Cuối kỳ',0.4,N'Định kỳ',N'CK'),
('DD05',N'Thực hành',0.2,N'Thực hành',N'TH'),
('DD06',N'Vấn đáp',0.2,N'Vấn đáp',N'VD'),
('DD07',N'Tiểu luận',0.3,N'TL',N'TL'),
('DD08',N'Quiz',0.1,N'Quiz',N'Quiz'),
('DD09',N'Project',0.4,N'DA',N'DA'),
('DD10',N'Lab',0.2,N'Lab',N'Lab');

INSERT INTO PhongHoc VALUES
('P01',N'Phòng A1',50,N'Trống'),
('P02',N'Phòng A2',45,N'Trống'),
('P03',N'Phòng B1',40,N'Trống'),
('P04',N'Phòng B2',35,N'Trống'),
('P05',N'Phòng C1',60,N'Trống'),
('P06',N'Phòng C2',55,N'Trống'),
('P07',N'Phòng D1',30,N'Trống'),
('P08',N'Phòng D2',25,N'Trống'),
('P09',N'Phòng E1',70,N'Trống'),
('P10',N'Phòng E2',65,N'Trống');

INSERT INTO LichHoc VALUES
('LH01','LHP01','2024-01-10',3,'P01'),
('LH02','LHP02','2024-01-11',3,'P02'),
('LH03','LHP03','2024-01-12',3,'P03'),
('LH04','LHP04','2024-01-13',3,'P04'),
('LH05','LHP05','2024-01-14',3,'P05'),
('LH06','LHP06','2024-01-15',3,'P06'),
('LH07','LHP07','2024-01-16',3,'P07'),
('LH08','LHP08','2024-01-17',3,'P08'),
('LH09','LHP09','2024-01-18',3,'P09'),
('LH10','LHP10','2024-01-19',3,'P10');

INSERT INTO LichThi VALUES
('LT01','LHP01','2024-05-10','08:00','P01','Phòng A1',N'Tự luận',N'GV01'),
('LT02','LHP02','2024-05-11','08:00','P02','Phòng A2',N'Trắc nghiệm',N'GV10'),
('LT03','LHP03','2024-05-12','08:00','P03','Phòng B1',N'Tự luận',N'GV02'),
('LT04','LHP04','2024-05-13','08:00','P04','Phòng B2',N'Tự luận',N'GV03'),
('LT05','LHP05','2024-05-14','08:00','P05','Phòng C1',N'Trắc nghiệm',N'GV04'),
('LT06','LHP06','2024-05-15','08:00','P06','Phòng C2',N'Tự luận',N'GV05'),
('LT07','LHP07','2024-05-16','08:00','P07','Phòng D1',N'Trắc nghiệm',N'GV06'),
('LT08','LHP08','2024-05-17','08:00','P08','Phòng D2',N'Tự luận',N'GV07'),
('LT09','LHP09','2024-05-18','08:00','P09','Phòng E1',N'Trắc nghiệm',N'GV08'),
('LT10','LHP10','2024-05-19','08:00','P10','Phòng E2',N'Tự luận',N'GV09');

INSERT INTO DangKyHocPhan VALUES
('SV01','LHP01','2024-01-05',N'Đã đăng ký'),
('SV02','LHP01','2024-01-05',N'Đã đăng ký'),
('SV03','LHP02','2024-01-05',N'Đã đăng ký'),
('SV04','LHP03','2024-01-05',N'Đã đăng ký'),
('SV05','LHP04','2024-01-05',N'Đã đăng ký'),
('SV06','LHP05','2024-01-05',N'Đã đăng ký'),
('SV07','LHP06','2024-01-05',N'Đã đăng ký'),
('SV08','LHP07','2024-01-05',N'Đã đăng ký'),
('SV09','LHP08','2024-01-05',N'Đã đăng ký'),
('SV10','LHP09','2024-01-05',N'Đã đăng ký');

INSERT INTO BangDiem VALUES
('BD01','SV01','MH01','LHP01','DD01',8.5),
('BD02','SV02','MH01','LHP01','DD02',7.5),
('BD03','SV03','MH02','LHP02','DD03',8.0),
('BD04','SV04','MH03','LHP03','DD04',6.5),
('BD05','SV05','MH04','LHP04','DD01',7.0),
('BD06','SV06','MH05','LHP05','DD02',8.2),
('BD07','SV07','MH06','LHP06','DD03',6.8),
('BD08','SV08','MH07','LHP07','DD04',7.9),
('BD09','SV09','MH08','LHP08','DD01',8.1),
('BD10','SV10','MH09','LHP09','DD02',7.4);

INSERT INTO DiemDanh VALUES
('DDAN01','2024-01-10','SV01','LH01',N'Có mặt'),
('DDAN02','2024-01-10','SV02','LH01',N'Có mặt'),
('DDAN03','2024-01-11','SV03','LH02',N'Vắng'),
('DDAN04','2024-01-12','SV04','LH03',N'Có mặt'),
('DDAN05','2024-01-13','SV05','LH04',N'Có mặt'),
('DDAN06','2024-01-14','SV06','LH05',N'Nghỉ phép'),
('DDAN07','2024-01-15','SV07','LH06',N'Có mặt'),
('DDAN08','2024-01-16','SV08','LH07',N'Có mặt'),
('DDAN09','2024-01-17','SV09','LH08',N'Vắng'),
('DDAN10','2024-01-18','SV10','LH09',N'Có mặt');






-- =============================================
-- DỮ LIỆU MẪU (chạy thử ngay được luôn)
-- =============================================

INSERT INTO Khoa VALUES 
('CNTT', N'Công nghệ Thông tin', '028 3899 1234', 'cntt@hcmute.edu.vn', N'PGS.TS Nguyễn Văn A'),
('KT', N'Kỹ thuật Điện - Điện tử', '028 3899 5678', 'ktdt@hcmute.edu.vn', N'TS Trần Thị B')
GO

INSERT INTO Nganh VALUES 
('7480201', N'Công nghệ thông tin', 'CNTT', N'Đại học chính quy', 140),
('7520201', N'Kỹ thuật điện', 'KT', N'Đại học chính quy', 135)
GO

INSERT INTO MonHoc VALUES 
('INT1001', N'Lập trình C', 3, 60, 1, '7480201'),
('INT2008', N'Cơ sở dữ liệu', 4, 75, 3, '7480201'),
('ELE1001', N'Mạch điện', 3, 60, 1, '7520201')
GO

INSERT INTO LopHanhChinh VALUES 
('21DTH1', N'21DTH1 - CNTT', 'K2021', '7480201', 65)
GO

INSERT INTO SinhVien VALUES 
('21133001', N'Nguyễn Văn An', N'Nam', '2003-05-15', '7480201', 'K2021', '21DTH1', '0901234567', 'an.nv21133001@hcmute.edu.vn', N'Quận 9, TP.HCM', N'Đang học'),
('21133002', N'Trần Thị Bé', N'Nữ', '2003-08-20', '7480201', 'K2021', '21DTH1', '0909876543', 'be.tt21133002@hcmute.edu.vn', N'Bình Thạnh, TP.HCM', N'Đang học')
GO

INSERT INTO GiangVien VALUES 
('GV001', N'Lê Văn Cường', N'Nam', '1980-03-10', N'Tiến sĩ', 'CNTT', N'Cơ sở dữ liệu', '0912345678', 'cuong.lv@hcmute.edu.vn', N'Quận 1, TP.HCM')
GO

INSERT INTO DauDiem VALUES 
('DD01', N'Giữa kỳ', 0.4, N'Giữa kỳ', N'Điểm giữa kỳ'),
('DD02', N'Cuối kỳ', 0.6, N'Cuối kỳ', N'Điểm thi cuối kỳ')
GO

INSERT INTO BangDiem VALUES 
('BD001', '21133001', 'INT2008', 'DD01', 8.5),
('BD002', '21133001', 'INT2008', 'DD02', 7.8),
('BD003', '21133002', 'INT2008', 'DD01', 9.0),
('BD004', '21133002', 'INT2008', 'DD02', 8.5)
GO

PRINT N'=== TẠO CƠ SỞ DỮ LIỆU THÀNH CÔNG! ==='
PRINT N'   Tên CSDL: QuanLySinhVien'
PRINT N'   Hỗ trợ đầy đủ tiếng Việt có dấu'
PRINT N'   Đã chèn sẵn dữ liệu mẫu để test ngay'
GO
use QuanLySinhVien
-- ============================================
-- PROCEDURES CHO BẢNG NGƯỜI DÙNG
-- ============================================

-- Thêm người dùng
-- ============================================
-- PROCEDURES CHO BẢNG KHOA
-- ============================================
-- Thêm khoa
CREATE PROCEDURE sp_ThemKhoa
    @MaKhoa NVARCHAR(10),
    @TenKhoa NVARCHAR(100),
    @SDT NVARCHAR(15) = NULL,
    @Email NVARCHAR(100) = NULL,
    @TruongKhoa NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Khoa WHERE maKhoa = @MaKhoa)
        BEGIN
            SET @Result = 1; -- Mã khoa đã tồn tại
            RETURN;
        END
        INSERT INTO Khoa (maKhoa, tenKhoa, sdt, email, TruongKhoa)
        VALUES (@MaKhoa, @TenKhoa, @SDT, @Email, @TruongKhoa);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa khoa
CREATE PROCEDURE sp_SuaKhoa
    @MaKhoa NVARCHAR(10),
    @TenKhoa NVARCHAR(100) = NULL,
    @SDT NVARCHAR(15) = NULL,
    @Email NVARCHAR(100) = NULL,
    @TruongKhoa NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Khoa WHERE maKhoa = @MaKhoa)
        BEGIN
            SET @Result = 1; -- Mã khoa không tồn tại
            RETURN;
        END
        UPDATE Khoa
        SET
            tenKhoa = COALESCE(@TenKhoa, tenKhoa),
            sdt = COALESCE(@SDT, sdt),
            email = COALESCE(@Email, email),
            TruongKhoa = COALESCE(@TruongKhoa, TruongKhoa)
        WHERE maKhoa = @MaKhoa;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa khoa
CREATE PROCEDURE sp_XoaKhoa
    @MaKhoa NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Khoa WHERE maKhoa = @MaKhoa)
        BEGIN
            SET @Result = 1; -- Mã khoa không tồn tại
            RETURN;
        END
        DELETE FROM Khoa WHERE maKhoa = @MaKhoa;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả khoa
CREATE PROCEDURE sp_GetAllKhoa
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maKhoa, tenKhoa, sdt, email, TruongKhoa
        FROM Khoa
        ORDER BY maKhoa;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Khoa: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm khoa
CREATE PROCEDURE sp_SearchKhoa
    @MaKhoa NVARCHAR(10) = NULL,
    @TenKhoa NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maKhoa, tenKhoa, sdt, email, TruongKhoa
        FROM Khoa
        WHERE (@MaKhoa IS NULL OR maKhoa LIKE '%' + @MaKhoa + '%')
          AND (@TenKhoa IS NULL OR tenKhoa LIKE '%' + @TenKhoa + '%')
        ORDER BY maKhoa;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Khoa: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG SINH VIÊN
-- ============================================
-- Thêm sinh viên
CREATE PROCEDURE sp_ThemSinhVien
    @MaSV NVARCHAR(10),
    @MaNguoiDung NVARCHAR(10),
    @Hoten NVARCHAR(100),
    @GioiTinh NVARCHAR(10) = NULL,
    @NgaySinh DATE = NULL,
    @NganhHoc NVARCHAR(10),
    @KhoaHoc NVARCHAR(20) = NULL,
    @MaLopHC NVARCHAR(10) = NULL,
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSV)
        BEGIN
            SET @Result = 1; -- Mã sinh viên đã tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 2; -- Người dùng không tồn tại
            RETURN;
        END
        IF EXISTS (SELECT 1 FROM SinhVien WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 3; -- Người dùng đã được gán cho sinh viên khác
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM Nganh WHERE maNganh = @NganhHoc)
        BEGIN
            SET @Result = 4; -- Ngành không tồn tại
            RETURN;
        END
        IF @MaLopHC IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHanhChinh WHERE MaLopHC = @MaLopHC)
        BEGIN
            SET @Result = 5; -- Lớp hành chính không tồn tại
            RETURN;
        END
        INSERT INTO SinhVien (maSV, MaNguoiDung, Hoten, GioiTinh, NgaySinh, NganhHoc, KhoaHoc, MaLopHC, TrangThai)
        VALUES (@MaSV, @MaNguoiDung, @Hoten, @GioiTinh, @NgaySinh, @NganhHoc, @KhoaHoc, @MaLopHC, @TrangThai);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa sinh viên
CREATE PROCEDURE sp_SuaSinhVien
    @MaSV NVARCHAR(10),
    @MaNguoiDung NVARCHAR(10) = NULL,
    @Hoten NVARCHAR(100) = NULL,
    @GioiTinh NVARCHAR(10) = NULL,
    @NgaySinh DATE = NULL,
    @NganhHoc NVARCHAR(10) = NULL,
    @KhoaHoc NVARCHAR(20) = NULL,
    @MaLopHC NVARCHAR(10) = NULL,
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSV)
        BEGIN
            SET @Result = 1; -- Mã sinh viên không tồn tại
            RETURN;
        END
        IF @MaNguoiDung IS NOT NULL
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
            BEGIN
                SET @Result = 2; -- Người dùng không tồn tại
                RETURN;
            END
            IF EXISTS (SELECT 1 FROM SinhVien WHERE MaNguoiDung = @MaNguoiDung AND maSV != @MaSV)
            BEGIN
                SET @Result = 3; -- Người dùng đã được gán cho sinh viên khác
                RETURN;
            END
        END
        IF @NganhHoc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Nganh WHERE maNganh = @NganhHoc)
        BEGIN
            SET @Result = 4; -- Ngành không tồn tại
            RETURN;
        END
        IF @MaLopHC IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHanhChinh WHERE MaLopHC = @MaLopHC)
        BEGIN
            SET @Result = 5; -- Lớp hành chính không tồn tại
            RETURN;
        END
        UPDATE SinhVien
        SET
            MaNguoiDung = COALESCE(@MaNguoiDung, MaNguoiDung),
            Hoten = COALESCE(@Hoten, Hoten),
            GioiTinh = COALESCE(@GioiTinh, GioiTinh),
            NgaySinh = COALESCE(@NgaySinh, NgaySinh),
            NganhHoc = COALESCE(@NganhHoc, NganhHoc),
            KhoaHoc = COALESCE(@KhoaHoc, KhoaHoc),
            MaLopHC = COALESCE(@MaLopHC, MaLopHC),
            TrangThai = COALESCE(@TrangThai, TrangThai)
        WHERE maSV = @MaSV;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa sinh viên
CREATE PROCEDURE sp_XoaSinhVien
    @MaSV NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSV)
        BEGIN
            SET @Result = 1; -- Mã sinh viên không tồn tại
            RETURN;
        END
        DELETE FROM SinhVien WHERE maSV = @MaSV;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả sinh viên
CREATE PROCEDURE sp_GetAllSinhVien
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maSV, MaNguoiDung, Hoten, GioiTinh, NgaySinh, NganhHoc, KhoaHoc, MaLopHC, TrangThai
        FROM SinhVien
        ORDER BY maSV;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Sinh viên: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm sinh viên
CREATE PROCEDURE sp_SearchSinhVien
    @MaSV NVARCHAR(10) = NULL,
    @Hoten NVARCHAR(100) = NULL,
    @NganhHoc NVARCHAR(10) = NULL,
    @MaLopHC NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maSV, MaNguoiDung, Hoten, GioiTinh, NgaySinh, NganhHoc, KhoaHoc, MaLopHC, TrangThai
        FROM SinhVien
        WHERE (@MaSV IS NULL OR maSV LIKE '%' + @MaSV + '%')
          AND (@Hoten IS NULL OR Hoten LIKE '%' + @Hoten + '%')
          AND (@NganhHoc IS NULL OR NganhHoc = @NganhHoc)
          AND (@MaLopHC IS NULL OR MaLopHC = @MaLopHC)
        ORDER BY maSV;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Sinh viên: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO
CREATE PROCEDURE sp_ThemNguoiDung
    @MaNguoiDung NVARCHAR(10),
    @TaiKhoan NVARCHAR(50),
    @MatKhau NVARCHAR(255),
    @SDT NVARCHAR(15) = NULL,
    @Email NVARCHAR(100) = NULL,
    @Loai INT,
    @DiaChi NVARCHAR(200) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 1; -- Mã người dùng đã tồn tại
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM NguoiDung WHERE TaiKhoan = @TaiKhoan)
        BEGIN
            SET @Result = 2; -- Tài khoản đã tồn tại
            RETURN;
        END

        IF @Loai NOT IN (1, 2, 3)
        BEGIN
            SET @Result = 3; -- Loại người dùng không hợp lệ
            RETURN;
        END

        INSERT INTO NguoiDung (MaNguoiDung, TaiKhoan, MatKhau, SDT, Email, Loai, DiaChi)
        VALUES (@MaNguoiDung, @TaiKhoan, @MatKhau, @SDT, @Email, @Loai, @DiaChi);

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa người dùng
CREATE PROCEDURE sp_SuaNguoiDung
    @MaNguoiDung NVARCHAR(10),
    @TaiKhoan NVARCHAR(50) = NULL,
    @MatKhau NVARCHAR(255) = NULL,
    @SDT NVARCHAR(15) = NULL,
    @Email NVARCHAR(100) = NULL,
    @Loai INT = NULL,
    @DiaChi NVARCHAR(200) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 1; -- Mã người dùng không tồn tại
            RETURN;
        END

        IF @TaiKhoan IS NOT NULL AND EXISTS (SELECT 1 FROM NguoiDung WHERE TaiKhoan = @TaiKhoan AND MaNguoiDung != @MaNguoiDung)
        BEGIN
            SET @Result = 2; -- Tài khoản đã tồn tại
            RETURN;
        END

        IF @Loai IS NOT NULL AND @Loai NOT IN (1, 2, 3)
        BEGIN
            SET @Result = 3; -- Loại người dùng không hợp lệ
            RETURN;
        END

        UPDATE NguoiDung
        SET 
            TaiKhoan = COALESCE(@TaiKhoan, TaiKhoan),
            MatKhau = COALESCE(@MatKhau, MatKhau),
            SDT = COALESCE(@SDT, SDT),
            Email = COALESCE(@Email, Email),
            Loai = COALESCE(@Loai, Loai),
            DiaChi = COALESCE(@DiaChi, DiaChi)
        WHERE MaNguoiDung = @MaNguoiDung;

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa người dùng
CREATE PROCEDURE sp_XoaNguoiDung
    @MaNguoiDung NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 1; -- Mã người dùng không tồn tại
            RETURN;
        END

        DELETE FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả người dùng
CREATE PROCEDURE sp_GetAllNguoiDung
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaNguoiDung, TaiKhoan, SDT, Email, Loai, DiaChi
        FROM NguoiDung
        ORDER BY MaNguoiDung;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu NguoiDung: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO
use QuanLySinhVien
-- Tìm kiếm người dùng
ALTER PROCEDURE sp_SearchNguoiDung
    @MaNguoiDung NVARCHAR(10) = NULL,
    @TaiKhoan     NVARCHAR(50) = NULL,
    @MatKhau      NVARCHAR(255) = NULL,
    @SDT          NVARCHAR(15) = NULL,
    @Email        NVARCHAR(100) = NULL,
    @Loai         INT = 0,
    @DiaChi       NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT 
            MaNguoiDung,
            
            SDT,
            Email,
            Loai,
            DiaChi
        FROM NguoiDung
        WHERE 
            (@MaNguoiDung IS NULL OR MaNguoiDung LIKE '%' + @MaNguoiDung + '%')
          
          AND (@MatKhau      IS NULL OR MatKhau      = @MatKhau)
          AND (@SDT          IS NULL OR SDT          LIKE '%' + @SDT + '%')
          AND (@Email        IS NULL OR Email        LIKE '%' + @Email + '%')
          AND (@Loai = 0 OR Loai         = @Loai)
          AND (@DiaChi       IS NULL OR DiaChi       LIKE '%' + @DiaChi + '%')
        ORDER BY MaNguoiDung;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm NguoiDung: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO
-- ============================================
-- PROCEDURES CHO BẢNG NGÀNH
-- ============================================

-- Thêm ngành
CREATE PROCEDURE sp_ThemNganh
    @MaNganh NVARCHAR(10),
    @TenNganh NVARCHAR(100),
    @MaKhoa NVARCHAR(10),
    @TrinhDoDaoTao NVARCHAR(50) = NULL,
    @SoTinChi INT = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @MaNganh)
        BEGIN
            SET @Result = 1; -- Mã ngành đã tồn tại
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoa = @MaKhoa)
        BEGIN
            SET @Result = 2; -- Khoa không tồn tại
            RETURN;
        END

        INSERT INTO Nganh (MaNganh, TenNganh, MaKhoa, TrinhDoDaoTao, SoTinChi)
        VALUES (@MaNganh, @TenNganh, @MaKhoa, @TrinhDoDaoTao, @SoTinChi);

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa ngành
CREATE PROCEDURE sp_SuaNganh
    @MaNganh NVARCHAR(10),
    @TenNganh NVARCHAR(100) = NULL,
    @MaKhoa NVARCHAR(10) = NULL,
    @TrinhDoDaoTao NVARCHAR(50) = NULL,
    @SoTinChi INT = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @MaNganh)
        BEGIN
            SET @Result = 1; -- Mã ngành không tồn tại
            RETURN;
        END

        IF @MaKhoa IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoa = @MaKhoa)
        BEGIN
            SET @Result = 2; -- Khoa không tồn tại
            RETURN;
        END

        UPDATE Nganh
        SET 
            TenNganh = COALESCE(@TenNganh, TenNganh),
            MaKhoa = COALESCE(@MaKhoa, MaKhoa),
            TrinhDoDaoTao = COALESCE(@TrinhDoDaoTao, TrinhDoDaoTao),
            SoTinChi = COALESCE(@SoTinChi, SoTinChi)
        WHERE MaNganh = @MaNganh;

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa ngành
CREATE PROCEDURE sp_XoaNganh
    @MaNganh NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @MaNganh)
        BEGIN
            SET @Result = 1; -- Mã ngành không tồn tại
            RETURN;
        END

        DELETE FROM Nganh WHERE MaNganh = @MaNganh;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả ngành
CREATE PROCEDURE sp_GetAllNganh
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaNganh, TenNganh, MaKhoa, TrinhDoDaoTao, SoTinChi
        FROM Nganh
        ORDER BY MaNganh;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Ngành: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm ngành
CREATE PROCEDURE sp_SearchNganh
    @MaNganh NVARCHAR(10) = NULL,
    @TenNganh NVARCHAR(100) = NULL,
    @MaKhoa NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaNganh, TenNganh, MaKhoa, TrinhDoDaoTao, SoTinChi
        FROM Nganh
        WHERE (@MaNganh IS NULL OR MaNganh LIKE '%' + @MaNganh + '%')
          AND (@TenNganh IS NULL OR TenNganh LIKE '%' + @TenNganh + '%')
          AND (@MaKhoa IS NULL OR MaKhoa = @MaKhoa)
        ORDER BY MaNganh;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Ngành: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG MÔN HỌC
-- ============================================

-- Thêm môn học
CREATE PROCEDURE sp_ThemMonHoc
    @MaMonHoc NVARCHAR(10),
    @TenMonHoc NVARCHAR(100),
    @SoTinChi INT,
    @SoTiet INT = NULL,
    @ThuTuUtien INT = NULL,
    @MaNganh NVARCHAR(10) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM MonHoc WHERE MaMonHoc = @MaMonHoc)
        BEGIN
            SET @Result = 1; -- Mã môn học đã tồn tại
            RETURN;
        END

        IF @MaNganh IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @MaNganh)
        BEGIN
            SET @Result = 2; -- Ngành không tồn tại
            RETURN;
        END

        INSERT INTO MonHoc (MaMonHoc, TenMonHoc, SoTinChi, SoTiet, ThuTuUtien, MaNganh)
        VALUES (@MaMonHoc, @TenMonHoc, @SoTinChi, @SoTiet, @ThuTuUtien, @MaNganh);

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa môn học
CREATE PROCEDURE sp_SuaMonHoc
    @MaMonHoc NVARCHAR(10),
    @TenMonHoc NVARCHAR(100) = NULL,
    @SoTinChi INT = NULL,
    @SoTiet INT = NULL,
    @ThuTuUtien INT = NULL,
    @MaNganh NVARCHAR(10) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM MonHoc WHERE MaMonHoc = @MaMonHoc)
        BEGIN
            SET @Result = 1; -- Mã môn học không tồn tại
            RETURN;
        END

        IF @MaNganh IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @MaNganh)
        BEGIN
            SET @Result = 2; -- Ngành không tồn tại
            RETURN;
        END

        UPDATE MonHoc
        SET 
            TenMonHoc = COALESCE(@TenMonHoc, TenMonHoc),
            SoTinChi = COALESCE(@SoTinChi, SoTinChi),
            SoTiet = COALESCE(@SoTiet, SoTiet),
            ThuTuUtien = COALESCE(@ThuTuUtien, ThuTuUtien),
            MaNganh = COALESCE(@MaNganh, MaNganh)
        WHERE MaMonHoc = @MaMonHoc;

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa môn học
CREATE PROCEDURE sp_XoaMonHoc
    @MaMonHoc NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM MonHoc WHERE MaMonHoc = @MaMonHoc)
        BEGIN
            SET @Result = 1; -- Mã môn học không tồn tại
            RETURN;
        END

        DELETE FROM MonHoc WHERE MaMonHoc = @MaMonHoc;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả môn học
CREATE PROCEDURE sp_GetAllMonHoc
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaMonHoc, TenMonHoc, SoTinChi, SoTiet, ThuTuUtien, MaNganh
        FROM MonHoc
        ORDER BY MaMonHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Môn học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm môn học
CREATE PROCEDURE sp_SearchMonHoc
    @MaMonHoc NVARCHAR(10) = NULL,
    @TenMonHoc NVARCHAR(100) = NULL,
    @MaNganh NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaMonHoc, TenMonHoc, SoTinChi, SoTiet, ThuTuUtien, MaNganh
        FROM MonHoc
        WHERE (@MaMonHoc IS NULL OR MaMonHoc LIKE '%' + @MaMonHoc + '%')
          AND (@TenMonHoc IS NULL OR TenMonHoc LIKE '%' + @TenMonHoc + '%')
          AND (@MaNganh IS NULL OR MaNganh = @MaNganh)
        ORDER BY MaMonHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Môn học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG LỚP HÀNH CHÍNH
-- ============================================

-- Thêm lớp hành chính
CREATE PROCEDURE sp_ThemLopHanhChinh
    @MaLopHC NVARCHAR(10),
    @TenLop NVARCHAR(50),
    @KhoaHoc NVARCHAR(20) = NULL,
    @NganhHoc NVARCHAR(10),
    @SISO INT = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM LopHanhChinh WHERE MaLopHC = @MaLopHC)
        BEGIN
            SET @Result = 1; -- Mã lớp đã tồn tại
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @NganhHoc)
        BEGIN
            SET @Result = 2; -- Ngành không tồn tại
            RETURN;
        END

        INSERT INTO LopHanhChinh (MaLopHC, TenLop, KhoaHoc, NganhHoc, SISO)
        VALUES (@MaLopHC, @TenLop, @KhoaHoc, @NganhHoc, @SISO);

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa lớp hành chính
CREATE PROCEDURE sp_SuaLopHanhChinh
    @MaLopHC NVARCHAR(10),
    @TenLop NVARCHAR(50) = NULL,
    @KhoaHoc NVARCHAR(20) = NULL,
    @NganhHoc NVARCHAR(10) = NULL,
    @SISO INT = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LopHanhChinh WHERE MaLopHC = @MaLopHC)
        BEGIN
            SET @Result = 1; -- Mã lớp không tồn tại
            RETURN;
        END

        IF @NganhHoc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganh = @NganhHoc)
        BEGIN
            SET @Result = 2; -- Ngành không tồn tại
            RETURN;
        END

        UPDATE LopHanhChinh
        SET 
            TenLop = COALESCE(@TenLop, TenLop),
            KhoaHoc = COALESCE(@KhoaHoc, KhoaHoc),
            NganhHoc = COALESCE(@NganhHoc, NganhHoc),
            SISO = COALESCE(@SISO, SISO)
        WHERE MaLopHC = @MaLopHC;

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa lớp hành chính
CREATE PROCEDURE sp_XoaLopHanhChinh
    @MaLopHC NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LopHanhChinh WHERE MaLopHC = @MaLopHC)
        BEGIN
            SET @Result = 1; -- Mã lớp không tồn tại
            RETURN;
        END

        DELETE FROM LopHanhChinh WHERE MaLopHC = @MaLopHC;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả lớp hành chính
CREATE PROCEDURE sp_GetAllLopHanhChinh
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaLopHC, TenLop, KhoaHoc, NganhHoc, SISO
        FROM LopHanhChinh
        ORDER BY MaLopHC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Lớp hành chính: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm lớp hành chính
CREATE PROCEDURE sp_SearchLopHanhChinh
    @MaLopHC NVARCHAR(10) = NULL,
    @TenLop NVARCHAR(50) = NULL,
    @KhoaHoc NVARCHAR(20) = NULL,
    @NganhHoc NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaLopHC, TenLop, KhoaHoc, NganhHoc, SISO
        FROM LopHanhChinh
        WHERE (@MaLopHC IS NULL OR MaLopHC LIKE '%' + @MaLopHC + '%')
          AND (@TenLop IS NULL OR TenLop LIKE '%' + @TenLop + '%')
          AND (@KhoaHoc IS NULL OR KhoaHoc = @KhoaHoc)
          AND (@NganhHoc IS NULL OR NganhHoc = @NganhHoc)
        ORDER BY MaLopHC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Lớp hành chính: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG GIẢNG VIÊN
-- ============================================

-- Thêm giảng viên
CREATE PROCEDURE sp_ThemGiangVien
    @MaGiangVien NVARCHAR(10),
    @MaNguoiDung NVARCHAR(10),
    @TenGiangVien NVARCHAR(100),
    @GioiTinh NVARCHAR(10) = NULL,
    @NgaySinh DATE = NULL,
    @TrinhDo NVARCHAR(50) = NULL,
    @Khoa NVARCHAR(10),
    @Mon NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM GiangVien WHERE MaGiangVien = @MaGiangVien)
        BEGIN
            SET @Result = 1; -- Mã giảng viên đã tồn tại
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 2; -- Người dùng không tồn tại
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM GiangVien WHERE MaNguoiDung = @MaNguoiDung)
        BEGIN
            SET @Result = 3; -- Người dùng đã được gán cho giảng viên khác
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoa = @Khoa)
        BEGIN
            SET @Result = 4; -- Khoa không tồn tại
            RETURN;
        END

        INSERT INTO GiangVien (MaGiangVien, MaNguoiDung, TenGiangVien, GioiTinh, NgaySinh, TrinhDo, Khoa, Mon)
        VALUES (@MaGiangVien, @MaNguoiDung, @TenGiangVien, @GioiTinh, @NgaySinh, @TrinhDo, @Khoa, @Mon);

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa giảng viên
CREATE PROCEDURE sp_SuaGiangVien
    @MaGiangVien NVARCHAR(10),
    @MaNguoiDung NVARCHAR(10) = NULL,
    @TenGiangVien NVARCHAR(100) = NULL,
    @GioiTinh NVARCHAR(10) = NULL,
    @NgaySinh DATE = NULL,
    @TrinhDo NVARCHAR(50) = NULL,
    @Khoa NVARCHAR(10) = NULL,
    @Mon NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM GiangVien WHERE MaGiangVien = @MaGiangVien)
        BEGIN
            SET @Result = 1; -- Mã giảng viên không tồn tại
            RETURN;
        END

        IF @MaNguoiDung IS NOT NULL
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
            BEGIN
                SET @Result = 2; -- Người dùng không tồn tại
                RETURN;
            END

            IF EXISTS (SELECT 1 FROM GiangVien WHERE MaNguoiDung = @MaNguoiDung AND MaGiangVien != @MaGiangVien)
            BEGIN
                SET @Result = 3; -- Người dùng đã được gán cho giảng viên khác
                RETURN;
            END
        END

        IF @Khoa IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoa = @Khoa)
        BEGIN
            SET @Result = 4; -- Khoa không tồn tại
            RETURN;
        END

        UPDATE GiangVien
        SET 
            MaNguoiDung = COALESCE(@MaNguoiDung, MaNguoiDung),
            TenGiangVien = COALESCE(@TenGiangVien, TenGiangVien),
            GioiTinh = COALESCE(@GioiTinh, GioiTinh),
            NgaySinh = COALESCE(@NgaySinh, NgaySinh),
            TrinhDo = COALESCE(@TrinhDo, TrinhDo),
            Khoa = COALESCE(@Khoa, Khoa),
            Mon = COALESCE(@Mon, Mon)
        WHERE MaGiangVien = @MaGiangVien;

        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa giảng viên
CREATE PROCEDURE sp_XoaGiangVien
    @MaGiangVien NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM GiangVien WHERE MaGiangVien = @MaGiangVien)
        BEGIN
            SET @Result = 1; -- Mã giảng viên không tồn tại
            RETURN;
        END

        DELETE FROM GiangVien WHERE MaGiangVien = @MaGiangVien;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO
-- ============================================
-- PROCEDURES CHO BẢNG GIẢNG VIÊN (TIẾP TỤC)
-- ============================================

-- Lấy tất cả giảng viên
CREATE PROCEDURE sp_GetAllGiangVien
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maGiangVien, MaNguoiDung, TenGiangVien, GioiTinh, NgaySinh, TrinhDo, Khoa, Mon
        FROM GiangVien
        ORDER BY maGiangVien;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Giảng viên: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm giảng viên
CREATE PROCEDURE sp_SearchGiangVien
    @MaGiangVien NVARCHAR(10) = NULL,
    @TenGiangVien NVARCHAR(100) = NULL,
    @Khoa NVARCHAR(10) = NULL,
    @Mon NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maGiangVien, MaNguoiDung, TenGiangVien, GioiTinh, NgaySinh, TrinhDo, Khoa, Mon
        FROM GiangVien
        WHERE (@MaGiangVien IS NULL OR maGiangVien LIKE '%' + @MaGiangVien + '%')
          AND (@TenGiangVien IS NULL OR TenGiangVien LIKE '%' + @TenGiangVien + '%')
          AND (@Khoa IS NULL OR Khoa = @Khoa)
          AND (@Mon IS NULL OR Mon LIKE '%' + @Mon + '%')
        ORDER BY maGiangVien;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Giảng viên: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO
-- ============================================
-- PROCEDURES CHO BẢNG LỚP HỌC PHẦN (TIẾP TỤC)
-- ============================================
-- Xóa lớp học phần
CREATE PROCEDURE sp_XoaLopHocPhan
    @MaLopHP NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 1; -- Mã lớp học phần không tồn tại
            RETURN;
        END
        DELETE FROM LopHocPhan WHERE maLopHP = @MaLopHP;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả lớp học phần
CREATE PROCEDURE sp_GetAllLopHocPhan
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLopHP, tenLop, MaLopHocPhan, MaMonHoc, maGiangVien, ThoigianMo, thoigianDong, soLuongSinhVien, thuTuUuTien
        FROM LopHocPhan
        ORDER BY maLopHP;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Lớp học phần: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm lớp học phần
CREATE PROCEDURE sp_SearchLopHocPhan
    @MaLopHP NVARCHAR(10) = NULL,
    @MaMonHoc NVARCHAR(10) = NULL,
    @MaGiangVien NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLopHP, tenLop, MaLopHocPhan, MaMonHoc, maGiangVien, ThoigianMo, thoigianDong, soLuongSinhVien, thuTuUuTien
        FROM LopHocPhan
        WHERE (@MaLopHP IS NULL OR maLopHP LIKE '%' + @MaLopHP + '%')
          AND (@MaMonHoc IS NULL OR MaMonHoc = @MaMonHoc)
          AND (@MaGiangVien IS NULL OR maGiangVien = @MaGiangVien)
        ORDER BY maLopHP;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Lớp học phần: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG LỊCH HỌC
-- ============================================
-- Thêm lịch học
CREATE PROCEDURE sp_ThemLichHoc
    @MaLichHoc NVARCHAR(10),
    @MaLopPhan NVARCHAR(10),
    @NgayHoc DATE,
    @SoTiet INT = NULL,
    @PhongHoc NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM LichHoc WHERE maLichHoc = @MaLichHoc)
        BEGIN
            SET @Result = 1; -- Mã lịch học đã tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopPhan)
        BEGIN
            SET @Result = 2; -- Lớp học phần không tồn tại
            RETURN;
        END
        INSERT INTO LichHoc (maLichHoc, maLopPhan, NgayHoc, soTiet, phongHoc)
        VALUES (@MaLichHoc, @MaLopPhan, @NgayHoc, @SoTiet, @PhongHoc);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa lịch học
CREATE PROCEDURE sp_SuaLichHoc
    @MaLichHoc NVARCHAR(10),
    @MaLopPhan NVARCHAR(10) = NULL,
    @NgayHoc DATE = NULL,
    @SoTiet INT = NULL,
    @PhongHoc NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE maLichHoc = @MaLichHoc)
        BEGIN
            SET @Result = 1; -- Mã lịch học không tồn tại
            RETURN;
        END
        IF @MaLopPhan IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopPhan)
        BEGIN
            SET @Result = 2; -- Lớp học phần không tồn tại
            RETURN;
        END
        UPDATE LichHoc
        SET
            maLopPhan = COALESCE(@MaLopPhan, maLopPhan),
            NgayHoc = COALESCE(@NgayHoc, NgayHoc),
            soTiet = COALESCE(@SoTiet, soTiet),
            phongHoc = COALESCE(@PhongHoc, phongHoc)
        WHERE maLichHoc = @MaLichHoc;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa lịch học
CREATE PROCEDURE sp_XoaLichHoc
    @MaLichHoc NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE maLichHoc = @MaLichHoc)
        BEGIN
            SET @Result = 1; -- Mã lịch học không tồn tại
            RETURN;
        END
        DELETE FROM LichHoc WHERE maLichHoc = @MaLichHoc;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả lịch học
CREATE PROCEDURE sp_GetAllLichHoc
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLichHoc, maLopPhan, NgayHoc, soTiet, phongHoc
        FROM LichHoc
        ORDER BY NgayHoc DESC, maLichHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Lịch học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm lịch học
CREATE PROCEDURE sp_SearchLichHoc
    @MaLichHoc NVARCHAR(10) = NULL,
    @MaLopPhan NVARCHAR(10) = NULL,
    @NgayHoc DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLichHoc, maLopPhan, NgayHoc, soTiet, phongHoc
        FROM LichHoc
        WHERE (@MaLichHoc IS NULL OR maLichHoc LIKE '%' + @MaLichHoc + '%')
          AND (@MaLopPhan IS NULL OR maLopPhan = @MaLopPhan)
          AND (@NgayHoc IS NULL OR NgayHoc = @NgayHoc)
        ORDER BY NgayHoc DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Lịch học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG LỊCH THI
-- ============================================
-- Thêm lịch thi
CREATE PROCEDURE sp_ThemLichThi
    @MaLichThi NVARCHAR(10),
    @MaLopPhan NVARCHAR(10),
    @NgayThi DATE,
    @GioThi TIME = NULL,
    @MaPhong NVARCHAR(20) = NULL,
    @PhongHoc NVARCHAR(20) = NULL,
    @HinhThucThi NVARCHAR(50) = NULL,
    @GiamThi NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM LichThi WHERE maLichThi = @MaLichThi)
        BEGIN
            SET @Result = 1; -- Mã lịch thi đã tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopPhan)
        BEGIN
            SET @Result = 2; -- Lớp học phần không tồn tại
            RETURN;
        END
        INSERT INTO LichThi (maLichThi, MaLopPhan, NgayThi, gioThi, maPhong, phongHoc, hinhThucThi, GiamThi)
        VALUES (@MaLichThi, @MaLopPhan, @NgayThi, @GioThi, @MaPhong, @PhongHoc, @HinhThucThi, @GiamThi);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa lịch thi
CREATE PROCEDURE sp_SuaLichThi
    @MaLichThi NVARCHAR(10),
    @MaLopPhan NVARCHAR(10) = NULL,
    @NgayThi DATE = NULL,
    @GioThi TIME = NULL,
    @MaPhong NVARCHAR(20) = NULL,
    @PhongHoc NVARCHAR(20) = NULL,
    @HinhThucThi NVARCHAR(50) = NULL,
    @GiamThi NVARCHAR(100) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LichThi WHERE maLichThi = @MaLichThi)
        BEGIN
            SET @Result = 1; -- Mã lịch thi không tồn tại
            RETURN;
        END
        IF @MaLopPhan IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopPhan)
        BEGIN
            SET @Result = 2; -- Lớp học phần không tồn tại
            RETURN;
        END
        UPDATE LichThi
        SET
            MaLopPhan = COALESCE(@MaLopPhan, MaLopPhan),
            NgayThi = COALESCE(@NgayThi, NgayThi),
            gioThi = COALESCE(@GioThi, gioThi),
            maPhong = COALESCE(@MaPhong, maPhong),
            phongHoc = COALESCE(@PhongHoc, phongHoc),
            hinhThucThi = COALESCE(@HinhThucThi, hinhThucThi),
            GiamThi = COALESCE(@GiamThi, GiamThi)
        WHERE maLichThi = @MaLichThi;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa lịch thi
CREATE PROCEDURE sp_XoaLichThi
    @MaLichThi NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM LichThi WHERE maLichThi = @MaLichThi)
        BEGIN
            SET @Result = 1; -- Mã lịch thi không tồn tại
            RETURN;
        END
        DELETE FROM LichThi WHERE maLichThi = @MaLichThi;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả lịch thi
CREATE PROCEDURE sp_GetAllLichThi
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLichThi, MaLopPhan, NgayThi, gioThi, maPhong, phongHoc, hinhThucThi, GiamThi
        FROM LichThi
        ORDER BY NgayThi DESC, gioThi;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Lịch thi: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm lịch thi
CREATE PROCEDURE sp_SearchLichThi
    @MaLichThi NVARCHAR(10) = NULL,
    @MaLopPhan NVARCHAR(10) = NULL,
    @NgayThi DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maLichThi, MaLopPhan, NgayThi, gioThi, maPhong, phongHoc, hinhThucThi, GiamThi
        FROM LichThi
        WHERE (@MaLichThi IS NULL OR maLichThi LIKE '%' + @MaLichThi + '%')
          AND (@MaLopPhan IS NULL OR MaLopPhan = @MaLopPhan)
          AND (@NgayThi IS NULL OR NgayThi = @NgayThi)
        ORDER BY NgayThi DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Lịch thi: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG PHÒNG HỌC
-- ============================================
-- Thêm phòng học
CREATE PROCEDURE sp_ThemPhongHoc
    @MaPhongHoc NVARCHAR(10),
    @TenPhong NVARCHAR(50),
    @SucChua INT = NULL,
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM PhongHoc WHERE maPhongHoc = @MaPhongHoc)
        BEGIN
            SET @Result = 1; -- Mã phòng đã tồn tại
            RETURN;
        END
        INSERT INTO PhongHoc (maPhongHoc, TenPhong, sucChua, trangThai)
        VALUES (@MaPhongHoc, @TenPhong, @SucChua, @TrangThai);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa phòng học
CREATE PROCEDURE sp_SuaPhongHoc
    @MaPhongHoc NVARCHAR(10),
    @TenPhong NVARCHAR(50) = NULL,
    @SucChua INT = NULL,
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM PhongHoc WHERE maPhongHoc = @MaPhongHoc)
        BEGIN
            SET @Result = 1; -- Mã phòng không tồn tại
            RETURN;
        END
        UPDATE PhongHoc
        SET
            TenPhong = COALESCE(@TenPhong, TenPhong),
            sucChua = COALESCE(@SucChua, sucChua),
            trangThai = COALESCE(@TrangThai, trangThai)
        WHERE maPhongHoc = @MaPhongHoc;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa phòng học
CREATE PROCEDURE sp_XoaPhongHoc
    @MaPhongHoc NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM PhongHoc WHERE maPhongHoc = @MaPhongHoc)
        BEGIN
            SET @Result = 1; -- Mã phòng không tồn tại
            RETURN;
        END
        DELETE FROM PhongHoc WHERE maPhongHoc = @MaPhongHoc;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả phòng học
CREATE PROCEDURE sp_GetAllPhongHoc
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maPhongHoc, TenPhong, sucChua, trangThai
        FROM PhongHoc
        ORDER BY maPhongHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Phòng học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm phòng học
CREATE PROCEDURE sp_SearchPhongHoc
    @MaPhongHoc NVARCHAR(10) = NULL,
    @TenPhong NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maPhongHoc, TenPhong, sucChua, trangThai
        FROM PhongHoc
        WHERE (@MaPhongHoc IS NULL OR maPhongHoc LIKE '%' + @MaPhongHoc + '%')
          AND (@TenPhong IS NULL OR TenPhong LIKE '%' + @TenPhong + '%')
        ORDER BY maPhongHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Phòng học: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG ĐĂNG KÝ HỌC PHẦN
-- ============================================
-- Thêm đăng ký học phần
CREATE PROCEDURE sp_ThemDangKyHocPhan
    @MaSV NVARCHAR(10),
    @MaLopHP NVARCHAR(10),
    @NgayDK DATE = NULL,
    @TrangThaiDK NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSV)
        BEGIN
            SET @Result = 1; -- Sinh viên không tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 2; -- Lớp học phần không tồn tại
            RETURN;
        END
        IF EXISTS (SELECT 1 FROM DangKyHocPhan WHERE maSV = @MaSV AND maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 3; -- Đã đăng ký học phần này rồi
            RETURN;
        END
        INSERT INTO DangKyHocPhan (maSV, maLopHP, ngayDK, TrangThaiDK)
        VALUES (@MaSV, @MaLopHP, @NgayDK, @TrangThaiDK);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa đăng ký học phần (chủ yếu cập nhật trạng thái)
CREATE PROCEDURE sp_SuaDangKyHocPhan
    @MaSV NVARCHAR(10),
    @MaLopHP NVARCHAR(10),
    @NgayDK DATE = NULL,
    @TrangThaiDK NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DangKyHocPhan WHERE maSV = @MaSV AND maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 1; -- Bản ghi đăng ký không tồn tại
            RETURN;
        END
        UPDATE DangKyHocPhan
        SET
            ngayDK = COALESCE(@NgayDK, ngayDK),
            TrangThaiDK = COALESCE(@TrangThaiDK, TrangThaiDK)
        WHERE maSV = @MaSV AND maLopHP = @MaLopHP;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa đăng ký học phần
CREATE PROCEDURE sp_XoaDangKyHocPhan
    @MaSV NVARCHAR(10),
    @MaLopHP NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DangKyHocPhan WHERE maSV = @MaSV AND maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 1; -- Bản ghi đăng ký không tồn tại
            RETURN;
        END
        DELETE FROM DangKyHocPhan WHERE maSV = @MaSV AND maLopHP = @MaLopHP;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả đăng ký học phần
CREATE PROCEDURE sp_GetAllDangKyHocPhan
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maSV, maLopHP, ngayDK, TrangThaiDK
        FROM DangKyHocPhan
        ORDER BY maSV, maLopHP;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Đăng ký học phần: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm đăng ký học phần
CREATE PROCEDURE sp_SearchDangKyHocPhan
    @MaSV NVARCHAR(10) = NULL,
    @MaLopHP NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maSV, maLopHP, ngayDK, TrangThaiDK
        FROM DangKyHocPhan
        WHERE (@MaSV IS NULL OR maSV = @MaSV)
          AND (@MaLopHP IS NULL OR maLopHP = @MaLopHP)
        ORDER BY maSV, maLopHP;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Đăng ký học phần: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG ĐẦU ĐIỂM
-- ============================================
-- Thêm đầu điểm
CREATE PROCEDURE sp_ThemDauDiem
    @MaDD NVARCHAR(10),
    @TenDD NVARCHAR(50),
    @HeSoDiem FLOAT = NULL,
    @LoaiDiem NVARCHAR(50) = NULL,
    @MoTa NVARCHAR(200) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM DauDiem WHERE MaDD = @MaDD)
        BEGIN
            SET @Result = 1; -- Mã đầu điểm đã tồn tại
            RETURN;
        END
        INSERT INTO DauDiem (MaDD, TenDD, HeSoDiem, loaiDiem, moTa)
        VALUES (@MaDD, @TenDD, @HeSoDiem, @LoaiDiem, @MoTa);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa đầu điểm
CREATE PROCEDURE sp_SuaDauDiem
    @MaDD NVARCHAR(10),
    @TenDD NVARCHAR(50) = NULL,
    @HeSoDiem FLOAT = NULL,
    @LoaiDiem NVARCHAR(50) = NULL,
    @MoTa NVARCHAR(200) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DauDiem WHERE MaDD = @MaDD)
        BEGIN
            SET @Result = 1; -- Mã đầu điểm không tồn tại
            RETURN;
        END
        UPDATE DauDiem
        SET
            TenDD = COALESCE(@TenDD, TenDD),
            HeSoDiem = COALESCE(@HeSoDiem, HeSoDiem),
            loaiDiem = COALESCE(@LoaiDiem, loaiDiem),
            moTa = COALESCE(@MoTa, moTa)
        WHERE MaDD = @MaDD;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa đầu điểm
CREATE PROCEDURE sp_XoaDauDiem
    @MaDD NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DauDiem WHERE MaDD = @MaDD)
        BEGIN
            SET @Result = 1; -- Mã đầu điểm không tồn tại
            RETURN;
        END
        DELETE FROM DauDiem WHERE MaDD = @MaDD;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả đầu điểm
CREATE PROCEDURE sp_GetAllDauDiem
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaDD, TenDD, HeSoDiem, loaiDiem, moTa
        FROM DauDiem
        ORDER BY MaDD;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Đầu điểm: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm đầu điểm
CREATE PROCEDURE sp_SearchDauDiem
    @MaDD NVARCHAR(10) = NULL,
    @TenDD NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaDD, TenDD, HeSoDiem, loaiDiem, moTa
        FROM DauDiem
        WHERE (@MaDD IS NULL OR MaDD LIKE '%' + @MaDD + '%')
          AND (@TenDD IS NULL OR TenDD LIKE '%' + @TenDD + '%')
        ORDER BY MaDD;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Đầu điểm: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG BẢNG ĐIỂM
-- ============================================
-- Thêm điểm chi tiết
CREATE PROCEDURE sp_ThemBangDiem
    @MaBD NVARCHAR(10),
    @MaSinhVien NVARCHAR(10),
    @MaMonHoc NVARCHAR(10),
    @MaLopHP NVARCHAR(10) = NULL,
    @MaDD NVARCHAR(10),
    @Diem FLOAT,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM BangDiem WHERE MaBD = @MaBD)
        BEGIN
            SET @Result = 1; -- Mã bảng điểm đã tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSinhVien)
        BEGIN
            SET @Result = 2; -- Sinh viên không tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM MonHoc WHERE maMonHoc = @MaMonHoc)
        BEGIN
            SET @Result = 3; -- Môn học không tồn tại
            RETURN;
        END
        IF @MaLopHP IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 4; -- Lớp học phần không tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM DauDiem WHERE MaDD = @MaDD)
        BEGIN
            SET @Result = 5; -- Đầu điểm không tồn tại
            RETURN;
        END
        INSERT INTO BangDiem (MaBD, MaSinhVien, MaMonHoc, maLopHP, MaDD, Diem)
        VALUES (@MaBD, @MaSinhVien, @MaMonHoc, @MaLopHP, @MaDD, @Diem);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa điểm chi tiết
CREATE PROCEDURE sp_SuaBangDiem
    @MaBD NVARCHAR(10),
    @MaSinhVien NVARCHAR(10) = NULL,
    @MaMonHoc NVARCHAR(10) = NULL,
    @MaLopHP NVARCHAR(10) = NULL,
    @MaDD NVARCHAR(10) = NULL,
    @Diem FLOAT = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM BangDiem WHERE MaBD = @MaBD)
        BEGIN
            SET @Result = 1; -- Mã bảng điểm không tồn tại
            RETURN;
        END
        IF @MaSinhVien IS NOT NULL AND NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSinhVien)
        BEGIN
            SET @Result = 2; -- Sinh viên không tồn tại
            RETURN;
        END
        IF @MaMonHoc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM MonHoc WHERE maMonHoc = @MaMonHoc)
        BEGIN
            SET @Result = 3; -- Môn học không tồn tại
            RETURN;
        END
        IF @MaLopHP IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LopHocPhan WHERE maLopHP = @MaLopHP)
        BEGIN
            SET @Result = 4; -- Lớp học phần không tồn tại
            RETURN;
        END
        IF @MaDD IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DauDiem WHERE MaDD = @MaDD)
        BEGIN
            SET @Result = 5; -- Đầu điểm không tồn tại
            RETURN;
        END
        UPDATE BangDiem
        SET
            MaSinhVien = COALESCE(@MaSinhVien, MaSinhVien),
            MaMonHoc = COALESCE(@MaMonHoc, MaMonHoc),
            maLopHP = COALESCE(@MaLopHP, maLopHP),
            MaDD = COALESCE(@MaDD, MaDD),
            Diem = COALESCE(@Diem, Diem)
        WHERE MaBD = @MaBD;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa điểm chi tiết
CREATE PROCEDURE sp_XoaBangDiem
    @MaBD NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM BangDiem WHERE MaBD = @MaBD)
        BEGIN
            SET @Result = 1; -- Mã bảng điểm không tồn tại
            RETURN;
        END
        DELETE FROM BangDiem WHERE MaBD = @MaBD;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả bảng điểm
CREATE PROCEDURE sp_GetAllBangDiem
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaBD, MaSinhVien, MaMonHoc, maLopHP, MaDD, Diem
        FROM BangDiem
        ORDER BY MaSinhVien, MaMonHoc, MaDD;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Bảng điểm: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm bảng điểm
CREATE PROCEDURE sp_SearchBangDiem
    @MaSinhVien NVARCHAR(10) = NULL,
    @MaMonHoc NVARCHAR(10) = NULL,
    @MaLopHP NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaBD, MaSinhVien, MaMonHoc, maLopHP, MaDD, Diem
        FROM BangDiem
        WHERE (@MaSinhVien IS NULL OR MaSinhVien = @MaSinhVien)
          AND (@MaMonHoc IS NULL OR MaMonHoc = @MaMonHoc)
          AND (@MaLopHP IS NULL OR maLopHP = @MaLopHP)
        ORDER BY MaSinhVien, MaMonHoc;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Bảng điểm: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- ============================================
-- PROCEDURES CHO BẢNG ĐIỂM DANH
-- ============================================
-- Thêm điểm danh
CREATE PROCEDURE sp_ThemDiemDanh
    @MaDiemDanh NVARCHAR(10),
    @NgayDiemDanh DATE,
    @MaSinhVien NVARCHAR(10),
    @MaLichHoc NVARCHAR(10),
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM DiemDanh WHERE maDiemDanh = @MaDiemDanh)
        BEGIN
            SET @Result = 1; -- Mã điểm danh đã tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSinhVien)
        BEGIN
            SET @Result = 2; -- Sinh viên không tồn tại
            RETURN;
        END
        IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE maLichHoc = @MaLichHoc)
        BEGIN
            SET @Result = 3; -- Lịch học không tồn tại
            RETURN;
        END
        INSERT INTO DiemDanh (maDiemDanh, NgayDiemDanh, maSinhVien, maLichHoc, trangThai)
        VALUES (@MaDiemDanh, @NgayDiemDanh, @MaSinhVien, @MaLichHoc, @TrangThai);
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Sửa điểm danh
CREATE PROCEDURE sp_SuaDiemDanh
    @MaDiemDanh NVARCHAR(10),
    @NgayDiemDanh DATE = NULL,
    @MaSinhVien NVARCHAR(10) = NULL,
    @MaLichHoc NVARCHAR(10) = NULL,
    @TrangThai NVARCHAR(20) = NULL,
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DiemDanh WHERE maDiemDanh = @MaDiemDanh)
        BEGIN
            SET @Result = 1; -- Mã điểm danh không tồn tại
            RETURN;
        END
        IF @MaSinhVien IS NOT NULL AND NOT EXISTS (SELECT 1 FROM SinhVien WHERE maSV = @MaSinhVien)
        BEGIN
            SET @Result = 2; -- Sinh viên không tồn tại
            RETURN;
        END
        IF @MaLichHoc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM LichHoc WHERE maLichHoc = @MaLichHoc)
        BEGIN
            SET @Result = 3; -- Lịch học không tồn tại
            RETURN;
        END
        UPDATE DiemDanh
        SET
            NgayDiemDanh = COALESCE(@NgayDiemDanh, NgayDiemDanh),
            maSinhVien = COALESCE(@MaSinhVien, maSinhVien),
            maLichHoc = COALESCE(@MaLichHoc, maLichHoc),
            trangThai = COALESCE(@TrangThai, trangThai)
        WHERE maDiemDanh = @MaDiemDanh;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Xóa điểm danh
CREATE PROCEDURE sp_XoaDiemDanh
    @MaDiemDanh NVARCHAR(10),
    @Result INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Result = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DiemDanh WHERE maDiemDanh = @MaDiemDanh)
        BEGIN
            SET @Result = 1; -- Mã điểm danh không tồn tại
            RETURN;
        END
        DELETE FROM DiemDanh WHERE maDiemDanh = @MaDiemDanh;
        SET @Result = 0;
    END TRY
    BEGIN CATCH
        SET @Result = ERROR_NUMBER();
    END CATCH
END
GO

-- Lấy tất cả điểm danh
CREATE PROCEDURE sp_GetAllDiemDanh
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maDiemDanh, NgayDiemDanh, maSinhVien, maLichHoc, trangThai
        FROM DiemDanh
        ORDER BY NgayDiemDanh DESC, maSinhVien;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi lấy dữ liệu Điểm danh: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO

-- Tìm kiếm điểm danh
CREATE PROCEDURE sp_SearchDiemDanh
    @MaSinhVien NVARCHAR(10) = NULL,
    @MaLichHoc NVARCHAR(10) = NULL,
    @NgayDiemDanh DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT maDiemDanh, NgayDiemDanh, maSinhVien, maLichHoc, trangThai
        FROM DiemDanh
        WHERE (@MaSinhVien IS NULL OR maSinhVien = @MaSinhVien)
          AND (@MaLichHoc IS NULL OR maLichHoc = @MaLichHoc)
          AND (@NgayDiemDanh IS NULL OR NgayDiemDanh = @NgayDiemDanh)
        ORDER BY NgayDiemDanh DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Lỗi khi tìm kiếm Điểm danh: %s', 16, 1, @ErrorMessage);
    END CATCH
END
GO
PRINT N'=== TẠO THÀNH CÔNG 7 STORED PROCEDURES CHO BẢNG KHOA ==='

select * from LopHocPhan