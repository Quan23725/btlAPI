using BLL_;
using BLL_.InterFace;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIAdmin.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class HocPhanController : ControllerBase
    {
        private readonly IHocPhanBLL hocPhanBLL;
        public HocPhanController(IHocPhanBLL hocPhanBLL)
        {
            this.hocPhanBLL = hocPhanBLL;
        }
        [HttpGet("getAllClass")]
        public IActionResult getAllClass()
        {
            try
            {
                
                var result = hocPhanBLL.getALLClass();
                return Ok(result);
            }
            catch (Exception ex)
            {
                return StatusCode(500, "Internal server error: " + ex.Message);
            }
        }
    }
}
