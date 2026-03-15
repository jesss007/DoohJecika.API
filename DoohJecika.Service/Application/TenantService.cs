using DoohJecika.DataAccess;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Model.Application.CORE;
using DoohJecika.Model.Application.INV;
using DoohJecika.Model.Shared;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Service.Application
{
    public class TenantService(IDataAccessService ds) : ITenantService
    {
        public async Task<List<Tenant>?> FilterTenants(MvParamReqOption<TenantFilter> json)
        {
            try
            {
                string result = await ds.RetrievalProcedure(
                    "crm.SpTenantSel",
                    JsonConvert.SerializeObject(json));

                return JsonConvert.DeserializeObject<List<Tenant>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }

        public async Task<List<Tenant>?> GetTenants()
        {
            try
            {
                string json = JsonConvert.SerializeObject(new { });
                string result = await ds.RetrievalProcedure("crm.SpTenantDropdownSel", json);
                return JsonConvert.DeserializeObject<List<Tenant>?>(result);
            }
            catch (Exception)
            {
                throw;
            }

        }

        public async Task<List<Tenant>?> UpsertTenant(List<Tenant> tenants)
        {
            try
            {
                string json = JsonConvert.SerializeObject(tenants);
                string result = await ds.ActionProcedure("crm.SpTenantTsk", json);
                return JsonConvert.DeserializeObject<List<Tenant>?>(result);
            }
            catch (Exception)
            {
                throw;
            }
        }
    }
}
