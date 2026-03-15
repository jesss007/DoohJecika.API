using DoohJecika.API.Controllers.Shared;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Interface.Application.INV;
using DoohJecika.Model.Application.CORE;
using DoohJecika.Model.Application.INV;
using DoohJecika.Model.Shared;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Serilog;


namespace DoohJecika.API.Controllers.Application.CORE
{
    public class TenantController(ITenantService ts) : SharedController
    {
        [HttpPost("UpsertTenant")]
        public async Task<IActionResult> UpsertTenant([FromBody] List<Tenant> tenants)
        {
            try
            {
                var response = await ts.UpsertTenant(tenants);
                return Ok(ApiResponse.Success(response));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }

        [HttpGet("FetchTenant")]
        public async Task<IActionResult> GetTenants()
        {
            try
            {
                var response = await ts.GetTenants();
                return Ok(ApiResponse.Success(response));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }

        [HttpGet("FilterTenant")]
        public async Task<IActionResult> FilterTenants([FromQuery] MvParamReqOption<TenantFilter> json)
        {
            Log.Information("==============> GET: Tenants");
            try
            {
                var response = await ts.FilterTenants(json);
                return Ok(ApiResponse.Success(response));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }
    }
}
