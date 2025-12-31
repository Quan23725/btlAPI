using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class BangDiem
    {
        public BangDiem(Guid iDBD, Guid iDSinhVien, Guid iDMonHoc, string khoaHoc)
        {
            IDBD = iDBD;
            IDSinhVien = iDSinhVien;
            IDMonHoc = iDMonHoc;
            KhoaHoc = khoaHoc;
        }

        public Guid IDBD { get; set; }
        public Guid IDSinhVien { get; set; }
        public Guid IDMonHoc { get; set; }
        public string KhoaHoc { get; set; }
    }
}
