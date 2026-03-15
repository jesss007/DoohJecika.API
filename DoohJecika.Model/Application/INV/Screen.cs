using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace DoohJecika.Model.Application.INV
{
    public class Screen
    {
        public int Id { get; set; }
        public string? Name { get; set; }
        public string? Location { get; set; }
        public bool IsActive { get; set; } = true;
        public int? TenantId { get; set; }
        public string? Orientation { get; set; } 
        public string? Specification { get; set; }
        public string? PlacementType { get; set; }
        public int? AvgAudienceCount { get; set; }
        public string? OpenTime { get; set; }
        public string? CloseTime { get; set; }
        public DateTime? CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
        public bool IsDigital { get; set; }
        public decimal? PricePerContact { get; set; }
        public int CreatedBy { get; set; }
        public int? UpdatedBy { get; set; }

        public bool IsDeleted { get; set; } = false;

    }

    public class ScreenFilter
    {
        public required string Name { get; set; }
        public required int TenantId { get; set; }
        public required bool IsActive { get; set; }
    }

}
