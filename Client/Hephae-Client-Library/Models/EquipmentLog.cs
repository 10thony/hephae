namespace C:\projects\jmartinezcobec\Hephae\Client\Hephae-Client-Library\Models;

public class EquipmentLog
{
    public long LogId { get; set; }
    public Guid? EquipmentId { get; set; }
    public int? LogTypeId { get; set; }
    public string LogNote { get; set; }
    public Guid? LoggedBy { get; set; }
    public DateTimeOffset? LoggedAt { get; set; }
}
