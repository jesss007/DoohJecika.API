using DoohJecika.DataAccess;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Model.Application.CORE;
using Newtonsoft.Json;
using Serilog;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Service.Application
{
    public class UserService(IDataAccessService ds) : IUserService
    {

        public async Task<List<User>?> BulkDelete(List<int> ids)
        {
            try
            {
                string json = JsonConvert.SerializeObject(ids.Select(id => new {Id = id}));
                string result = await ds.ActionProcedure("crm.SpUserSoftDel", json);
                return JsonConvert.DeserializeObject<List<User>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<List<User>?> BulkInsert(List<User> users)
        {
            try
            {
                string json = JsonConvert.SerializeObject(users);
                string result = await ds.ActionProcedure("crm.SpUserBulkIns", json);
                return JsonConvert.DeserializeObject<List<User>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<List<User>?> BulkUpdate(List<User> users)
        {
            try
            {
                string json = JsonConvert.SerializeObject(users);
                string result = await ds.ActionProcedure("crm.SpUsersUpd", json);
                return JsonConvert.DeserializeObject<List<User>?>(result);
            }
            catch (Exception)
            {
                throw;
            }

        }
    }

}
