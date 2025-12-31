using BLL_;
using BLL_.InterFace;
using DAL;
using DAL_;
using DAL_.helper;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddTransient<IDatabaseHelper,DatabaseHelper>();
builder.Services.AddTransient<IKhoaRepostiry, KhoaDAL>();
builder.Services.AddTransient<IkhoaBLL, BLLKhoa>();
builder.Services.AddTransient<IClassLH, LopHocDAL>();
builder.Services.AddTransient<IHocPhanBLL, HocPhanBLL>();
var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseAuthorization();

app.MapControllers();

app.Run();
