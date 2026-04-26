namespace C:\projects\jmartinezcobec\Hephae\Client\Hephae-Client-Library\Models;

public class ActivityLog
{
    public long ActivityId { get; set; }
    public Guid? UserId { get; set; }
    public string EntityType { get; set; }
    public Guid? EntityId { get; set; }
    public string Action { get; set; }
    public string Payload { get; set; }
    public string IpAddress { get; set; }
    public string UserAgent { get; set; }
    public DateTimeOffset? CreatedAt { get; set; }
}
