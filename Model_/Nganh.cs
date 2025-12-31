using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class Nganh
    {
        public Nganh(Guid iDNganh, string tenNganh, string maKhoa, string trinhDoDaoTao, int soTinChi)
        {
            IDNganh = iDNganh;
            TenNganh = tenNganh;
            MaKhoa = maKhoa;
            TrinhDoDaoTao = trinhDoDaoTao;
            SoTinChi = soTinChi;
        }

        public Guid IDNganh { get; set; }
        public string TenNganh { get; set; }
        public string MaKhoa { get; set; }
        public string TrinhDoDaoTao { get; set; }
        public int SoTinChi { get; set; }
    }
}
