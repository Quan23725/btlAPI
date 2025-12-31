using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class MonHoc
    {
        public MonHoc(Guid iDMonHoc, int soTinChi, int soTiet, int thuTuUuTien, string tenMonHoc, string loaiMon, Guid iDNganh)
        {
            IDMonHoc = iDMonHoc;
            SoTinChi = soTinChi;
            SoTiet = soTiet;
            ThuTuUuTien = thuTuUuTien;
            TenMonHoc = tenMonHoc;
            LoaiMon = loaiMon;
            IDNganh = iDNganh;
        }

        public Guid IDMonHoc { get; set; }
        public int SoTinChi { get; set; }
        public int SoTiet { get; set; }
        public int ThuTuUuTien { get; set; }
        public string TenMonHoc { get; set; }
        public string LoaiMon { get; set; }
        public Guid IDNganh { get; set; }
    }
}
