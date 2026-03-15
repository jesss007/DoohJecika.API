using DoohJecika.API.Controllers.Shared;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Model.Application.CORE;
using DoohJecika.Model.Shared;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Serilog;

namespace DoohJecika.API.Controllers.Application.CORE
{

    public class UserController(IUserService us) : SharedController
    {
        [HttpPost("BulkInsert")]
        public async Task<IActionResult> BulkInsert([FromBody] List<User> users)
        {
            Log.Information("==============> POST: Bulk Insert Users");
            try
            {
                var result = await us.BulkInsert(users);
                return Ok(ApiResponse.Success(result));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }

        [HttpPut("BulkUpdate")]

        public async Task<IActionResult> BulkUpdate([FromBody] List<User> users)
        {
            Log.Information("==============> PUT: Bulk Update Users");
            try
            {
                var result = await us.BulkUpdate(users);
                return Ok(ApiResponse.Success(result));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }

        }

        [HttpDelete("BulkDelete")]

        public async Task<IActionResult> BulkDelete([FromBody] List<int> ids)
        {
            Log.Information("==============> PUT: Bulk Delete Users");
            try
            {
                var result = await us.BulkDelete(ids);
                return Ok(ApiResponse.Success(result));
            }
            catch(Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }
    }
}
