namespace C:\projects\jmartinezcobec\Hephae\Client\Hephae-Client-Library\Models;

public class Item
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
}
