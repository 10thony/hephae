using System.Text;
using System.Text.Json;
using Npgsql;

#region start of functional section of program
const string outputDirectoryName = "models";
const string serverNameSpaceValue = "Server.Models";
const string clientLibraryNameSpaceValue = "Hephae.Client.Library.Models";
const string serverControllersNameSpaceValue = "Server.Controllers";
const string clientUiNamespaceValue = "Hephae.Client.UI.Generated";

var projectDirectory = Directory.GetCurrentDirectory();
var appSettingsPath = Path.Combine(projectDirectory, "appsettings.json");
var appSettings = ResolveAppSettings(appSettingsPath);
var envConnection = Environment.GetEnvironmentVariable("ConnectionStrings__Default");

string connectionString = !string.IsNullOrWhiteSpace(envConnection)? envConnection
    : appSettings.ConnectionStrings?.Default ?? string.Empty;

string serverModelDirectoryValue = appSettings.ServerModelsDirectory ?? string.Empty;

string clientLibraryModelDirectoryValue = appSettings.ClientLibraryModelsDirectory ?? string.Empty;

string serverControllersDirectoryValue = appSettings.ServerControllersDirectory ?? string.Empty;

string serverModelNamespaceValue = appSettings.ServerModelsNamespace ?? serverNameSpaceValue;

string clientLibraryModelNamespaceValue = appSettings.ClientLibraryModelsNamespace ?? clientLibraryNameSpaceValue;

string serverControllersNamespaceValue = appSettings.ServerControllersNamespace ?? serverControllersNameSpaceValue;

bool generateControllers = appSettings.GenerateControllers ?? true;

bool generateUiScaffolding = appSettings.GenerateUiScaffolding ?? false;

string clientUiDirectoryValue = appSettings.ClientUiDirectory ?? string.Empty;

string clientUiNamespace = appSettings.ClientUiNamespace ?? clientUiNamespaceValue;

if (string.IsNullOrWhiteSpace(connectionString))
{
    Console.Error.WriteLine("No connection string found. Set ConnectionStrings__Default or appsettings.json:ConnectionStrings.Default.");
    return;
}

var tables = await ReadSchemaAsync(connectionString);
if (tables.Count == 0)
{
    Console.WriteLine("No user tables found in the connected database.");
    return;
}

if (String.IsNullOrEmpty(serverModelDirectoryValue))
{
    Console.WriteLine("Please Set Server Model Directory Value in appsettings.json");
    return;
}


if (String.IsNullOrEmpty(clientLibraryModelDirectoryValue))
{
    Console.WriteLine("Please set ClientLibraryModelsDirectory in appsettings.json.");
    return;
}

if (generateControllers && String.IsNullOrEmpty(serverControllersDirectoryValue))
{
    Console.WriteLine("Please set ServerControllersDirectory in appsettings.json when GenerateControllers is true.");
    return;
}

if (generateUiScaffolding && string.IsNullOrWhiteSpace(clientUiDirectoryValue))
{
    Console.WriteLine("Please set ClientUiDirectory in appsettings.json when GenerateUiScaffolding is true.");
    return;
}

var modelsDirectory = Path.Combine(projectDirectory, outputDirectoryName);
Directory.CreateDirectory(modelsDirectory);
Directory.CreateDirectory(serverModelDirectoryValue);
Directory.CreateDirectory(clientLibraryModelDirectoryValue);
if (generateControllers)
{
    Directory.CreateDirectory(serverControllersDirectoryValue);
}

var generatedUiRootDirectory = string.Empty;
var generatedEntityFormsDirectory = string.Empty;
var generatedEntityListsDirectory = string.Empty;

if (generateUiScaffolding)
{
    generatedUiRootDirectory = Path.Combine(clientUiDirectoryValue, "Generated");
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


#region the meat and potatoes
foreach (var table in tables)
{
    var className = ToPascalCase(table.TableName);
    var clientPath = Path.Combine(clientLibraryModelDirectoryValue, $"{className}.cs");
    var serverPath = Path.Combine(serverModelDirectoryValue, $"{className}.cs");
    await File.WriteAllTextAsync(clientPath, BuildClassSource(clientLibraryModelNamespaceValue, className, table.Columns));
    await File.WriteAllTextAsync(serverPath, BuildClassSource(serverModelNamespaceValue, className, table.Columns));

    if (generateUiScaffolding)
    {
        uiEntityClassNames.Add(className);

        var formPagePath = Path.Combine(generatedEntityFormsDirectory, $"{className}FormPage.cs");
        var formPageSource = BuildEntityFormPageSource(clientUiNamespace, className, table.Columns, table.PrimaryKeyColumns);
        await File.WriteAllTextAsync(formPagePath, formPageSource);
        generatedFormPageCount++;

        var entityListPagePath = Path.Combine(generatedEntityListsDirectory, $"{className}ListPage.cs");
        var entityListPageSource = BuildEntityListPageSource(clientUiNamespace, className, table.Columns);
        await File.WriteAllTextAsync(entityListPagePath, entityListPageSource);
        generatedEntityListPageCount++;
    }

    if (!generateControllers)
    {
        if (!generateUiScaffolding)
        {
            continue;
        }
    }

    if (generateControllers && table.PrimaryKeyColumns.Count != 1)
    {
        skippedControllerCount++;
        Console.WriteLine($"Skipped controller for {table.SchemaName}.{table.TableName}: expected exactly 1 primary key column.");
        continue;
    }

    if (generateControllers)
    {
        var primaryKey = table.PrimaryKeyColumns[0];
        var controllerPath = Path.Combine(serverControllersDirectoryValue, $"{className}Controller.cs");
        var controllerSource = BuildControllerSource(
            serverControllersNamespaceValue,
            serverModelNamespaceValue,
            className,
            primaryKey.PropertyName,
            primaryKey.CSharpType);
        await File.WriteAllTextAsync(controllerPath, controllerSource);
        generatedControllerCount++;
    }
}

#endregion

if (generateUiScaffolding)
{
    var unifiedPagePath = Path.Combine(generatedUiRootDirectory, "Pages", "EntitiesPage.cs");
    var unifiedPageSource = BuildUnifiedEntitiesPageSource(clientUiNamespace, uiEntityClassNames);
    await File.WriteAllTextAsync(unifiedPagePath, unifiedPageSource);
    generatedUnifiedListPageCount = 1;
}

Console.WriteLine($"Generated {tables.Count} model files in '{modelsDirectory}'.");
if (generateControllers)
{
    Console.WriteLine($"Generated {generatedControllerCount} controllers. Skipped {skippedControllerCount} due to missing/composite primary keys.");
}
if (generateUiScaffolding)
{
    Console.WriteLine($"Generated {generatedFormPageCount} entity form pages.");
    Console.WriteLine($"Generated {generatedEntityListPageCount} entity list pages.");
    Console.WriteLine($"Generated {generatedUnifiedListPageCount} unified entities page in '{generatedUiRootDirectory}'.");
}
#endregion


#region start of helper methods and types
static AppSettings ResolveAppSettings(string appSettingsPath)
{
    if (!File.Exists(appSettingsPath))
    {
        return new AppSettings();
    }

    using var stream = File.OpenRead(appSettingsPath);
    var json = JsonSerializer.Deserialize<AppSettings>(stream);
    return json as AppSettings ?? new AppSettings();
}

static async Task<List<TableDefinition>> ReadSchemaAsync(string connectionString)
{
    const string sql = """
        SELECT
            c.table_schema,
            c.table_name,
            c.column_name,
            c.is_nullable,
            c.udt_name,
            tc.constraint_type,
            kcu.ordinal_position
        FROM information_schema.columns c
        JOIN information_schema.tables t
          ON c.table_schema = t.table_schema
         AND c.table_name = t.table_name
        LEFT JOIN information_schema.key_column_usage kcu
          ON c.table_schema = kcu.table_schema
         AND c.table_name = kcu.table_name
         AND c.column_name = kcu.column_name
        LEFT JOIN information_schema.table_constraints tc
          ON kcu.constraint_name = tc.constraint_name
         AND kcu.table_schema = tc.table_schema
         AND kcu.table_name = tc.table_name
        WHERE t.table_type = 'BASE TABLE'
          AND c.table_schema NOT IN ('pg_catalog', 'information_schema')
        ORDER BY c.table_schema, c.table_name, c.ordinal_position, kcu.ordinal_position;
        """;

    var tableMap = new Dictionary<string, TableDefinition>(StringComparer.OrdinalIgnoreCase);

    await using var connection = new NpgsqlConnection(connectionString);
    await connection.OpenAsync();

    await using var command = new NpgsqlCommand(sql, connection);
    await using var reader = await command.ExecuteReaderAsync();

    while (await reader.ReadAsync())
    {
        var schema = reader.GetString(0);
        var tableName = reader.GetString(1);
        var columnName = reader.GetString(2);
        var isNullable = string.Equals(reader.GetString(3), "YES", StringComparison.OrdinalIgnoreCase);
        var postgresType = reader.GetString(4);
        var constraintType = reader.IsDBNull(5) ? string.Empty : reader.GetString(5);
        var primaryKeyPosition = reader.IsDBNull(6) ? (int?)null : reader.GetInt32(6);

        var key = $"{schema}.{tableName}";
        if (!tableMap.TryGetValue(key, out var table))
        {
            table = new TableDefinition(schema, tableName);
            tableMap[key] = table;
        }

        var csharpType = MapToCSharpType(postgresType, isNullable);
        var column = new ColumnDefinition(columnName, postgresType, csharpType, isNullable);
        table.Columns.Add(column);

        if (string.Equals(constraintType, "PRIMARY KEY", StringComparison.OrdinalIgnoreCase) && primaryKeyPosition.HasValue)
        {
            table.PrimaryKeyColumns.Add(new PrimaryKeyDefinition(primaryKeyPosition.Value, ToPascalCase(columnName), MapToCSharpType(postgresType, false)));
        }
    }

    foreach (var table in tableMap.Values)
    {
        table.PrimaryKeyColumns.Sort(static (left, right) => left.OrdinalPosition.CompareTo(right.OrdinalPosition));
    }

    return tableMap.Values.ToList();
}

static string BuildClassSource(string modelNamespace, string className, List<ColumnDefinition> columns)
{
    var sb = new StringBuilder();
    sb.AppendLine("namespace " + modelNamespace + ";");
    sb.AppendLine();
    sb.AppendLine($"public class {className}");
    sb.AppendLine("{");

    foreach (var column in columns)
    {
        var propertyName = ToPascalCase(column.ColumnName);
        var propertyType = MapToCSharpType(column.PostgresType, column.IsNullable);
        sb.AppendLine($"    public {propertyType} {propertyName} {{ get; set; }}");
    }

    sb.AppendLine("}");
    return sb.ToString();
}

static string BuildControllerSource(
    string controllerNamespace,
    string modelNamespace,
    string className,
    string primaryKeyName,
    string primaryKeyType)
{
    var sb = new StringBuilder();
    sb.AppendLine("using Microsoft.AspNetCore.Http;");
    sb.AppendLine("using Microsoft.AspNetCore.Mvc;");
    sb.AppendLine($"using {modelNamespace};");
    sb.AppendLine();
    sb.AppendLine($"namespace {controllerNamespace};");
    sb.AppendLine();
    sb.AppendLine("[ApiController]");
    sb.AppendLine("[Route(\"api/[controller]\")]");
    sb.AppendLine($"public sealed class {className}Controller : ControllerBase");
    sb.AppendLine("{");
    sb.AppendLine("    [HttpGet]");
    sb.AppendLine($"    public ActionResult<IEnumerable<{className}>> GetAll()");
    sb.AppendLine("    {");
    sb.AppendLine("        return StatusCode(StatusCodes.Status501NotImplemented);");
    sb.AppendLine("    }");
    sb.AppendLine();
    sb.AppendLine("    [HttpGet(\"{id}\")]");
    sb.AppendLine($"    public ActionResult<{className}> GetById([FromRoute] {primaryKeyType} id)");
    sb.AppendLine("    {");
    sb.AppendLine("        return StatusCode(StatusCodes.Status501NotImplemented);");
    sb.AppendLine("    }");
    sb.AppendLine();
    sb.AppendLine("    [HttpPost]");
    sb.AppendLine($"    public ActionResult<{className}> Create([FromBody] {className} model)");
    sb.AppendLine("    {");
    sb.AppendLine("        return StatusCode(StatusCodes.Status501NotImplemented);");
    sb.AppendLine("    }");
    sb.AppendLine();
    sb.AppendLine("    [HttpPut(\"{id}\")]");
    sb.AppendLine($"    public IActionResult Update([FromRoute] {primaryKeyType} id, [FromBody] {className} model)");
    sb.AppendLine("    {");
    sb.AppendLine($"        if (!Equals(model.{primaryKeyName}, id))");
    sb.AppendLine("        {");
    sb.AppendLine("            return BadRequest(\"Route id does not match model key.\");");
    sb.AppendLine("        }");
    sb.AppendLine();
    sb.AppendLine("        return StatusCode(StatusCodes.Status501NotImplemented);");
    sb.AppendLine("    }");
    sb.AppendLine();
    sb.AppendLine("    [HttpDelete(\"{id}\")]");
    sb.AppendLine($"    public IActionResult Delete([FromRoute] {primaryKeyType} id)");
    sb.AppendLine("    {");
    sb.AppendLine("        return StatusCode(StatusCodes.Status501NotImplemented);");
    sb.AppendLine("    }");
    sb.AppendLine("}");
    return sb.ToString();
}

static string BuildEntityFormPageSource(
    string uiNamespace,
    string className,
    List<ColumnDefinition> columns,
    List<PrimaryKeyDefinition> primaryKeys)
{
    var sb = new StringBuilder();
    sb.AppendLine("// <auto-generated />");
    sb.AppendLine("using Microsoft.Maui.Controls;");
    sb.AppendLine("using Microsoft.Maui.Layouts;");
    sb.AppendLine("using System.Globalization;");
    sb.AppendLine();
    sb.AppendLine($"namespace {uiNamespace}.Pages.Entities;");
    sb.AppendLine();
    sb.AppendLine($"public sealed class {className}FormPage : ContentPage");
    sb.AppendLine("{");
    sb.AppendLine("    private readonly Dictionary<string, View> _fieldMap = new(StringComparer.OrdinalIgnoreCase);");
    sb.AppendLine();
    sb.AppendLine($"    public {className}FormPage()");
    sb.AppendLine("    {");
    sb.AppendLine($"        Title = \"{className} Form\";");
    sb.AppendLine("        var layout = new VerticalStackLayout");
    sb.AppendLine("        {");
    sb.AppendLine("            Spacing = 10,");
    sb.AppendLine("            Padding = 16");
    sb.AppendLine("        };");
    sb.AppendLine();

    foreach (var column in columns)
    {
        var propertyName = ToPascalCase(column.ColumnName);
        var labelText = ToDisplayLabel(column.ColumnName);
        var controlVariableName = $"{propertyName}Control";
        var isPrimaryKey = IsPrimaryKeyColumn(column.ColumnName, primaryKeys);
        var isSystemManaged = IsSystemManagedColumn(column.ColumnName);
        var isReadOnly = isPrimaryKey || isSystemManaged;

        sb.AppendLine($"        layout.Children.Add(new Label {{ Text = \"{EscapeStringLiteral(labelText)}\" }});");
        sb.AppendLine($"        var {controlVariableName} = {BuildControlExpression(column, isReadOnly)};");
        sb.AppendLine($"        _fieldMap[\"{propertyName}\"] = {controlVariableName};");
        sb.AppendLine($"        layout.Children.Add({controlVariableName});");
        sb.AppendLine();
    }

    sb.AppendLine("        var saveButton = new Button { Text = \"Save\" };");
    sb.AppendLine("        saveButton.Clicked += OnSaveClicked;");
    sb.AppendLine("        layout.Children.Add(saveButton);");
    sb.AppendLine();
    sb.AppendLine("        Content = new ScrollView { Content = layout };");
    sb.AppendLine("    }");
    sb.AppendLine();
    sb.AppendLine("    private async void OnSaveClicked(object? sender, EventArgs e)");
    sb.AppendLine("    {");
    sb.AppendLine("        // TODO: wire generated fields to your API client and persistence flow.");
    sb.AppendLine("        await DisplayAlert(\"Scaffold\", \"Save handler not wired yet.\", \"OK\");");
    sb.AppendLine("    }");
    sb.AppendLine("}");
    return sb.ToString();
}

static string BuildEntityListPageSource(
    string uiNamespace,
    string className,
    List<ColumnDefinition> columns)
{
    var titleCandidate = columns.Count > 0 ? ToPascalCase(columns[0].ColumnName) : "Name";

    var sb = new StringBuilder();
    sb.AppendLine("// <auto-generated />");
    sb.AppendLine("using Microsoft.Maui.Controls;");
    sb.AppendLine("using Microsoft.Maui.Layouts;");
    sb.AppendLine();
    sb.AppendLine($"namespace {uiNamespace}.Pages.List;");
    sb.AppendLine();
    sb.AppendLine($"public sealed class {className}ListPage : ContentPage");
    sb.AppendLine("{");
    sb.AppendLine($"    public {className}ListPage()");
    sb.AppendLine("    {");
    sb.AppendLine($"        Title = \"{className} List\";");
    sb.AppendLine();
    sb.AppendLine("        var items = new List<Dictionary<string, string>>();");
    sb.AppendLine("        var collection = new CollectionView");
    sb.AppendLine("        {");
    sb.AppendLine("            ItemsSource = items,");
    sb.AppendLine("            ItemTemplate = new DataTemplate(() =>");
    sb.AppendLine("            {");
    sb.AppendLine("                var title = new Label { FontAttributes = FontAttributes.Bold };");
    sb.AppendLine($"                title.SetBinding(Label.TextProperty, \"[{titleCandidate}]\");");
    sb.AppendLine("                return new VerticalStackLayout");
    sb.AppendLine("                {");
    sb.AppendLine("                    Padding = 12,");
    sb.AppendLine("                    Children = { title }");
    sb.AppendLine("                };");
    sb.AppendLine("            })");
    sb.AppendLine("        };");
    sb.AppendLine();
    sb.AppendLine("        var addButton = new Button { Text = \"Add New\" };");
    sb.AppendLine($"        addButton.Clicked += async (_, _) => await Navigation.PushAsync(new Pages.Entities.{className}FormPage());");
    sb.AppendLine();
    sb.AppendLine("        Content = new VerticalStackLayout");
    sb.AppendLine("        {");
    sb.AppendLine("            Padding = 16,");
    sb.AppendLine("            Spacing = 12,");
    sb.AppendLine("            Children = { addButton, collection }");
    sb.AppendLine("        };");
    sb.AppendLine("    }");
    sb.AppendLine("}");
    return sb.ToString();
}

static string BuildUnifiedEntitiesPageSource(string uiNamespace, List<string> entityClassNames)
{
    var sb = new StringBuilder();
    sb.AppendLine("// <auto-generated />");
    sb.AppendLine("using Microsoft.Maui.Controls;");
    sb.AppendLine("using Microsoft.Maui.Layouts;");
    sb.AppendLine();
    sb.AppendLine($"namespace {uiNamespace}.Pages;");
    sb.AppendLine();
    sb.AppendLine("public sealed class EntitiesPage : ContentPage");
    sb.AppendLine("{");
    sb.AppendLine("    public EntitiesPage()");
    sb.AppendLine("    {");
    sb.AppendLine("        Title = \"Entities\";");
    sb.AppendLine("        var layout = new VerticalStackLayout");
    sb.AppendLine("        {");
    sb.AppendLine("            Padding = 16,");
    sb.AppendLine("            Spacing = 8");
    sb.AppendLine("        };");
    sb.AppendLine();

    foreach (var entity in entityClassNames.OrderBy(static name => name, StringComparer.OrdinalIgnoreCase))
    {
        sb.AppendLine($"        var {entity}Button = new Button {{ Text = \"{EscapeStringLiteral(entity)}\" }};");
        sb.AppendLine($"        {entity}Button.Clicked += async (_, _) => await Navigation.PushAsync(new {uiNamespace}.Pages.List.{entity}ListPage());");
        sb.AppendLine($"        layout.Children.Add({entity}Button);");
        sb.AppendLine();
    }

    sb.AppendLine("        Content = new ScrollView { Content = layout };");
    sb.AppendLine("    }");
    sb.AppendLine("}");
    return sb.ToString();
}

static bool IsPrimaryKeyColumn(string columnName, List<PrimaryKeyDefinition> primaryKeys)
{
    return primaryKeys.Any(pk => string.Equals(pk.PropertyName, ToPascalCase(columnName), StringComparison.OrdinalIgnoreCase));
}

static bool IsSystemManagedColumn(string columnName)
{
    var normalized = columnName.Trim().ToLowerInvariant();
    return normalized is "created_at"
        or "updated_at"
        or "deleted_at"
        or "createdon"
        or "updatedon"
        or "deletedon"
        or "createddate"
        or "updateddate"
        or "deleteddate";
}

static string ToDisplayLabel(string columnName)
{
    var words = columnName
        .Replace("-", "_", StringComparison.Ordinal)
        .Split('_', StringSplitOptions.RemoveEmptyEntries)
        .Select(static part => char.ToUpperInvariant(part[0]) + part[1..].ToLowerInvariant());
    var label = string.Join(" ", words);
    return string.IsNullOrWhiteSpace(label) ? columnName : label;
}

static string BuildControlExpression(ColumnDefinition column, bool isReadOnly)
{
    var postgresType = column.PostgresType.ToLowerInvariant();
    var readOnlyClause = isReadOnly ? ", IsEnabled = false" : string.Empty;
    var placeholderValue = EscapeStringLiteral($"{ToDisplayLabel(column.ColumnName)}{(column.IsNullable ? " (optional)" : string.Empty)}");

    return postgresType switch
    {
        "bool" => $"new Switch {{ IsEnabled = {(isReadOnly ? "false" : "true")} }}",
        "date" => $"new DatePicker {{ Format = \"yyyy-MM-dd\"{readOnlyClause} }}",
        "timestamp" or "timestamptz" => $"new DatePicker {{ Format = \"yyyy-MM-dd\"{readOnlyClause} }}",
        "time" or "timetz" => $"new TimePicker {{ Format = \"t\"{readOnlyClause} }}",
        _ => $"new Entry {{ Placeholder = \"{placeholderValue}\"{readOnlyClause} }}"
    };
}

static string EscapeStringLiteral(string value)
{
    return value.Replace("\\", "\\\\", StringComparison.Ordinal).Replace("\"", "\\\"", StringComparison.Ordinal);
}

static string MapToCSharpType(string postgresType, bool isNullable)
{
    var baseType = postgresType.ToLowerInvariant() switch
    {
        "int2" => "short",
        "int4" => "int",
        "int8" => "long",
        "float4" => "float",
        "float8" => "double",
        "numeric" => "decimal",
        "money" => "decimal",
        "bool" => "bool",
        "date" => "DateOnly",
        "timestamp" => "DateTime",
        "timestamptz" => "DateTimeOffset",
        "time" => "TimeOnly",
        "timetz" => "DateTimeOffset",
        "uuid" => "Guid",
        "json" => "string",
        "jsonb" => "string",
        "text" => "string",
        "varchar" => "string",
        "bpchar" => "string",
        "char" => "string",
        "bytea" => "byte[]",
        _ => "string"
    };

    if (!isNullable || baseType is "string" or "byte[]")
    {
        return baseType;
    }

    return $"{baseType}?";
}

static string ToPascalCase(string identifier)
{
    var parts = identifier
        .Split(new[] { '_', '-', ' ' }, StringSplitOptions.RemoveEmptyEntries)
        .Select(static part => char.ToUpperInvariant(part[0]) + part[1..].ToLowerInvariant());
    return string.Concat(parts);
}

file sealed class AppSettings
{
    public ConnectionStringsSection? ConnectionStrings { get; set; }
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

file sealed class ConnectionStringsSection
{
    public string? Default { get; set; }
}

file sealed class TableDefinition(string schemaName, string tableName)
{
    public string SchemaName { get; } = schemaName;
    public string TableName { get; } = tableName;
    public List<ColumnDefinition> Columns { get; } = [];
    public List<PrimaryKeyDefinition> PrimaryKeyColumns { get; } = [];
}

file sealed class ColumnDefinition(string columnName, string postgresType, string cSharpType, bool isNullable)
{
    public string ColumnName { get; } = columnName;
    public string PostgresType { get; } = postgresType;
    public string CSharpType { get; } = cSharpType;
    public bool IsNullable { get; } = isNullable;
}

file sealed class PrimaryKeyDefinition(int ordinalPosition, string propertyName, string cSharpType)
{
    public int OrdinalPosition { get; } = ordinalPosition;
    public string PropertyName { get; } = propertyName;
    public string CSharpType { get; } = cSharpType;
}
#endregion