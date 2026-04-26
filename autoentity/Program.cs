using System.Text;
using System.Text.Json;
using Npgsql;

const string outputDirectoryName = "models";
const string serverModelDirectoryName = "ServerModelsDirectory";
const string clientLibraryModelDirectoryName = "ClientLibraryModelsDirectory";
const string clientLibraryNameSpaceValue = "Hephae-Client-Library.Models";
const string serverNameSpaceValue = "Hephae.Server.Models";

var projectDirectory = Directory.GetCurrentDirectory();
var appSettingsPath = Path.Combine(projectDirectory, "appsettings.json");
var appSettings = ResolveAppSettings(appSettingsPath);
string connectionString = appSettings.ConnectionStrings?.Default ?? string.Empty;
string serverModelDirectoryValue = appSettings.ServerModelsDirectory ?? string.Empty;
string clientLibraryModelDirectoryValue = appSettings.ClientLibraryModelsDirectory ?? string.Empty;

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
    Console.WriteLine("Please Set Server Model Directory Value in appsettings.json");
    return;
}

var modelsDirectory = Path.Combine(projectDirectory, outputDirectoryName);
Directory.CreateDirectory(modelsDirectory);

foreach (var table in tables)
{
    var className = ToPascalCase(table.TableName);
    var clientPath = Path.Combine(clientLibraryModelDirectoryValue, $"{className}.cs");
    var serverPath = Path.Combine(serverModelDirectoryValue, $"{className}.cs");
    await File.WriteAllTextAsync(clientPath, BuildClassSource(clientLibraryModelDirectoryValue, className, table.Columns));
    await File.WriteAllTextAsync(serverPath, BuildClassSource(serverModelDirectoryValue, className, table.Columns));
}

Console.WriteLine($"Generated {tables.Count} model files in '{modelsDirectory}'.");

static AppSettings ResolveAppSettings(string appSettingsPath)
{
    var envConnection = Environment.GetEnvironmentVariable("ConnectionStrings__Default");
    if (!string.IsNullOrWhiteSpace(envConnection) ||
        !File.Exists(appSettingsPath))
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
            c.udt_name
        FROM information_schema.columns c
        JOIN information_schema.tables t
          ON c.table_schema = t.table_schema
         AND c.table_name = t.table_name
        WHERE t.table_type = 'BASE TABLE'
          AND c.table_schema NOT IN ('pg_catalog', 'information_schema')
        ORDER BY c.table_schema, c.table_name, c.ordinal_position;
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

        var key = $"{schema}.{tableName}";
        if (!tableMap.TryGetValue(key, out var table))
        {
            table = new TableDefinition(schema, tableName);
            tableMap[key] = table;
        }

        table.Columns.Add(new ColumnDefinition(columnName, postgresType, isNullable));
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
}

file sealed class ColumnDefinition(string columnName, string postgresType, bool isNullable)
{
    public string ColumnName { get; } = columnName;
    public string PostgresType { get; } = postgresType;
    public bool IsNullable { get; } = isNullable;
}
