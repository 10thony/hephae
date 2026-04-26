# Autoentity Local Postgres Connectivity Setup

This guide describes how `autoentity` connects to the Dockerized PostgreSQL instance in `infra`, then generates C# entity models from all user tables and columns.

## Prerequisites

- Docker Desktop running
- .NET 10 SDK installed
- Repository root: `Hephae`

## 1) Start PostgreSQL from `infra`

From repository root:

```powershell
cd .\infra
docker compose up -d postgres
```

This uses defaults from `infra/compose.yaml`:

- host port: `5432`
- user: `postgres`
- password: `postgres`
- database: `hephae`

## 2) Verify the CLI connection string

`autoentity/appsettings.json` contains:

```json
{
  "ConnectionStrings": {
    "Default": "Host=localhost;Port=5432;Database=hephae;Username=postgres;Password=postgres"
  }
}
```

You can override at runtime with environment variable:

```powershell
$env:ConnectionStrings__Default="Host=localhost;Port=5432;Database=hephae;Username=postgres;Password=postgres"
```

## 3) Run the CLI model generator

From repository root:

```powershell
cd .\autoentity
dotnet run
```

The CLI will:

1. connect to PostgreSQL,
2. read all non-system tables and columns from `information_schema`,
3. create `autoentity/models` if missing,
4. generate one `.cs` model per table.

## 4) Generated output

- Directory: `autoentity/models`
- File naming: table name converted to PascalCase (example: `order_items` -> `OrderItems.cs`)
- Property naming: column name converted to PascalCase
- Types: PostgreSQL types mapped to common C# types (for example `int4 -> int`, `uuid -> Guid`, `timestamptz -> DateTimeOffset`)

## Troubleshooting

- If connection fails, confirm `docker compose ps` shows `postgres` healthy.
- If your port is not `5432`, update `Port=` in the connection string.
- If no files are generated, ensure your DB has user tables (schemas other than system schemas).
