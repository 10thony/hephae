# Imports ArtsMIA collection data into inv.item. API usage is subject to ArtsMIA rate policy;
# the limiter enforces a maximum request rate to api.artsmia.org (default 80/s rolling window).
# The default -DataSource LocalJson path reads the cloned JSON files only; use -DataSource Api
# to re-fetch each object from the live API (still throttled, uses object IDs from the clone's paths).
# Dataset source: https://github.com/artsmia/collection
param(
    [string]$CollectionRepoDir = "",
    [switch]$RefreshRepo,
    [int]$MaxObjects = 0,
    [Parameter()]
    [ValidateSet('LocalJson', 'Api')]
    [string]$DataSource = 'LocalJson',
    [int]$MaxApiRequestsPerSecond = 80,
    [string]$ArtsMiaApiBase = 'https://api.artsmia.org',
    [string]$ContainerName = "hephae-oracle",
    [string]$DbName = "XEPDB1",
    [string]$DbUser = "inv",
    [string]$DbPassword = "inv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host "==> $Message"
}

function Assert-LastExitCode {
    param([string]$Action)
    if ($LASTEXITCODE -ne 0) {
        throw "$Action failed with exit code $LASTEXITCODE."
    }
}

function Escape-CsvField {
    param([AllowNull()][string]$Value)
    if ($null -eq $Value) {
        return ""
    }
    $escaped = $Value.Replace('"', '""')
    return '"' + $escaped + '"'
}

function Get-JsonValue {
    param(
        [object]$Obj,
        [string]$Name
    )

    if ($null -eq $Obj) {
        return $null
    }

    $prop = $Obj.PSObject.Properties[$Name]
    if ($null -eq $prop) {
        return $null
    }

    return $prop.Value
}

# Sliding-window: at most N requests in any 1-second interval (per ArtsMIA API load expectations).
$script:ArtsmiaRequestTickTimestamps = [System.Collections.Generic.List[long]]::new()
function Initialize-ArtsmiaRequestBudget {
    $script:ArtsmiaRequestTickTimestamps = [System.Collections.Generic.List[long]]::new()
}
function Wait-ArtsmiaRequestBudget {
    param([int]$MaxRequestsPerSecond = 80)
    if ($MaxRequestsPerSecond -le 0) {
        return
    }
    $freq = [double][System.Diagnostics.Stopwatch]::Frequency
    $oneSecond = [int64]([System.Diagnostics.Stopwatch]::Frequency)
    for (;;) {
        $now = [System.Diagnostics.Stopwatch]::GetTimestamp()
        $windowStart = $now - $oneSecond
        while ($script:ArtsmiaRequestTickTimestamps.Count -gt 0 -and $script:ArtsmiaRequestTickTimestamps[0] -lt $windowStart) {
            $script:ArtsmiaRequestTickTimestamps.RemoveAt(0)
        }
        if ($script:ArtsmiaRequestTickTimestamps.Count -lt $MaxRequestsPerSecond) {
            break
        }
        $sleepUntil = $script:ArtsmiaRequestTickTimestamps[0] + $oneSecond
        $waitTicks = $sleepUntil - $now
        if ($waitTicks -le 0) { continue }
        $ms = [int]([math]::Ceiling([double]$waitTicks / $freq * 1000.0))
        if ($ms -lt 0) { $ms = 0 } elseif ($ms -gt 0) { Start-Sleep -Milliseconds $ms }
        $now = [System.Diagnostics.Stopwatch]::GetTimestamp()
    }
    $null = $script:ArtsmiaRequestTickTimestamps.Add($now)
}

function Invoke-ArtsmiaObject {
    param(
        [Parameter(Mandatory = $true)][int]$ObjectId,
        [Parameter(Mandatory = $true)][string]$ApiBase,
        [Parameter(Mandatory = $true)][int]$MaxRequestsPerSecond
    )
    $base = $ApiBase.TrimEnd('/')
    $uri = [Uri]::new("$base/objects/$ObjectId")
    Wait-ArtsmiaRequestBudget -MaxRequestsPerSecond $MaxRequestsPerSecond
    $psVer = if ($PSVersionTable.PSVersion) { $PSVersionTable.PSVersion.ToString() } else { 'unknown' }
    return Invoke-RestMethod -Uri $uri.AbsoluteUri -UserAgent "Hephae-artsimporter/1.0; PowerShell $psVer" -Method Get
}

function Build-Description {
    param([object]$Obj)

    $parts = @()

    $artist = Get-JsonValue -Obj $Obj -Name "artist"
    $dated = Get-JsonValue -Obj $Obj -Name "dated"
    $medium = Get-JsonValue -Obj $Obj -Name "medium"
    $classification = Get-JsonValue -Obj $Obj -Name "classification"
    $culture = Get-JsonValue -Obj $Obj -Name "culture"
    $country = Get-JsonValue -Obj $Obj -Name "country"
    $continent = Get-JsonValue -Obj $Obj -Name "continent"
    $accession = Get-JsonValue -Obj $Obj -Name "accession_number"
    $objDescription = Get-JsonValue -Obj $Obj -Name "description"
    $objText = Get-JsonValue -Obj $Obj -Name "text"

    if ($artist) { $parts += "Artist: $artist" }
    if ($dated) { $parts += "Dated: $dated" }
    if ($medium) { $parts += "Medium: $medium" }
    if ($classification) { $parts += "Class: $classification" }
    if ($culture) { $parts += "Culture: $culture" }
    if ($country) { $parts += "Country: $country" }
    if ($continent) { $parts += "Continent: $continent" }
    if ($accession) { $parts += "Accession: $accession" }

    if ($objDescription) {
        $trimmed = ([string]$objDescription).Trim()
        if ($trimmed.Length -gt 0) {
            $parts += "Description: $trimmed"
        }
    }

    if ($objText) {
        $trimmedText = ([string]$objText).Trim()
        if ($trimmedText.Length -gt 0) {
            $parts += "Text: $trimmedText"
        }
    }

    return [string]::Join(" | ", $parts)
}

Write-Step "Validating tools"
$null = Get-Command git -ErrorAction Stop
$null = Get-Command docker -ErrorAction Stop

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..\..")).Path
if ([string]::IsNullOrWhiteSpace($CollectionRepoDir)) {
    $CollectionRepoDir = Join-Path $env:TEMP "hephae-artsmia-collection"
}
$localCollectionPath = if ([System.IO.Path]::IsPathRooted($CollectionRepoDir)) {
    [System.IO.Path]::GetFullPath($CollectionRepoDir)
}
else {
    [System.IO.Path]::GetFullPath((Join-Path $repoRoot $CollectionRepoDir))
}
$localObjectsPath = Join-Path $localCollectionPath "objects"
$workingDir = Join-Path $env:TEMP "hephae-import"
$csvPath = Join-Path $workingDir "artsmia_items.csv"

if (-not (Test-Path $workingDir)) {
    New-Item -ItemType Directory -Path $workingDir | Out-Null
}

if (-not (Test-Path $localCollectionPath)) {
    Write-Step "Cloning artsmia/collection"
    git clone --depth 1 https://github.com/artsmia/collection.git "$localCollectionPath" | Out-Null
    Assert-LastExitCode -Action "git clone"
}
elseif ($RefreshRepo) {
    Write-Step "Refreshing local artsmia/collection clone"
    git -C "$localCollectionPath" fetch --depth 1 origin main | Out-Null
    Assert-LastExitCode -Action "git fetch"
    git -C "$localCollectionPath" reset --hard origin/main | Out-Null
    Assert-LastExitCode -Action "git reset"
}

if (-not (Test-Path $localObjectsPath)) {
    throw "Objects path not found: $localObjectsPath"
}

Write-Step "Generating staged CSV from collection objects ($DataSource)"
$csvWriter = [System.IO.StreamWriter]::new($csvPath, $false, [System.Text.UTF8Encoding]::new($false))
$csvWriter.WriteLine("sku,name,description,category_name,unit_name,reorder_qty")

if ($DataSource -eq 'Api') {
    Write-Step "Throttling api.artsmia.org requests to at most $MaxApiRequestsPerSecond per 1s rolling window"
    Initialize-ArtsmiaRequestBudget
}

$written = 0
try {
    $objectFiles = Get-ChildItem -Path $localObjectsPath -Filter *.json -Recurse -File
    if ($MaxObjects -gt 0) {
        $objectFiles = $objectFiles | Select-Object -First $MaxObjects
    }

    foreach ($file in $objectFiles) {
        $obj = $null
        if ($DataSource -eq 'LocalJson') {
            try {
                $obj = Get-Content -Raw -Path $file.FullName | ConvertFrom-Json
            }
            catch {
                Write-Warning "Skipping invalid JSON: $($file.FullName)"
                continue
            }
        }
        else {
            $idFromFile = [IO.Path]::GetFileNameWithoutExtension($file.Name)
            $parsed = 0
            if (-not [int]::TryParse($idFromFile, [ref]$parsed)) {
                continue
            }
            try {
                $obj = Invoke-ArtsmiaObject -ObjectId $parsed -ApiBase $ArtsMiaApiBase -MaxRequestsPerSecond $MaxApiRequestsPerSecond
            }
            catch {
                Write-Warning "Skipping object $parsed (API): $($_.Exception.Message)"
                continue
            }
        }

        $idValue = Get-JsonValue -Obj $obj -Name "id"
        if (-not $idValue) {
            continue
        }

        $objectId = ""
        if ($idValue -is [int] -or $idValue -is [long]) {
            $objectId = [string]$idValue
        }
        else {
            $idPart = [string]$idValue
            if ($idPart -match "/objects/(\d+)$") {
                $objectId = $Matches[1]
            }
            elseif ($idPart -match "^\d+$") {
                $objectId = $idPart
            }
            else {
                continue
            }
        }

        $sku = "ARTSMIA-$objectId"
        $title = [string](Get-JsonValue -Obj $obj -Name "title")
        if ([string]::IsNullOrWhiteSpace($title)) {
            $title = "Untitled object $objectId"
        }

        $description = Build-Description -Obj $obj
        $category = [string](Get-JsonValue -Obj $obj -Name "classification")
        if ([string]::IsNullOrWhiteSpace($category)) {
            $category = "Uncategorized artwork"
        }

        $line = @(
            (Escape-CsvField $sku),
            (Escape-CsvField $title),
            (Escape-CsvField $description),
            (Escape-CsvField $category),
            (Escape-CsvField "Each"),
            "0"
        ) -join ","

        $csvWriter.WriteLine($line)
        $written++
    }
}
finally {
    $csvWriter.Dispose()
}

if ($written -eq 0) {
    throw "No objects were transformed from the collection dataset."
}

Write-Step "Prepared $written rows for import"

Write-Step "Ensuring Oracle container is running"
$isRunning = docker inspect -f '{{.State.Running}}' "$ContainerName"
Assert-LastExitCode -Action "docker inspect"
if (($isRunning | Out-String).Trim() -ne "true") {
    throw "Container '$ContainerName' is not running."
}

Write-Step "Generating Oracle MERGE script from CSV"
$sqlPath = Join-Path $workingDir "artsmia_items_merge.sql"
$rows = Import-Csv -Path $csvPath
$sqlWriter = [System.IO.StreamWriter]::new($sqlPath, $false, [System.Text.UTF8Encoding]::new($false))
try {
    $sqlWriter.WriteLine("WHENEVER SQLERROR EXIT SQL.SQLCODE")
    $sqlWriter.WriteLine("MERGE INTO inv.unit u USING (SELECT 'Each' AS name FROM dual) s ON (u.name = s.name) WHEN NOT MATCHED THEN INSERT (name) VALUES (s.name);")
    foreach ($r in $rows) {
        $category = (($r.category_name -replace "'", "''"))
        $sku = (($r.sku -replace "'", "''"))
        $name = (($r.name -replace "'", "''"))
        $description = (([string]$r.description -replace "'", "''"))
        $reorder = if ([string]::IsNullOrWhiteSpace($r.reorder_qty)) { "0" } else { [int]$r.reorder_qty }
        $sqlWriter.WriteLine("MERGE INTO inv.category c USING (SELECT '$category' AS name FROM dual) s ON (c.name = s.name) WHEN NOT MATCHED THEN INSERT (name) VALUES (s.name);")
        $sqlWriter.WriteLine("MERGE INTO inv.item i USING (")
        $sqlWriter.WriteLine("  SELECT '$sku' AS sku, '$name' AS name, '$description' AS description, '$category' AS category_name, 'Each' AS unit_name, $reorder AS reorder_qty FROM dual")
        $sqlWriter.WriteLine(") s ON (i.sku = s.sku)")
        $sqlWriter.WriteLine("WHEN MATCHED THEN UPDATE SET")
        $sqlWriter.WriteLine("  i.name = s.name,")
        $sqlWriter.WriteLine("  i.description = s.description,")
        $sqlWriter.WriteLine("  i.category_id = (SELECT category_id FROM inv.category WHERE name = s.category_name),")
        $sqlWriter.WriteLine("  i.unit_id = (SELECT unit_id FROM inv.unit WHERE name = s.unit_name),")
        $sqlWriter.WriteLine("  i.reorder_qty = s.reorder_qty,")
        $sqlWriter.WriteLine("  i.updated_at = SYSTIMESTAMP")
        $sqlWriter.WriteLine("WHEN NOT MATCHED THEN INSERT (item_id, sku, name, description, category_id, unit_id, reorder_qty, created_at, updated_at)")
        $sqlWriter.WriteLine("VALUES (SYS_GUID(), s.sku, s.name, s.description,")
        $sqlWriter.WriteLine("  (SELECT category_id FROM inv.category WHERE name = s.category_name),")
        $sqlWriter.WriteLine("  (SELECT unit_id FROM inv.unit WHERE name = s.unit_name),")
        $sqlWriter.WriteLine("  s.reorder_qty, SYSTIMESTAMP, SYSTIMESTAMP);")
    }
    $sqlWriter.WriteLine("COMMIT;")
    $sqlWriter.WriteLine("EXIT;")
}
finally {
    $sqlWriter.Dispose()
}

Write-Step "Copying merge script into container"
docker cp "$sqlPath" "${ContainerName}:/tmp/artsmia_items_merge.sql" | Out-Null
Assert-LastExitCode -Action "docker cp"

Write-Step "Running merge script with sqlplus"
docker exec -i "$ContainerName" bash -lc "sqlplus -s $DbUser/$DbPassword@localhost:1521/$DbName @/tmp/artsmia_items_merge.sql"
Assert-LastExitCode -Action "docker exec sqlplus import"

Write-Step "Import complete"
Write-Host "Imported/upserted $written ArtsMIA records into inv.item."
