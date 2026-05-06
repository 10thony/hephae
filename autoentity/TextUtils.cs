internal static class TextUtils
{
    public static string ToPascalCase(string identifier)
    {
        var parts = identifier
            .Split(['_', '-', ' '], StringSplitOptions.RemoveEmptyEntries)
            .Select(static part => char.ToUpperInvariant(part[0]) + part[1..].ToLowerInvariant());
        return string.Concat(parts);
    }

    public static string ToDisplayLabel(string columnName)
    {
        var words = columnName
            .Replace("-", "_", StringComparison.Ordinal)
            .Split('_', StringSplitOptions.RemoveEmptyEntries)
            .Select(static part => char.ToUpperInvariant(part[0]) + part[1..].ToLowerInvariant());
        var label = string.Join(" ", words);
        return string.IsNullOrWhiteSpace(label) ? columnName : label;
    }

    public static string EscapeStringLiteral(string value)
    {
        return value.Replace("\\", "\\\\", StringComparison.Ordinal)
            .Replace("\"", "\\\"", StringComparison.Ordinal);
    }

    public static bool IsSystemManagedColumn(string columnName)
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

    public static bool IsPrimaryKeyColumn(string columnName, List<PrimaryKeyDefinition> primaryKeys)
    {
        return primaryKeys.Any(pk =>
            string.Equals(pk.PropertyName, ToPascalCase(columnName), StringComparison.OrdinalIgnoreCase));
    }
}
