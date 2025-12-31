using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class DiemDanh
    {
        public DiemDanh(Guid iDDiemDanh, DateTime ngayDiemDanh, Guid iDSinhVien, Guid iDLichHoc, string trangThai)
        {
            IDDiemDanh = iDDiemDanh;
            NgayDiemDanh = ngayDiemDanh;
            IDSinhVien = iDSinhVien;
            IDLichHoc = iDLichHoc;
            TrangThai = trangThai;
        }

        public Guid IDDiemDanh { get; set; }
        public DateTime NgayDiemDanh { get; set; }
        public Guid IDSinhVien { get; set; }
        public Guid IDLichHoc { get; set; }
        public string TrangThai { get; set; }
    }
}
