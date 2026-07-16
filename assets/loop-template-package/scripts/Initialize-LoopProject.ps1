[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'

$packageRoot = Split-Path -Parent $PSScriptRoot
$sourceRoot = [System.IO.Path]::GetFullPath((Join-Path $packageRoot 'template'))
$destinationRoot = [System.IO.Path]::GetFullPath($Destination)

if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
    throw "Template source directory is missing: $sourceRoot"
}

$separator = [System.IO.Path]::DirectorySeparatorChar
$sourcePrefix = $sourceRoot.TrimEnd('\', '/') + $separator

if (
    $destinationRoot.Equals($sourceRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
    $destinationRoot.StartsWith($sourcePrefix, [System.StringComparison]::OrdinalIgnoreCase)
) {
    throw "Destination must not be the template directory or a child of it: $destinationRoot"
}

$sourceFiles = @(Get-ChildItem -LiteralPath $sourceRoot -File -Recurse | Sort-Object FullName)
if ($sourceFiles.Count -eq 0) {
    throw "Template source contains no files: $sourceRoot"
}

$copyPlan = foreach ($sourceFile in $sourceFiles) {
    $relativePath = $sourceFile.FullName.Substring($sourcePrefix.Length)
    [pscustomobject]@{
        Source      = $sourceFile.FullName
        Relative    = $relativePath
        Destination = Join-Path $destinationRoot $relativePath
    }
}

$conflicts = @($copyPlan | Where-Object { Test-Path -LiteralPath $_.Destination })
if ($conflicts.Count -gt 0) {
    Write-Output 'INITIALIZATION_ABORTED: existing destination paths were found; no files were written.'
    foreach ($conflict in $conflicts) {
        Write-Output ("CONFLICT: " + $conflict.Destination)
    }
    throw "Initialization stopped because $($conflicts.Count) destination path(s) already exist."
}

if ($PSCmdlet.ShouldProcess($destinationRoot, "Initialize bounded Agent Loop project with $($copyPlan.Count) files")) {
    if (-not (Test-Path -LiteralPath $destinationRoot -PathType Container)) {
        New-Item -ItemType Directory -Path $destinationRoot | Out-Null
    }

    foreach ($item in $copyPlan) {
        $parent = Split-Path -Parent $item.Destination
        if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
            New-Item -ItemType Directory -Path $parent | Out-Null
        }
        Copy-Item -LiteralPath $item.Source -Destination $item.Destination
    }

    Write-Output ("INITIALIZED files={0} destination={1}" -f $copyPlan.Count, $destinationRoot)
    Write-Output 'NEXT: Ask your AI to read START-HERE.md and follow the bootstrap protocol.'
}
