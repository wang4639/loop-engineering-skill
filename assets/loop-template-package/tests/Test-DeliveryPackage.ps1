[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$packageRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$failures = [System.Collections.Generic.List[string]]::new()

$generalRulesFile = [System.Text.Encoding]::UTF8.GetString(
    [System.Convert]::FromBase64String('QWdlbnTpobnnm67pgJrnlKjop4TliJnmqKHmnb8ubWQ=')
)

$requiredRootPaths = @(
    'README.md',
    'AGENTS.md',
    'SECURITY.md',
    'VERSION.txt',
    '.gitignore',
    '.env.example',
    $generalRulesFile,
    'template',
    'scripts/Initialize-LoopProject.ps1',
    'scripts/Validate-LoopTemplate.ps1',
    'template/scripts/Build-DeliveryPackage.ps1',
    'template/_loop/DELIVERY.md',
    'template/_loop/DELIVERY-MANIFEST.txt',
    'tests/Test-DeliveryPackage.ps1',
    'docs/architecture.md',
    'docs/customer-acceptance.md',
    'examples/cold-start-demo'
)

foreach ($relativePath in $requiredRootPaths) {
    $nativePath = $relativePath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    if (-not (Test-Path -LiteralPath (Join-Path $packageRoot $nativePath))) {
        $failures.Add("Missing required delivery path: $relativePath")
    }
}

$internalDocsPath = Join-Path (Join-Path $packageRoot 'docs') 'superpowers'
if (Test-Path -LiteralPath $internalDocsPath) {
    $failures.Add('Internal workflow directory is present in customer delivery.')
}

$allFiles = @(Get-ChildItem -LiteralPath $packageRoot -Force -File -Recurse)
$utf8Errors = [System.Collections.Generic.List[string]]::new()
foreach ($file in $allFiles) {
    try {
        [void][System.IO.File]::ReadAllText(
            $file.FullName,
            [System.Text.UTF8Encoding]::new($false, $true)
        )
    }
    catch {
        $utf8Errors.Add($file.FullName)
    }
}
if ($utf8Errors.Count -gt 0) {
    $failures.Add("Strict UTF-8 read failures: $($utf8Errors.Count)")
}

$scriptPaths = @($allFiles | Where-Object { $_.Extension -eq '.ps1' } | ForEach-Object { $_.FullName })
foreach ($scriptPath in $scriptPaths) {
    $scriptText = [System.IO.File]::ReadAllText($scriptPath, [System.Text.Encoding]::UTF8)
    $nonAsciiCount = [regex]::Matches($scriptText, '[^\x00-\x7F]').Count
    if ($nonAsciiCount -gt 0) {
        $failures.Add("PowerShell script is not ASCII-compatible: $scriptPath")
    }
    try {
        [void][scriptblock]::Create($scriptText)
    }
    catch {
        $failures.Add("PowerShell parse failure: $scriptPath")
    }
}

$runtimeScriptText = [string]::Join("`n", @($scriptPaths | Where-Object {
    $_ -ne (Join-Path $packageRoot 'tests\Test-DeliveryPackage.ps1')
} | ForEach-Object {
    [System.IO.File]::ReadAllText($_, [System.Text.Encoding]::UTF8)
}))
$deletePatterns = '(?im)\b(Remove-Item|rmdir|del\s+/s|rm\s+-[rRfF]|Directory\.Delete|File\.Delete)\b'
if ([regex]::IsMatch($runtimeScriptText, $deletePatterns)) {
    $failures.Add('Deletion-capable command or API found in runtime scripts.')
}

$forbiddenLocalPath = 'C:' + '\Users\' + 'Administrator'
$forbiddenInternalReference = 'docs' + '/superpowers'
foreach ($file in $allFiles) {
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    if ($content.Contains($forbiddenLocalPath)) {
        $failures.Add("Source-machine path found in customer file: $($file.FullName)")
    }
    if ($content.Contains($forbiddenInternalReference)) {
        $failures.Add("Internal workflow reference found in customer file: $($file.FullName)")
    }
}

$secretPatterns = @(
    'sk-[A-Za-z0-9_-]{20,}',
    'AKIA[0-9A-Z]{16}',
    'xox[baprs]-[A-Za-z0-9-]{10,}',
    '-----BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY-----',
    '(?i)(api[_-]?key|access[_-]?token|password)\s*[:=]\s*["''][^"'']{8,}["'']'
)
$testScriptPath = Join-Path $packageRoot 'tests\Test-DeliveryPackage.ps1'
foreach ($file in $allFiles | Where-Object { $_.FullName -ne $testScriptPath }) {
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    foreach ($pattern in $secretPatterns) {
        if ([regex]::IsMatch($content, $pattern)) {
            $failures.Add("Potential secret pattern found in: $($file.FullName)")
            break
        }
    }
}

$markdownFiles = @($allFiles | Where-Object { $_.Extension -eq '.md' })
$linkErrors = [System.Collections.Generic.List[string]]::new()
foreach ($file in $markdownFiles) {
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    foreach ($match in [regex]::Matches($content, '\]\(([^)]+)\)')) {
        $target = $match.Groups[1].Value.Trim().Trim('<', '>')
        if ($target -match '^(#|https?://|mailto:)') {
            continue
        }
        $pathPart = $target.Split('#')[0]
        if ([string]::IsNullOrWhiteSpace($pathPart)) {
            continue
        }
        $nativeTarget = $pathPart.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
        $candidate = [System.IO.Path]::GetFullPath((Join-Path $file.DirectoryName $nativeTarget))
        if (-not (Test-Path -LiteralPath $candidate)) {
            $linkErrors.Add("$($file.FullName) -> $target")
        }
    }
}
if ($linkErrors.Count -gt 0) {
    $failures.Add("Broken relative Markdown links: $($linkErrors.Count)")
}

$rootRule = Join-Path $packageRoot $generalRulesFile
$templateRule = Join-Path (Join-Path $packageRoot 'template') $generalRulesFile
$exampleRule = Join-Path (Join-Path $packageRoot 'examples\cold-start-demo') $generalRulesFile
if (
    (Test-Path -LiteralPath $rootRule -PathType Leaf) -and
    (Test-Path -LiteralPath $templateRule -PathType Leaf) -and
    (Test-Path -LiteralPath $exampleRule -PathType Leaf)
) {
    $ruleHashes = @(
        (Get-FileHash -LiteralPath $rootRule -Algorithm SHA256).Hash,
        (Get-FileHash -LiteralPath $templateRule -Algorithm SHA256).Hash,
        (Get-FileHash -LiteralPath $exampleRule -Algorithm SHA256).Hash
    ) | Sort-Object -Unique
    if ($ruleHashes.Count -ne 1) {
        $failures.Add('General Agent project rule copies are not identical.')
    }
}

$validator = Join-Path $packageRoot 'scripts\Validate-LoopTemplate.ps1'
$initializer = Join-Path $packageRoot 'scripts\Initialize-LoopProject.ps1'
$templateRoot = Join-Path $packageRoot 'template'
$exampleRoot = Join-Path $packageRoot 'examples\cold-start-demo'

$exampleDeliveryRoot = Join-Path $exampleRoot ([System.Text.Encoding]::UTF8.GetString(
    [System.Convert]::FromBase64String('5Lqk5LuY54mI')
))
if (-not (Test-Path -LiteralPath $exampleDeliveryRoot -PathType Container)) {
    $failures.Add('Completed example has no separate clean delivery directory.')
}
else {
    $deliveryFiles = @(Get-ChildItem -LiteralPath $exampleDeliveryRoot -Force -File -Recurse)
    $expectedDeliveryFiles = @('DELIVERABLE.md', 'README.md')
    $actualDeliveryFiles = @($deliveryFiles | ForEach-Object {
        $_.FullName.Substring($exampleDeliveryRoot.TrimEnd('\').Length + 1).Replace('\', '/')
    } | Sort-Object)
    if (@(Compare-Object -ReferenceObject $expectedDeliveryFiles -DifferenceObject $actualDeliveryFiles).Count -ne 0) {
        $failures.Add('Completed example delivery does not match its explicit allowlist.')
    }
    $forbiddenDeliveryNames = @('_loop', '.git', 'AGENTS.md', 'START-HERE.md', $generalRulesFile)
    foreach ($item in @(Get-ChildItem -LiteralPath $exampleDeliveryRoot -Force -Recurse)) {
        if ($item.Name -in $forbiddenDeliveryNames) {
            $failures.Add("Forbidden control-plane item found in example delivery: $($item.FullName)")
        }
    }
}

$templateOutput = & $validator -ProjectRoot $templateRoot
$templateExit = $LASTEXITCODE
$templateStatus = ([string]::Join(' ', $templateOutput) -split '\s+')[0]
if ($templateExit -ne 0 -or $templateStatus -ne 'READY_TO_CONFIG') {
    $failures.Add("Template validation status is $templateStatus with exit $templateExit.")
}

$exampleOutput = & $validator -ProjectRoot $exampleRoot
$exampleExit = $LASTEXITCODE
$exampleStatus = ([string]::Join(' ', $exampleOutput) -split '\s+')[0]
if ($exampleExit -ne 0 -or $exampleStatus -ne 'COMPLETE_VALIDATED') {
    $failures.Add("Example validation status is $exampleStatus with exit $exampleExit.")
}

$deliveryBuilder = Join-Path $exampleRoot 'scripts\Build-DeliveryPackage.ps1'
$deliveryDryRunDestination = Join-Path $exampleRoot 'delivery-dry-run-target'
if (Test-Path -LiteralPath $deliveryDryRunDestination) {
    $failures.Add('Delivery dry-run destination unexpectedly exists before the test.')
}
else {
    $deliveryDryRunOutput = & $deliveryBuilder -Destination $deliveryDryRunDestination -WhatIf
    if (-not $? -or (Test-Path -LiteralPath $deliveryDryRunDestination)) {
        $failures.Add('Delivery builder dry run did not complete without writes.')
    }
}

if (Test-Path -LiteralPath $exampleDeliveryRoot -PathType Container) {
    $deliveryBeforeHashes = @(Get-ChildItem -LiteralPath $exampleDeliveryRoot -Force -File -Recurse | Sort-Object FullName | ForEach-Object {
        '{0}|{1}' -f $_.FullName, (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    })
    $oldPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $deliveryConflictOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $deliveryBuilder -Destination $exampleDeliveryRoot 2>&1
    $deliveryConflictExit = $LASTEXITCODE
    $ErrorActionPreference = $oldPreference
    $deliveryAfterHashes = @(Get-ChildItem -LiteralPath $exampleDeliveryRoot -Force -File -Recurse | Sort-Object FullName | ForEach-Object {
        '{0}|{1}' -f $_.FullName, (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    })
    $deliveryHashChanges = @(Compare-Object -ReferenceObject $deliveryBeforeHashes -DifferenceObject $deliveryAfterHashes)
    $deliveryConflictText = [string]::Join("`n", $deliveryConflictOutput)
    if ($deliveryConflictExit -eq 0 -or $deliveryHashChanges.Count -ne 0 -or $deliveryConflictText -notmatch 'absent or empty') {
        $failures.Add('Delivery builder conflict test did not prove zero writes.')
    }
}

$dryRunDestination = Join-Path $packageRoot 'examples\dry-run-target'
if (Test-Path -LiteralPath $dryRunDestination) {
    $failures.Add('Dry-run destination unexpectedly exists before initialization test.')
}
else {
    $dryRunOutput = & $initializer -Destination $dryRunDestination -WhatIf
    $dryRunSucceeded = $?
    if (-not $dryRunSucceeded -or (Test-Path -LiteralPath $dryRunDestination)) {
        $failures.Add('Initializer dry run did not complete without writes.')
    }
}

$beforeHashes = @(Get-ChildItem -LiteralPath $exampleRoot -Force -File -Recurse | Sort-Object FullName | ForEach-Object {
    '{0}|{1}' -f $_.FullName, (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
})
$oldPreference = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$conflictOutput = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $initializer -Destination $exampleRoot 2>&1
$conflictExit = $LASTEXITCODE
$ErrorActionPreference = $oldPreference
$afterHashes = @(Get-ChildItem -LiteralPath $exampleRoot -Force -File -Recurse | Sort-Object FullName | ForEach-Object {
    '{0}|{1}' -f $_.FullName, (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
})
$hashChanges = @(Compare-Object -ReferenceObject $beforeHashes -DifferenceObject $afterHashes)
$conflictText = [string]::Join("`n", $conflictOutput)
if ($conflictExit -eq 0 -or $hashChanges.Count -ne 0 -or $conflictText -notmatch 'no files were written') {
    $failures.Add('Initializer conflict test did not prove zero writes.')
}

if ($failures.Count -gt 0) {
    Write-Output ("DELIVERY_TEST_FAILED errors={0}" -f $failures.Count)
    foreach ($failure in $failures) {
        Write-Output ("ERROR: " + $failure)
    }
    exit 1
}

Write-Output ("TEMPLATE={0}" -f $templateStatus)
Write-Output ("EXAMPLE={0}" -f $exampleStatus)
Write-Output 'INIT_DRY_RUN=PASS'
Write-Output 'CONFLICT_ZERO_WRITE=PASS'
Write-Output 'DELIVERY_DRY_RUN=PASS'
Write-Output 'DELIVERY_CONFLICT_ZERO_WRITE=PASS'
Write-Output 'CLEAN_DELIVERY=PASS'
Write-Output 'UTF8=PASS'
Write-Output 'LINKS=PASS'
Write-Output 'LOCAL_PATHS=PASS'
Write-Output 'SECRETS=PASS'
Write-Output ("FILES={0}" -f $allFiles.Count)
Write-Output 'DELIVERY_TEST_PASS'
exit 0
