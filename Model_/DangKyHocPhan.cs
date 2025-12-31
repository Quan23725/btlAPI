using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class DangKyHocPhan
    {
        public DangKyHocPhan(Guid iDMonHoc, DateTime ngayDK, string trangThaiDK)
        {
            IDMonHoc =iDMonHoc;
            NgayDK = ngayDK;
            TrangThaiDK = trangThaiDK;
        }

        public Guid IDMonHoc { get; set; }
        public DateTime NgayDK { get; set; }
        public string TrangThaiDK { get; set; }
    }
}
