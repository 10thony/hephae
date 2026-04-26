param(
    [string]$ContainerName = "hephae-oracle",
    [string]$DbUser = "system",
    [string]$DbPassword = "oracle",
    [string]$ServiceName = "XEPDB1"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-SqlFile {
    param([string]$Path)
    Write-Host "==> Running $Path"
    docker cp "$Path" "${ContainerName}:/tmp/seed.sql" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "docker cp failed for $Path" }
    $execCmd = @"
cat >/tmp/run_seed_wrapper.sql <<'EOF'
WHENEVER SQLERROR EXIT SQL.SQLCODE
SET DEFINE OFF
@/tmp/seed.sql
EXIT;
EOF
sqlplus -s ${DbUser}/${DbPassword}@localhost:1521/${ServiceName} @/tmp/run_seed_wrapper.sql
"@
    docker exec -i "$ContainerName" bash -lc "$execCmd"
    if ($LASTEXITCODE -ne 0) { throw "sqlplus failed for $Path" }
}

$root = $PSScriptRoot
$files = @(
    "00_foundation/01_extensions_and_schema.sql",
    "01_lookups/01_unit.sql",
    "01_lookups/02_category.sql",
    "01_lookups/03_role.sql",
    "01_lookups/04_equipment_status.sql",
    "01_lookups/05_equipment_log_type.sql",
    "02_user/01_user.sql",
    "03_item/01_item.sql",
    "04_equipment/01_equipment.sql",
    "05_equipment_log/01_equipment_log.sql",
    "06_activity_log/01_activity_log.sql",
    "07_indexes/01_indexes.sql",
    "08_triggers/01_set_updated_at_function.sql",
    "08_triggers/02_triggers_user_item.sql",
    "seed/01_unit.sql",
    "seed/02_category.sql",
    "seed/03_role.sql",
    "seed/04_equipment_status.sql",
    "seed/05_equipment_log_type.sql",
    "seed/10_user.sql",
    "seed/11_item.sql",
    "seed/12_equipment.sql",
    "seed/13_equipment_log.sql",
    "seed/14_activity_log.sql",
    "seed/15_item_extras.sql",
    "seed/16_equipment_extras.sql"
)

foreach ($rel in $files) {
    Invoke-SqlFile -Path (Join-Path $root $rel)
}

Write-Host "==> Oracle schema + seed complete"
