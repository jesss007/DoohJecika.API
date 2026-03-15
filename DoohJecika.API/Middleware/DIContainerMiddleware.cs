using DoohJecika.DataAccess;
using DoohJecika.Interface.Application.CORE;
using DoohJecika.Interface.Application.INV;
using DoohJecika.Service.Application;

namespace DoohJecika.API.Middleware
{
    public static class DIContainerMiddleware
    {
        public static IServiceCollection AppCoreServices (this IServiceCollection services)
        {
            services.AddScoped<IDataAccessService, DataAccessService>();
            services.AddScoped<IScreenService, ScreenService>();
            services.AddScoped<ITenantService, TenantService>();
            services.AddScoped<IUserService, UserService>();

            return services;
        }
    }
}
