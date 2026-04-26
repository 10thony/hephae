namespace C:\projects\jmartinezcobec\Hephae\Client\Hephae-Client-Library\Models;

public class User
{
    public Guid UserId { get; set; }
    public string Username { get; set; }
    public string Email { get; set; }
    public string FullName { get; set; }
    public int? RoleId { get; set; }
    public string PasswordHash { get; set; }
    public bool? IsActive { get; set; }
    public DateTimeOffset? CreatedAt { get; set; }
    public DateTimeOffset? UpdatedAt { get; set; }
}
