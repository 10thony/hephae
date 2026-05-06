var projectDirectory = Directory.GetCurrentDirectory();
var appSettingsPath = Path.Combine(projectDirectory, "appsettings.json");
var settings = AutoEntitySettingsLoader.Load(appSettingsPath);
var generator = new AutoEntityGenerator(settings);
var exitCode = await generator.RunAsync(projectDirectory);
Environment.ExitCode = exitCode;