# Autoentity Controller Scaffolding Guide (.NET 10)

This document explains how the `autoentity` CLI now generates:

- model classes from Infra/Postgres tables, and
- strongly typed API controller scaffolds for generated server models.

## What Gets Generated

Given table metadata from `information_schema`, the CLI generates:

1. Client model class files.
2. Server model class files.
3. Server API controller scaffold files (one per model where a single-column primary key exists).

Controller output is scaffold-only by design: method signatures are strongly typed and compile, while implementation returns `501 Not Implemented` until your data layer is wired.

## Configuration

Set these values in `autoentity/appsettings.json`:

- `ConnectionStrings.Default`
- `ServerModelsDirectory`
- `ClientLibraryModelsDirectory`
- `ServerControllersDirectory`
- `ServerModelsNamespace`
- `ClientLibraryModelsNamespace`
- `ServerControllersNamespace`
- `GenerateControllers` (optional, defaults to `true`)

Example:

```json
{
  "ConnectionStrings": {
    "Default": "Host=localhost;Port=5432;Database=hephae;Username=postgres;Password=postgres"
  },
  "ServerModelsDirectory": "C:\\projects\\jmartinezcobec\\Hephae\\Server\\Models",
  "ClientLibraryModelsDirectory": "C:\\projects\\jmartinezcobec\\Hephae\\Client\\Hephae-Client-Library\\Models",
  "ServerControllersDirectory": "C:\\projects\\jmartinezcobec\\Hephae\\Server\\Controllers",
  "ServerModelsNamespace": "Server.Models",
  "ClientLibraryModelsNamespace": "Hephae.Client.Library.Models",
  "ServerControllersNamespace": "Server.Controllers",
  "GenerateControllers": true
}
```

## Primary Key Rules

The generator introspects primary key columns using:

- `information_schema.table_constraints`
- `information_schema.key_column_usage`

Controller generation requires exactly one PK column. If a table has no PK or a composite PK, model generation still runs, but controller generation is skipped for that table.

## Generated Controller Shape

For each eligible model, a `*Controller` scaffold is generated with strongly typed signatures:

- `GetAll()` -> `ActionResult<IEnumerable<TModel>>`
- `GetById(TKey id)` -> `ActionResult<TModel>`
- `Create(TModel model)` -> `ActionResult<TModel>`
- `Update(TKey id, TModel model)` -> `IActionResult`
- `Delete(TKey id)` -> `IActionResult`

Each method currently returns `StatusCode(StatusCodes.Status501NotImplemented)`.

## Why This Design

- Keeps generation deterministic and build-safe.
- Avoids tightly coupling scaffolding to one persistence strategy.
- Lets you wire repositories/services/EF Core later without changing route contracts.

## Next Recommended Step

Add repository/service interfaces (or a generic CRUD abstraction) and update generated controllers to inject and call those abstractions.
