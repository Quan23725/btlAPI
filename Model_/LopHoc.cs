using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    public class LopHoc
    {
        public LopHoc(Guid iDLop, string tenLop, string giaoVienPhuTrach)
        {
            IDLop = iDLop;
            TenLop = tenLop;
            GiaoVienPhuTrach = giaoVienPhuTrach;
        }

        public Guid IDLop { get; set; }
        public string TenLop { get; set; }
        public string GiaoVienPhuTrach { get; set; }
    }
}
