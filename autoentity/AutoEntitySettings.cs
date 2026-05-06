using System.Text.Json;

internal static class AutoEntitySettingsLoader
{
    public static AutoEntitySettings Load(string appSettingsPath)
    {
        if (!File.Exists(appSettingsPath))
        {
            return new AutoEntitySettings();
        }

        using var stream = File.OpenRead(appSettingsPath);
        return JsonSerializer.Deserialize<AutoEntitySettings>(stream) ?? new AutoEntitySettings();
    }
}

internal sealed class AutoEntitySettings
{
    public ConnectionStringsSection? ConnectionStrings { get; set; }
    public string? Schema { get; set; }
    public string? ServerModelsDirectory { get; set; }
    public string? ClientLibraryModelsDirectory { get; set; }
    public string? ServerControllersDirectory { get; set; }
    public string? ServerModelsNamespace { get; set; }
    public string? ClientLibraryModelsNamespace { get; set; }
    public string? ServerControllersNamespace { get; set; }
    public bool? GenerateControllers { get; set; }
    public bool? GenerateUiScaffolding { get; set; }
    public string? ClientUiDirectory { get; set; }
    public string? ClientUiNamespace { get; set; }
}

internal sealed class ConnectionStringsSection
{
    public string? Default { get; set; }
}
