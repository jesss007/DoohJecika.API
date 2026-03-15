using DoohJecika.Model.Application.CORE;
using DoohJecika.Model.Shared;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Interface.Application.CORE
{
    public interface ITenantService
    {
        Task<List<Tenant>?> UpsertTenant(List<Tenant> tenants);

        Task<List<Tenant>?> GetTenants();

        Task<List<Tenant>?> FilterTenants(MvParamReqOption<TenantFilter> json);
    }
}
