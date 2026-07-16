[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$Destination = '',
    [string]$Manifest = ''
)

$ErrorActionPreference = 'Stop'
$sourceRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$sourcePrefix = $sourceRoot.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
$deliveryName = [System.Text.Encoding]::UTF8.GetString(
    [System.Convert]::FromBase64String('5Lqk5LuY54mI')
)
$generalRulesFile = [System.Text.Encoding]::UTF8.GetString(
    [System.Convert]::FromBase64String('QWdlbnTpobnnm67pgJrnlKjop4TliJnmqKHmnb8ubWQ=')
)

if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $sourceRoot $deliveryName
}
if ([string]::IsNullOrWhiteSpace($Manifest)) {
    $Manifest = Join-Path $sourceRoot '_loop\DELIVERY-MANIFEST.txt'
}

$destinationRoot = [System.IO.Path]::GetFullPath($Destination)
$manifestPath = [System.IO.Path]::GetFullPath($Manifest)
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    throw "Delivery manifest is missing: $manifestPath"
}
if ($destinationRoot.Equals($sourceRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'Delivery destination must be separate from the source workspace.'
}
if (Test-Path -LiteralPath $destinationRoot) {
    if (-not (Test-Path -LiteralPath $destinationRoot -PathType Container)) {
        throw "Delivery destination exists and is not a directory: $destinationRoot"
    }
    if (@(Get-ChildItem -LiteralPath $destinationRoot -Force).Count -gt 0) {
        throw "Delivery destination must be absent or empty: $destinationRoot"
    }
}

$forbiddenTopNames = @(
    '_loop',
    '.git',
    '.venv',
    'venv',
    'node_modules',
    'logs',
    'artifacts',
    $deliveryName
)
$forbiddenExactFiles = @(
    'START-HERE.md',
    'AGENTS.md',
    $generalRulesFile,
    'scripts\Build-DeliveryPackage.ps1'
)
$forbiddenExtensions = @('.pyc', '.pyo', '.log', '.db', '.sqlite', '.sqlite3')
$textExtensions = @(
    '.md', '.txt', '.json', '.yaml', '.yml', '.toml', '.ini', '.cfg', '.conf',
    '.py', '.js', '.ts', '.tsx', '.jsx', '.html', '.css', '.scss', '.ps1', '.sh',
    '.bat', '.cmd', '.csv', '.xml', '.example'
)
$secretPatterns = @(
    'sk-[A-Za-z0-9_-]{20,}',
    'AKIA[0-9A-Z]{16}',
    'xox[baprs]-[A-Za-z0-9-]{10,}',
    '-----BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY-----',
    '(?i)(api[_-]?key|access[_-]?token|password)\s*[:=]\s*["''][^"'']{8,}["'']'
)
$localPathPattern = '(?i)([A-Z]:\\Users\\[^\\\r\n]+|/Users/[^/\s]+|/home/[^/\s]+)'

function Test-IsForbiddenRelativePath {
    param([string]$RelativePath)

    $normalized = $RelativePath.Replace('/', '\').TrimStart('\')
    $segments = @($normalized.Split('\') | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    if ($segments.Count -eq 0) {
        return $true
    }
    if ($segments[0] -in $forbiddenTopNames) {
        return $true
    }
    if ($normalized -in $forbiddenExactFiles) {
        return $true
    }
    if ($normalized.StartsWith('docs\superpowers\', [System.StringComparison]::OrdinalIgnoreCase)) {
        return $true
    }
    foreach ($segment in $segments) {
        if ($segment -in @('__pycache__', '.pytest_cache', '.mypy_cache', '.ruff_cache')) {
            return $true
        }
    }
    $name = [System.IO.Path]::GetFileName($normalized)
    if ($name -eq '.env' -or ($name.StartsWith('.env.') -and $name -ne '.env.example')) {
        return $true
    }
    if ($name -in @('.DS_Store', 'Thumbs.db')) {
        return $true
    }
    if ([System.IO.Path]::GetExtension($name).ToLowerInvariant() -in $forbiddenExtensions) {
        return $true
    }
    return $false
}

$manifestLines = @([System.IO.File]::ReadAllLines($manifestPath, [System.Text.Encoding]::UTF8) | ForEach-Object {
    $_.Trim()
} | Where-Object {
    -not [string]::IsNullOrWhiteSpace($_) -and -not $_.StartsWith('#')
})
if ($manifestLines.Count -eq 0 -or $manifestLines -contains '__CONFIGURE_DELIVERY_ALLOWLIST__') {
    throw 'Delivery manifest is not configured.'
}

$copyPlan = [ordered]@{}
foreach ($manifestEntry in $manifestLines) {
    if ([System.IO.Path]::IsPathRooted($manifestEntry)) {
        throw "Manifest entry must be project-relative: $manifestEntry"
    }
    if ($manifestEntry.IndexOfAny([char[]]'*?') -ge 0) {
        throw "Manifest entry must not contain wildcards: $manifestEntry"
    }
    $segments = @($manifestEntry.Replace('/', '\').Split('\'))
    if ($segments -contains '..') {
        throw "Manifest entry must not traverse parents: $manifestEntry"
    }
    if (Test-IsForbiddenRelativePath $manifestEntry) {
        throw "Manifest entry is forbidden: $manifestEntry"
    }

    $entryPath = [System.IO.Path]::GetFullPath((Join-Path $sourceRoot $manifestEntry))
    if (-not $entryPath.StartsWith($sourcePrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Manifest entry resolves outside the source workspace: $manifestEntry"
    }
    if (-not (Test-Path -LiteralPath $entryPath)) {
        throw "Manifest entry does not exist: $manifestEntry"
    }
    $entryItem = Get-Item -LiteralPath $entryPath -Force
    if (($entryItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw "Manifest entry must not be a link or reparse point: $manifestEntry"
    }

    $sourceFiles = if ($entryItem.PSIsContainer) {
        @(Get-ChildItem -LiteralPath $entryPath -Force -File -Recurse | Sort-Object FullName)
    }
    else {
        @($entryItem)
    }
    foreach ($sourceFile in $sourceFiles) {
        if (($sourceFile.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw "Delivery file must not be a link or reparse point: $($sourceFile.FullName)"
        }
        $relativePath = $sourceFile.FullName.Substring($sourcePrefix.Length)
        if (Test-IsForbiddenRelativePath $relativePath) {
            continue
        }
        $destinationPath = Join-Path $destinationRoot $relativePath
        $key = $destinationPath.ToLowerInvariant()
        if (-not $copyPlan.Contains($key)) {
            $copyPlan[$key] = [pscustomobject]@{
                Source      = $sourceFile.FullName
                Relative    = $relativePath
                Destination = $destinationPath
            }
        }
    }
}

if ($copyPlan.Count -eq 0) {
    throw 'Delivery manifest produced no files.'
}

foreach ($item in $copyPlan.Values) {
    if (Test-Path -LiteralPath $item.Destination) {
        throw "Delivery conflict found; no files were written: $($item.Destination)"
    }
    $extension = [System.IO.Path]::GetExtension($item.Source).ToLowerInvariant()
    if ($extension -in $textExtensions -or [System.IO.Path]::GetFileName($item.Source) -eq '.env.example') {
        $content = [System.IO.File]::ReadAllText(
            $item.Source,
            [System.Text.UTF8Encoding]::new($false, $true)
        )
        if ([regex]::IsMatch($content, $localPathPattern)) {
            throw "Source-machine path found in delivery candidate: $($item.Relative)"
        }
        foreach ($pattern in $secretPatterns) {
            if ([regex]::IsMatch($content, $pattern)) {
                throw "Secret-like value found in delivery candidate: $($item.Relative)"
            }
        }
    }
}

if (-not $PSCmdlet.ShouldProcess($destinationRoot, "Build clean delivery package with $($copyPlan.Count) files")) {
    Write-Output ("DELIVERY_DRY_RUN files={0} destination={1}" -f $copyPlan.Count, $destinationRoot)
    exit 0
}

if (-not (Test-Path -LiteralPath $destinationRoot -PathType Container)) {
    New-Item -ItemType Directory -Path $destinationRoot | Out-Null
}
foreach ($item in $copyPlan.Values) {
    $parent = Split-Path -Parent $item.Destination
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
        New-Item -ItemType Directory -Path $parent | Out-Null
    }
    Copy-Item -LiteralPath $item.Source -Destination $item.Destination
}

foreach ($item in $copyPlan.Values) {
    $sourceHash = (Get-FileHash -LiteralPath $item.Source -Algorithm SHA256).Hash
    $deliveryHash = (Get-FileHash -LiteralPath $item.Destination -Algorithm SHA256).Hash
    if ($sourceHash -ne $deliveryHash) {
        throw "Delivery hash mismatch: $($item.Relative)"
    }
}

Write-Output ("DELIVERY_BUILT files={0} destination={1}" -f $copyPlan.Count, $destinationRoot)
exit 0
