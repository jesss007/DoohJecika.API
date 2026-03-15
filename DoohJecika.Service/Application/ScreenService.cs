using DoohJecika.DataAccess;
using DoohJecika.Interface.Application.INV;
using DoohJecika.Model.Application.INV;
using DoohJecika.Model.Shared;
using Newtonsoft.Json;

namespace DoohJecika.Service.Application
{
    public class ScreenService(IDataAccessService ds) : IScreenService
    {
        public async Task<MvGridConfig<Screen>?> GetScreens(MvParamReqOption<ScreenFilter> json)
        {
            try
            {
                string result = await ds.RetrievalProcedure(
                    "inv.SpScreenGridSel",
                    JsonConvert.SerializeObject(json));

                return JsonConvert.DeserializeObject<MvGridConfig<Screen>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<List<Screen>?> GetAll()
        {
            try
            {
                string json = JsonConvert.SerializeObject(new { });
                string result = await ds.RetrievalProcedure("inv.SpScreenSel", json);
                return JsonConvert.DeserializeObject<List<Screen>?>(result);
            }
            catch (Exception)
            {
                throw;
            }

        }

        public async Task<List<Screen>?> CreateScreen(Screen screen)
        {
            try
            {
                string json = JsonConvert.SerializeObject(screen);
                string result = await ds.ActionProcedure("inv.SpScreenIns", json);
                return JsonConvert.DeserializeObject<List<Screen>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<List<Screen>?> UpdateScreen(Screen screen)
        {
            try
            {
                string json = JsonConvert.SerializeObject(screen);
                string result = await ds.ActionProcedure("inv.SpScreenUpd", json);
                return JsonConvert.DeserializeObject<List<Screen>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<Screen?> DeleteScreen(int Id)
        {
            try
            {
                string json = JsonConvert.SerializeObject(new { Id = Id });
                string result = await ds.ActionProcedure("inv.SpScreenDel", json);
                return JsonConvert.DeserializeObject<Screen?>(result);
            }
            catch (Exception)
            {
                throw;
            }

        }
    }
}
