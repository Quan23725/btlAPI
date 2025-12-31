using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class PhongHoc
    {
        public PhongHoc(Guid iDPhongHoc, string tenPhongHoc, int sucChua, string trangThai)
        {
            IDPhongHoc = iDPhongHoc;
            TenPhongHoc = tenPhongHoc;
            SucChua = sucChua;
            TrangThai = trangThai;
        }

        public Guid IDPhongHoc { get; set; }
        public string TenPhongHoc { get; set; }
        public int SucChua { get; set; }
        public string TrangThai { get; set; }
    }
}
