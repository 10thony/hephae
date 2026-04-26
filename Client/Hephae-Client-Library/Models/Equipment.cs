namespace C:\projects\jmartinezcobec\Hephae\Client\Hephae-Client-Library\Models;

public class Equipment
{
    public Guid ItemId { get; set; }
    public string Sku { get; set; }
    public string Name { get; set; }
    public string Description { get; set; }
    public int? CategoryId { get; set; }
    public int? UnitId { get; set; }
    public int? ReorderQty { get; set; }
    public DateTimeOffset? CreatedAt { get; set; }
    public DateTimeOffset? UpdatedAt { get; set; }
    public string SerialNo { get; set; }
    public string Model { get; set; }
    public string Manufacturer { get; set; }
    public DateOnly? PurchaseDate { get; set; }
    public DateOnly? WarrantyExp { get; set; }
    public string Location { get; set; }
    public int? StatusId { get; set; }
    public Guid? AssignedTo { get; set; }
}
