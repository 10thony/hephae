internal sealed class TableDefinition(string schemaName, string tableName)
{
    public string SchemaName { get; } = schemaName;
    public string TableName { get; } = tableName;
    public List<ColumnDefinition> Columns { get; } = [];
    public List<PrimaryKeyDefinition> PrimaryKeyColumns { get; } = [];
}

internal sealed class ColumnDefinition(string columnName, string databaseType, string cSharpType, bool isNullable)
{
    public string ColumnName { get; } = columnName;
    public string DatabaseType { get; } = databaseType;
    public string CSharpType { get; } = cSharpType;
    public bool IsNullable { get; } = isNullable;
}

internal sealed class PrimaryKeyDefinition(int ordinalPosition, string propertyName, string cSharpType)
{
    public int OrdinalPosition { get; } = ordinalPosition;
    public string PropertyName { get; } = propertyName;
    public string CSharpType { get; } = cSharpType;
}
