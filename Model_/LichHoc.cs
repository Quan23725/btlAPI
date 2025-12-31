using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class LichHoc
    {
        public LichHoc(Guid iDLopPhan, DateTime ngayHoc, int soTiet, string phongHoc, string ghiChu, Guid iDLichHoc)
        {
            IDLopPhan = iDLopPhan;
            NgayHoc = ngayHoc;
            SoTiet = soTiet;
            PhongHoc = phongHoc;
            GhiChu = ghiChu;
            IDLichHoc = iDLichHoc;
        }

        public Guid IDLopPhan { get; set; }
        public DateTime NgayHoc { get; set; }
        public int SoTiet { get; set; }
        public string PhongHoc { get; set; }
        public string GhiChu { get; set; }
        public Guid IDLichHoc { get; set; }
    }
}
