using DoohJecika.Model.Application.CORE;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Interface.Application.CORE
{
    public interface IUserService
    {
        Task<List<User>?> BulkInsert(List<User> users);

        Task<List<User>?> BulkUpdate(List<User> users);

        Task<List<User>?> BulkDelete(List<int> ids);
    }
}
