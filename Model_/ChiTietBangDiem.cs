using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Model_
{
    internal class ChiTietBangDiem
    {
        public ChiTietBangDiem(Guid iDCT, Guid iDBD, Guid iDĐĐ, float diem)
        {
            IDCT = iDCT;
            IDBD = iDBD;
            IDĐĐ = iDĐĐ;
            Diem = diem;
        }

        public Guid IDCT { get; set; }
        public Guid IDBD { get; set; }
        public Guid IDĐĐ { get; set; }
        public float Diem { get; set; }
    }
}
