using BLL_.InterFace;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using DAL_;
using Microsoft.Identity.Client;
using Model_;
using DAL;

namespace BLL_
{
    public class HocPhanBLL:IHocPhanBLL
    {
        IClassLH classLH;
        public HocPhanBLL(IClassLH _classLH)
        {
            classLH = _classLH;
        }
        public List<LopHocPhan> getALLClass()
        {
            return classLH.getALLClass();
        }
    }
}
