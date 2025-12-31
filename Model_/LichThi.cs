using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class LichThi
    {
        public LichThi(Guid iDLopPhan, DateTime ngayThi, DateTime gioThi, Guid iDPhong, string phongHoc, string hinhThucThi, string giamThi)
        {
            IDLopPhan = iDLopPhan;
            NgayThi = ngayThi;
            GioThi = gioThi;
            IDPhong = iDPhong;
            PhongHoc = phongHoc;
            HinhThucThi = hinhThucThi;
            GiamThi = giamThi;
        }

        public Guid IDLopPhan { get; set; }
        public DateTime NgayThi { get; set; }
        public DateTime GioThi { get; set; }
        public Guid IDPhong { get; set; }
        public string PhongHoc { get; set; }
        public string HinhThucThi { get; set; }
        public string GiamThi { get; set; }
    }
}
