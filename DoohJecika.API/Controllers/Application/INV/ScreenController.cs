using DoohJecika.API.Controllers.Shared;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Interface.Application.INV;
using DoohJecika.Model.Application.INV;
using DoohJecika.Model.Shared;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Serilog;
using System.Linq.Expressions;

namespace DoohJecika.API.Controllers.Application.INV
{

    public class ScreenController(IScreenService ss) : SharedController
    {
        [HttpGet("ScreenGrid")]
        public async Task<IActionResult> GetScreens([FromQuery] MvParamReqOption<ScreenFilter> json)
        {
            Log.Information("==============> GET: Screens");
            try
            {
                var response = await ss.GetScreens(json);
                return Ok(ApiResponse.Success(response));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }

        [HttpGet("GetAll")]

        public async Task<IActionResult> GetAll()
        {
            try
            {
                var screens = await ss.GetAll();
                return Ok(ApiResponse.Success(screens));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
        }

        [HttpPost("Create")]
        public async Task<IActionResult> CreateScreen([FromQuery] Screen screen)
        {
            try
            {
                var insertedScreens = await ss.CreateScreen(screen);
                return Ok(ApiResponse.Success(insertedScreens));
            }
            catch(Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }
            
        }

        [HttpPut]
        public async Task<IActionResult> UpdateScreen ([FromQuery] Screen screen)
        {
            try
            {
                var updatedScreens = await ss.UpdateScreen(screen);
                return Ok(ApiResponse.Success(updatedScreens));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }

        }

        [HttpDelete("Id")]

        public async Task<IActionResult> DeleteScreen ([FromQuery] int Id)
        {
            try
            {
                var DeletedScreen = await ss.DeleteScreen(Id);
                return Ok(ApiResponse.Success(DeletedScreen));
            }
            catch (Exception ex)
            {
                return BadRequest(ApiResponse.Fail(ex.Message));
            }

        }






    }

    
}
