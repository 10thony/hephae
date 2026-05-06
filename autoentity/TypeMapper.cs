internal static class TypeMapper
{
    public static string MapToCSharpType(string databaseType, int? dataPrecision, int? dataScale, bool isNullable)
    {
        var normalizedType = databaseType.ToLowerInvariant();
        var baseType = normalizedType switch
        {
            "number" => MapOracleNumberType(dataPrecision, dataScale),
            "float" or "binary_float" => "float",
            "binary_double" => "double",
            "date" => "DateTime",
            "timestamp" => "DateTime",
            "timestamp with time zone" or "timestamp with local time zone" => "DateTimeOffset",
            "raw" or "blob" or "long raw" => "byte[]",
            "varchar2" or "nvarchar2" or "char" or "nchar" or "clob" or "nclob" or "xmltype" => "string",
            _ => "string"
        };

        if (!isNullable || baseType is "string" or "byte[]")
        {
            return baseType;
        }

        return $"{baseType}?";
    }

    private static string MapOracleNumberType(int? precision, int? scale)
    {
        if (scale.HasValue && scale.Value != 0)
        {
            return "decimal";
        }

        if (!precision.HasValue)
        {
            return "decimal";
        }

        return precision.Value switch
        {
            <= 4 => "short",
            <= 9 => "int",
            <= 18 => "long",
            _ => "decimal"
        };
    }
}
