using Oracle.ManagedDataAccess.Client;

internal static class SchemaReader
{
    public static async Task<List<TableDefinition>> ReadSchemaAsync(string connectionString, string schemaName)
    {
        const string sql = """
            SELECT
                c.owner,
                c.table_name,
                c.column_name,
                c.nullable,
                c.data_type,
                c.data_precision,
                c.data_scale,
                pk.position
            FROM all_tab_columns c
            JOIN all_tables t
              ON c.owner = t.owner
             AND c.table_name = t.table_name
            LEFT JOIN (
                SELECT
                    acc.owner,
                    acc.table_name,
                    acc.column_name,
                    acc.position
                FROM all_constraints ac
                JOIN all_cons_columns acc
                  ON ac.owner = acc.owner
                 AND ac.constraint_name = acc.constraint_name
                 AND ac.table_name = acc.table_name
                WHERE ac.constraint_type = 'P'
            ) pk
              ON c.owner = pk.owner
             AND c.table_name = pk.table_name
             AND c.column_name = pk.column_name
            WHERE c.owner = :owner
            ORDER BY c.owner, c.table_name, c.column_id, pk.position;
            """;

        var tableMap = new Dictionary<string, TableDefinition>(StringComparer.OrdinalIgnoreCase);

        await using var connection = new OracleConnection(connectionString);
        await connection.OpenAsync();

        await using var command = new OracleCommand(sql, connection)
        {
            BindByName = true
        };
        command.Parameters.Add(new OracleParameter("owner", schemaName.ToUpperInvariant()));
        await using var reader = await command.ExecuteReaderAsync();

        while (await reader.ReadAsync())
        {
            var schema = reader.GetString(0);
            var tableName = reader.GetString(1);
            var columnName = reader.GetString(2);
            var isNullable = string.Equals(reader.GetString(3), "Y", StringComparison.OrdinalIgnoreCase);
            var oracleType = reader.GetString(4);
            var dataPrecision = reader.IsDBNull(5) ? (int?)null : reader.GetInt32(5);
            var dataScale = reader.IsDBNull(6) ? (int?)null : reader.GetInt32(6);
            var primaryKeyPosition = reader.IsDBNull(7) ? (int?)null : reader.GetInt32(7);

            var key = $"{schema}.{tableName}";
            if (!tableMap.TryGetValue(key, out var table))
            {
                table = new TableDefinition(schema, tableName);
                tableMap[key] = table;
            }

            var csharpType = TypeMapper.MapToCSharpType(oracleType, dataPrecision, dataScale, isNullable);
            table.Columns.Add(new ColumnDefinition(columnName, oracleType, csharpType, isNullable));

            if (primaryKeyPosition.HasValue)
            {
                table.PrimaryKeyColumns.Add(
                    new PrimaryKeyDefinition(
                        primaryKeyPosition.Value,
                        TextUtils.ToPascalCase(columnName),
                        TypeMapper.MapToCSharpType(oracleType, dataPrecision, dataScale, false)));
            }
        }

        foreach (var table in tableMap.Values)
        {
            table.PrimaryKeyColumns.Sort(static (left, right) => left.OrdinalPosition.CompareTo(right.OrdinalPosition));
        }

        return tableMap.Values.ToList();
    }
}
