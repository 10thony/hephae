internal sealed class AutoEntityGenerator(AutoEntitySettings settings)
{
    private const string OutputDirectoryName = "models";
    private const string DefaultServerNamespace = "Server.Models";
    private const string DefaultClientLibraryNamespace = "Hephae.Client.Library.Models";
    private const string DefaultControllersNamespace = "Server.Controllers";
    private const string DefaultClientUiNamespace = "Hephae.Client.UI.Generated";
    private const string DefaultSchema = "INV";

    public async Task<int> RunAsync(string projectDirectory)
    {
        var envConnection = Environment.GetEnvironmentVariable("ConnectionStrings__Default");
        var envSchema = Environment.GetEnvironmentVariable("Schema");

        var connectionString = !string.IsNullOrWhiteSpace(envConnection)
            ? envConnection
            : settings.ConnectionStrings?.Default ?? string.Empty;
        var schemaName = !string.IsNullOrWhiteSpace(envSchema)
            ? envSchema
            : settings.Schema ?? DefaultSchema;

        if (string.IsNullOrWhiteSpace(connectionString))
        {
            Console.Error.WriteLine("No connection string found. Set ConnectionStrings__Default or appsettings.json:ConnectionStrings.Default.");
            return 1;
        }

        var options = BuildOptions();
        if (!ValidateOptions(options))
        {
            return 1;
        }

        var tables = await SchemaReader.ReadSchemaAsync(connectionString, schemaName);
        if (tables.Count == 0)
        {
            Console.WriteLine("No user tables found in the connected database.");
            return 0;
        }

        var generated = await GenerateFilesAsync(projectDirectory, options, tables);

        var modelsDirectory = Path.Combine(projectDirectory, OutputDirectoryName);
        Console.WriteLine($"Generated {tables.Count} model files in '{modelsDirectory}'.");
        if (options.GenerateControllers)
        {
            Console.WriteLine($"Generated {generated.GeneratedControllerCount} controllers. Skipped {generated.SkippedControllerCount} due to missing/composite primary keys.");
        }
        if (options.GenerateUiScaffolding)
        {
            Console.WriteLine($"Generated {generated.GeneratedFormPageCount} entity form pages.");
            Console.WriteLine($"Generated {generated.GeneratedEntityListPageCount} entity list pages.");
            Console.WriteLine($"Generated {generated.GeneratedUnifiedListPageCount} unified entities page in '{generated.GeneratedUiRootDirectory}'.");
        }

        return 0;
    }

    private AutoEntityOptions BuildOptions()
    {
        return new AutoEntityOptions(
            settings.ServerModelsDirectory ?? string.Empty,
            settings.ClientLibraryModelsDirectory ?? string.Empty,
            settings.ServerControllersDirectory ?? string.Empty,
            settings.ServerModelsNamespace ?? DefaultServerNamespace,
            settings.ClientLibraryModelsNamespace ?? DefaultClientLibraryNamespace,
            settings.ServerControllersNamespace ?? DefaultControllersNamespace,
            settings.GenerateControllers ?? true,
            settings.GenerateUiScaffolding ?? false,
            settings.ClientUiDirectory ?? string.Empty,
            settings.ClientUiNamespace ?? DefaultClientUiNamespace);
    }

    private static bool ValidateOptions(AutoEntityOptions options)
    {
        if (string.IsNullOrWhiteSpace(options.ServerModelDirectory))
        {
            Console.WriteLine("Please set ServerModelsDirectory in appsettings.json.");
            return false;
        }

        if (string.IsNullOrWhiteSpace(options.ClientLibraryModelDirectory))
        {
            Console.WriteLine("Please set ClientLibraryModelsDirectory in appsettings.json.");
            return false;
        }

        if (options.GenerateControllers && string.IsNullOrWhiteSpace(options.ServerControllersDirectory))
        {
            Console.WriteLine("Please set ServerControllersDirectory in appsettings.json when GenerateControllers is true.");
            return false;
        }

        if (options.GenerateUiScaffolding && string.IsNullOrWhiteSpace(options.ClientUiDirectory))
        {
            Console.WriteLine("Please set ClientUiDirectory in appsettings.json when GenerateUiScaffolding is true.");
            return false;
        }

        return true;
    }

    private static async Task<GenerationResult> GenerateFilesAsync(
        string projectDirectory,
        AutoEntityOptions options,
        List<TableDefinition> tables)
    {
        var modelsDirectory = Path.Combine(projectDirectory, OutputDirectoryName);
        Directory.CreateDirectory(modelsDirectory);
        Directory.CreateDirectory(options.ServerModelDirectory);
        Directory.CreateDirectory(options.ClientLibraryModelDirectory);

        if (options.GenerateControllers)
        {
            Directory.CreateDirectory(options.ServerControllersDirectory);
        }

        var generatedUiRootDirectory = string.Empty;
        var generatedEntityFormsDirectory = string.Empty;
        var generatedEntityListsDirectory = string.Empty;
        if (options.GenerateUiScaffolding)
        {
            generatedUiRootDirectory = Path.Combine(options.ClientUiDirectory, "Generated");
            generatedEntityFormsDirectory = Path.Combine(generatedUiRootDirectory, "Pages", "Entities");
            generatedEntityListsDirectory = Path.Combine(generatedUiRootDirectory, "Pages", "List");
            Directory.CreateDirectory(generatedEntityFormsDirectory);
            Directory.CreateDirectory(generatedEntityListsDirectory);
        }

        var generatedControllerCount = 0;
        var skippedControllerCount = 0;
        var generatedFormPageCount = 0;
        var generatedEntityListPageCount = 0;
        var generatedUnifiedListPageCount = 0;
        var uiEntityClassNames = new List<string>();

        foreach (var table in tables)
        {
            var className = TextUtils.ToPascalCase(table.TableName);
            var clientPath = Path.Combine(options.ClientLibraryModelDirectory, $"{className}.cs");
            var serverPath = Path.Combine(options.ServerModelDirectory, $"{className}.cs");

            await File.WriteAllTextAsync(
                clientPath,
                SourceBuilder.BuildClassSource(options.ClientLibraryModelNamespace, className, table.Columns));
            await File.WriteAllTextAsync(
                serverPath,
                SourceBuilder.BuildClassSource(options.ServerModelNamespace, className, table.Columns));

            if (options.GenerateUiScaffolding)
            {
                uiEntityClassNames.Add(className);
                await File.WriteAllTextAsync(
                    Path.Combine(generatedEntityFormsDirectory, $"{className}FormPage.cs"),
                    SourceBuilder.BuildEntityFormPageSource(options.ClientUiNamespace, className, table.Columns, table.PrimaryKeyColumns));
                generatedFormPageCount++;

                await File.WriteAllTextAsync(
                    Path.Combine(generatedEntityListsDirectory, $"{className}ListPage.cs"),
                    SourceBuilder.BuildEntityListPageSource(options.ClientUiNamespace, className, table.Columns));
                generatedEntityListPageCount++;
            }

            if (!options.GenerateControllers)
            {
                continue;
            }

            if (table.PrimaryKeyColumns.Count != 1)
            {
                skippedControllerCount++;
                Console.WriteLine($"Skipped controller for {table.SchemaName}.{table.TableName}: expected exactly 1 primary key column.");
                continue;
            }

            var primaryKey = table.PrimaryKeyColumns[0];
            await File.WriteAllTextAsync(
                Path.Combine(options.ServerControllersDirectory, $"{className}Controller.cs"),
                SourceBuilder.BuildControllerSource(
                    options.ServerControllersNamespace,
                    options.ServerModelNamespace,
                    className,
                    primaryKey.PropertyName,
                    primaryKey.CSharpType));
            generatedControllerCount++;
        }

        if (options.GenerateUiScaffolding)
        {
            await File.WriteAllTextAsync(
                Path.Combine(generatedUiRootDirectory, "Pages", "EntitiesPage.cs"),
                SourceBuilder.BuildUnifiedEntitiesPageSource(options.ClientUiNamespace, uiEntityClassNames));
            generatedUnifiedListPageCount = 1;
        }

        return new GenerationResult(
            generatedControllerCount,
            skippedControllerCount,
            generatedFormPageCount,
            generatedEntityListPageCount,
            generatedUnifiedListPageCount,
            generatedUiRootDirectory);
    }
}

internal sealed record AutoEntityOptions(
    string ServerModelDirectory,
    string ClientLibraryModelDirectory,
    string ServerControllersDirectory,
    string ServerModelNamespace,
    string ClientLibraryModelNamespace,
    string ServerControllersNamespace,
    bool GenerateControllers,
    bool GenerateUiScaffolding,
    string ClientUiDirectory,
    string ClientUiNamespace);

internal sealed record GenerationResult(
    int GeneratedControllerCount,
    int SkippedControllerCount,
    int GeneratedFormPageCount,
    int GeneratedEntityListPageCount,
    int GeneratedUnifiedListPageCount,
    string GeneratedUiRootDirectory);
