using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    public class LopHocPhan
    {
        public LopHocPhan(Guid iDLopHP, string tenLop, Guid iDHocPhan, Guid iDMonHoc, Guid iDGiangVien, DateTime thoiGianMo, DateTime thoiGianDong, int soLuongSinhVien, string thuTuUuTien)
        {
            IDLopHP = iDLopHP;
            TenLop = tenLop;
            IDHocPhan = iDHocPhan;
            IDMonHoc = iDMonHoc;
            IDGiangVien = iDGiangVien;
            ThoiGianMo = thoiGianMo;
            ThoiGianDong = thoiGianDong;
            SoLuongSinhVien = soLuongSinhVien;
            ThuTuUuTien = thuTuUuTien;
        }
        public Guid IDLopHP { get; set; }
        public string TenLop { get; set; }
        public Guid IDHocPhan { get; set; }
        public Guid IDMonHoc { get; set; }
        public Guid IDGiangVien { get; set; }
        public DateTime ThoiGianMo { get; set; }
        public DateTime ThoiGianDong { get; set; }
        public int SoLuongSinhVien { get; set; }
        public string ThuTuUuTien { get; set; }
    }
}
