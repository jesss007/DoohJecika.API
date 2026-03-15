
using DoohJecika.Model.Application.INV;
using DoohJecika.Model.Shared;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Interface.Application.INV
{
    public interface IScreenService
    {
        Task<MvGridConfig<Screen>> GetScreens (MvParamReqOption<ScreenFilter> json);

        Task<List<Screen>?> GetAll();

        Task<List<Screen>?> CreateScreen(Screen screen);

        Task<List<Screen>?> UpdateScreen(Screen screen);

        Task<Screen> DeleteScreen(int Id);

    }
}
