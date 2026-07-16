[CmdletBinding()]
param(
    [string]$ProjectRoot = ''
)

$ErrorActionPreference = 'Stop'
$packageRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($ProjectRoot)) {
    $ProjectRoot = Join-Path $packageRoot 'template'
}
$root = [System.IO.Path]::GetFullPath($ProjectRoot)
$errors = [System.Collections.Generic.List[string]]::new()

if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    throw "Project root does not exist or is not a directory: $root"
}

$generalRulesFile = [System.Text.Encoding]::UTF8.GetString(
    [System.Convert]::FromBase64String('QWdlbnTpobnnm67pgJrnlKjop4TliJnmqKHmnb8ubWQ=')
)

$requiredFiles = @(
    'README.md',
    'START-HERE.md',
    'AGENTS.md',
    $generalRulesFile,
    '.gitignore',
    '.env.example',
    '_loop/PROJECT-CONTRACT.md',
    '_loop/CONTEXT-MANIFEST.md',
    '_loop/WORKFLOW.md',
    '_loop/LOOP-STATE.md',
    '_loop/EVALUATION.md',
    '_loop/BUDGET.md',
    '_loop/DELIVERY.md',
    '_loop/DELIVERY-MANIFEST.txt',
    '_loop/tasks/TASK-TEMPLATE.md',
    '_loop/evidence/README.md',
    '_loop/decisions/README.md',
    'scripts/Build-DeliveryPackage.ps1'
)

$requiredHeadings = [ordered]@{
    'README.md'                       = '# '
    'START-HERE.md'                   = '# START HERE'
    'AGENTS.md'                       = '# Project Agent Rules'
    '_loop/PROJECT-CONTRACT.md'       = '# Project Contract'
    '_loop/CONTEXT-MANIFEST.md'       = '# Context Manifest'
    '_loop/WORKFLOW.md'               = '# Workflow and State Machine'
    '_loop/LOOP-STATE.md'             = '# Loop State'
    '_loop/EVALUATION.md'             = '# Evaluation Plan and Evidence Matrix'
    '_loop/BUDGET.md'                 = '# Budget, Circuit Breakers, and Escalation'
    '_loop/DELIVERY.md'               = '# Delivery Boundary'
    '_loop/tasks/TASK-TEMPLATE.md'    = '# Task:'
    '_loop/evidence/README.md'        = '# Evidence Records'
    '_loop/decisions/README.md'       = '# Decision Records'
}
$requiredHeadings[$generalRulesFile] = '# Agent '

$resolvedFiles = [ordered]@{}
foreach ($relativePath in $requiredFiles) {
    $nativeRelative = $relativePath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    $fullPath = Join-Path $root $nativeRelative
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        $errors.Add("Missing required file: $relativePath")
    }
    else {
        $resolvedFiles[$relativePath] = $fullPath
    }
}

foreach ($entry in $requiredHeadings.GetEnumerator()) {
    if (-not $resolvedFiles.Contains($entry.Key)) {
        continue
    }
    $content = Get-Content -LiteralPath $resolvedFiles[$entry.Key] -Raw -Encoding UTF8
    if (-not $content.Contains($entry.Value)) {
        $errors.Add("Missing required heading '$($entry.Value)' in $($entry.Key)")
    }
}

$rootPrefix = $root.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
$markdownFiles = @(Get-ChildItem -LiteralPath $root -File -Recurse | Where-Object { $_.Extension -eq '.md' })
foreach ($markdownFile in $markdownFiles) {
    $relativeMarkdownPath = $markdownFile.FullName.Substring($rootPrefix.Length).Replace('\', '/')
    $content = Get-Content -LiteralPath $markdownFile.FullName -Raw -Encoding UTF8
    if ([regex]::IsMatch($content, '(?im)\b(TODO|TBD|FIXME)\b')) {
        $errors.Add("Unresolved implementation marker found in $relativeMarkdownPath")
    }
    $matches = [regex]::Matches($content, '\]\(([^)]+)\)')
    foreach ($match in $matches) {
        $target = $match.Groups[1].Value.Trim().Trim('<', '>')
        if (
            $target.StartsWith('#') -or
            $target.StartsWith('http://') -or
            $target.StartsWith('https://') -or
            $target.StartsWith('mailto:')
        ) {
            continue
        }

        $pathPart = $target.Split('#')[0]
        if ([string]::IsNullOrWhiteSpace($pathPart)) {
            continue
        }

        $nativeTarget = $pathPart.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
        $candidate = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $markdownFile.FullName) $nativeTarget))
        if (-not (Test-Path -LiteralPath $candidate)) {
            $errors.Add("Broken relative link in ${relativeMarkdownPath}: $target")
        }
    }
}

$contractPath = Join-Path $root '_loop\PROJECT-CONTRACT.md'
$statePath = Join-Path $root '_loop\LOOP-STATE.md'
$evaluationPath = Join-Path $root '_loop\EVALUATION.md'
$deliveryManifestPath = Join-Path $root '_loop\DELIVERY-MANIFEST.txt'

$contractContent = if (Test-Path -LiteralPath $contractPath) { Get-Content -LiteralPath $contractPath -Raw -Encoding UTF8 } else { '' }
$stateContent = if (Test-Path -LiteralPath $statePath) { Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 } else { '' }
$evaluationContent = if (Test-Path -LiteralPath $evaluationPath) { Get-Content -LiteralPath $evaluationPath -Raw -Encoding UTF8 } else { '' }

$stateMatch = [regex]::Match($stateContent, '(?m)^project_state:\s*([A-Z_]+)\s*$')
$loopMatch = [regex]::Match($stateContent, '(?m)^loop_mode:\s*([A-Z_]+)\s*$')
$contractLoopMatch = [regex]::Match($contractContent, '(?m)^loop_mode:\s*([A-Z_]+)\s*$')
$evaluationMatch = [regex]::Match($evaluationContent, '(?m)^evaluation_status:\s*([A-Z_]+)\s*$')
$contractMatch = [regex]::Match($contractContent, '(?m)^contract_status:\s*([A-Z_]+)\s*$')
$deliveryRootMatch = [regex]::Match($contractContent, '(?m)^delivery_root:\s*"([^"]+)"\s*$')
$deliveryVerifyMatch = [regex]::Match($contractContent, '(?m)^delivery_verify_command:\s*"([^"]+)"\s*$')

if (-not $stateMatch.Success) { $errors.Add('LOOP-STATE.md is missing project_state.') }
if (-not $loopMatch.Success) { $errors.Add('LOOP-STATE.md is missing loop_mode.') }
if (-not $contractLoopMatch.Success) { $errors.Add('PROJECT-CONTRACT.md is missing loop_mode.') }
if (-not $evaluationMatch.Success) { $errors.Add('EVALUATION.md is missing evaluation_status.') }
if (-not $contractMatch.Success) { $errors.Add('PROJECT-CONTRACT.md is missing contract_status.') }
if (-not $deliveryRootMatch.Success) { $errors.Add('PROJECT-CONTRACT.md is missing delivery_root.') }
if (-not $deliveryVerifyMatch.Success) { $errors.Add('PROJECT-CONTRACT.md is missing delivery_verify_command.') }

$legalStates = @('INTAKE', 'PLANNED', 'EXECUTING', 'VERIFYING', 'COMPLETE', 'WAITING_APPROVAL', 'BLOCKED', 'BUDGET_EXHAUSTED')
$legalLoops = @('TURN', 'GOAL', 'TIME', 'PROACTIVE')
$legalEvaluation = @('NOT_READY', 'READY', 'RUNNING', 'PASSED', 'FAILED')
$legalContract = @('DRAFT', 'ACTIVE', 'COMPLETE')

if ($stateMatch.Success -and $stateMatch.Groups[1].Value -notin $legalStates) {
    $errors.Add("Illegal project_state: $($stateMatch.Groups[1].Value)")
}
if ($loopMatch.Success -and $loopMatch.Groups[1].Value -notin $legalLoops) {
    $errors.Add("Illegal loop_mode: $($loopMatch.Groups[1].Value)")
}
if ($contractLoopMatch.Success -and $contractLoopMatch.Groups[1].Value -notin $legalLoops) {
    $errors.Add("Illegal contract loop_mode: $($contractLoopMatch.Groups[1].Value)")
}
if ($loopMatch.Success -and $contractLoopMatch.Success -and $loopMatch.Groups[1].Value -ne $contractLoopMatch.Groups[1].Value) {
    $errors.Add("Loop mode mismatch: state=$($loopMatch.Groups[1].Value), contract=$($contractLoopMatch.Groups[1].Value)")
}
if ($evaluationMatch.Success -and $evaluationMatch.Groups[1].Value -notin $legalEvaluation) {
    $errors.Add("Illegal evaluation_status: $($evaluationMatch.Groups[1].Value)")
}
if ($contractMatch.Success -and $contractMatch.Groups[1].Value -notin $legalContract) {
    $errors.Add("Illegal contract_status: $($contractMatch.Groups[1].Value)")
}

$configurableFiles = @(
    'README.md',
    '_loop/PROJECT-CONTRACT.md',
    '_loop/CONTEXT-MANIFEST.md',
    '_loop/LOOP-STATE.md',
    '_loop/EVALUATION.md',
    '_loop/BUDGET.md',
    '_loop/DELIVERY.md'
)

$requiredPlaceholderCount = 0
foreach ($relativePath in $configurableFiles) {
    if (-not $resolvedFiles.Contains($relativePath)) {
        continue
    }
    $content = Get-Content -LiteralPath $resolvedFiles[$relativePath] -Raw -Encoding UTF8
    $requiredPlaceholderCount += [regex]::Matches($content, '\{\{REQUIRED:').Count
    if ([regex]::IsMatch($content, '(?im)\b(TODO|TBD|FIXME)\b')) {
        $errors.Add("Unresolved implementation marker found in $relativePath")
    }
}

$projectState = if ($stateMatch.Success) { $stateMatch.Groups[1].Value } else { 'UNKNOWN' }
$evaluationStatus = if ($evaluationMatch.Success) { $evaluationMatch.Groups[1].Value } else { 'UNKNOWN' }
$contractStatus = if ($contractMatch.Success) { $contractMatch.Groups[1].Value } else { 'UNKNOWN' }

$contractAcceptanceIds = @($contractContent -split "`r?`n" | Where-Object { $_ -match '^\|\s*(AC-[^|\s]+)\s*\|' } | ForEach-Object { [regex]::Match($_, '^\|\s*(AC-[^|\s]+)\s*\|').Groups[1].Value } | Sort-Object -Unique)
$evaluationAcceptanceIds = @($evaluationContent -split "`r?`n" | Where-Object { $_ -match '^\|\s*(AC-[^|\s]+)\s*\|' } | ForEach-Object { [regex]::Match($_, '^\|\s*(AC-[^|\s]+)\s*\|').Groups[1].Value } | Sort-Object -Unique)
$acceptanceDiff = @(Compare-Object -ReferenceObject $contractAcceptanceIds -DifferenceObject $evaluationAcceptanceIds)
if ($acceptanceDiff.Count -gt 0) {
    $errors.Add('Acceptance IDs differ between PROJECT-CONTRACT.md and EVALUATION.md.')
}

$deliveryManifestContent = if (Test-Path -LiteralPath $deliveryManifestPath -PathType Leaf) {
    Get-Content -LiteralPath $deliveryManifestPath -Raw -Encoding UTF8
}
else {
    ''
}

if ($projectState -eq 'COMPLETE') {
    if ($requiredPlaceholderCount -gt 0) {
        $errors.Add("COMPLETE project still has $requiredPlaceholderCount required configuration placeholder(s).")
    }
    if ($evaluationStatus -ne 'PASSED') {
        $errors.Add("COMPLETE project requires evaluation_status PASSED, found $evaluationStatus.")
    }
    if ($contractStatus -ne 'COMPLETE') {
        $errors.Add("COMPLETE project requires contract_status COMPLETE, found $contractStatus.")
    }
    if ('AC-DELIVERY' -notin $contractAcceptanceIds -or 'AC-DELIVERY' -notin $evaluationAcceptanceIds) {
        $errors.Add('COMPLETE project requires AC-DELIVERY in contract and evaluation.')
    }
    if ($deliveryManifestContent.Contains('__CONFIGURE_DELIVERY_ALLOWLIST__')) {
        $errors.Add('COMPLETE project has an unconfigured delivery manifest.')
    }

    $acceptanceRows = @($evaluationContent -split "`r?`n" | Where-Object { $_ -match '^\|\s*AC-[^|]+\|' })
    if ($acceptanceRows.Count -eq 0) {
        $errors.Add('COMPLETE project has no acceptance rows in EVALUATION.md.')
    }
    foreach ($row in $acceptanceRows) {
        if ($row -notmatch '\|\s*PASS\s*\|') {
            $errors.Add("Acceptance row is not PASS: $row")
        }
    }
    if ($evaluationContent -match '(?m)^- \[ \] ') {
        $errors.Add('COMPLETE project has unchecked final-audit items.')
    }

    $evidenceDirectory = Join-Path $root '_loop\evidence'
    $evidenceFiles = @(Get-ChildItem -LiteralPath $evidenceDirectory -File | Where-Object { $_.Name -ne 'README.md' })
    if ($evidenceFiles.Count -eq 0) {
        $errors.Add('COMPLETE project has no evidence record file.')
    }

    $evidenceReferences = @([regex]::Matches($evaluationContent, '`(evidence/[^`]+)`') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    foreach ($evidenceReference in $evidenceReferences) {
        $nativeEvidenceReference = $evidenceReference.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
        $evidencePath = Join-Path (Split-Path -Parent $evaluationPath) $nativeEvidenceReference
        if (-not (Test-Path -LiteralPath $evidencePath -PathType Leaf)) {
            $errors.Add("Referenced evidence file is missing: $evidenceReference")
        }
    }

    if ($deliveryRootMatch.Success) {
        $deliveryRootValue = $deliveryRootMatch.Groups[1].Value.Trim()
        $deliveryRoot = if ([System.IO.Path]::IsPathRooted($deliveryRootValue)) {
            [System.IO.Path]::GetFullPath($deliveryRootValue)
        }
        else {
            [System.IO.Path]::GetFullPath((Join-Path $root $deliveryRootValue))
        }

        if ($deliveryRoot.Equals($root, [System.StringComparison]::OrdinalIgnoreCase)) {
            $errors.Add('Delivery root must be separate from the source workspace.')
        }
        elseif (-not (Test-Path -LiteralPath $deliveryRoot -PathType Container)) {
            $errors.Add("Delivery root does not exist: $deliveryRootValue")
        }
        else {
            if (-not (Test-Path -LiteralPath (Join-Path $deliveryRoot 'README.md') -PathType Leaf)) {
                $errors.Add('Delivery root is missing README.md.')
            }

            $deliveryFiles = @(Get-ChildItem -LiteralPath $deliveryRoot -Force -File -Recurse)
            $deliveryDirectories = @(Get-ChildItem -LiteralPath $deliveryRoot -Force -Directory -Recurse)
            $deliveryRootPrefix = $deliveryRoot.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
            $forbiddenDeliveryTop = @('_loop', '.git', '.venv', 'venv', 'node_modules', 'logs', 'artifacts')
            $forbiddenDeliveryExtensions = @('.pyc', '.pyo', '.log', '.db', '.sqlite', '.sqlite3')
            $deliveryTextExtensions = @(
                '.md', '.txt', '.json', '.yaml', '.yml', '.toml', '.ini', '.cfg', '.conf',
                '.py', '.js', '.ts', '.tsx', '.jsx', '.html', '.css', '.scss', '.ps1', '.sh',
                '.bat', '.cmd', '.csv', '.xml', '.example'
            )
            $deliverySecretPatterns = @(
                'sk-[A-Za-z0-9_-]{20,}',
                'AKIA[0-9A-Z]{16}',
                'xox[baprs]-[A-Za-z0-9-]{10,}',
                '-----BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY-----',
                '(?i)(api[_-]?key|access[_-]?token|password)\s*[:=]\s*["''][^"'']{8,}["'']'
            )
            $deliveryLocalPathPattern = '(?i)([A-Z]:\\Users\\[^\\\r\n]+|/Users/[^/\s]+|/home/[^/\s]+)'

            $rootPrefix = $root.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
            $manifestEntries = @($deliveryManifestContent -split "`r?`n" | ForEach-Object {
                $_.Trim()
            } | Where-Object {
                -not [string]::IsNullOrWhiteSpace($_) -and -not $_.StartsWith('#')
            })
            $expectedDeliveryFiles = [ordered]@{}
            foreach ($manifestEntry in $manifestEntries) {
                $manifestPath = [System.IO.Path]::GetFullPath((Join-Path $root $manifestEntry))
                if (-not $manifestPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $errors.Add("Delivery manifest entry resolves outside the source workspace: $manifestEntry")
                    continue
                }
                if (-not (Test-Path -LiteralPath $manifestPath)) {
                    $errors.Add("Delivery manifest entry is missing: $manifestEntry")
                    continue
                }
                $manifestItem = Get-Item -LiteralPath $manifestPath -Force
                $manifestFiles = if ($manifestItem.PSIsContainer) {
                    @(Get-ChildItem -LiteralPath $manifestPath -Force -File -Recurse)
                }
                else {
                    @($manifestItem)
                }
                foreach ($manifestFile in $manifestFiles) {
                    $manifestRelative = $manifestFile.FullName.Substring($rootPrefix.Length).Replace('/', '\')
                    $manifestSegments = @($manifestRelative.Split('\'))
                    $manifestName = $manifestFile.Name
                    $manifestExtension = $manifestFile.Extension.ToLowerInvariant()
                    $skipManifestFile = $false

                    if ($manifestSegments[0] -in $forbiddenDeliveryTop) { $skipManifestFile = $true }
                    if ($manifestRelative -in @('START-HERE.md', 'AGENTS.md', $generalRulesFile, 'scripts\Build-DeliveryPackage.ps1')) { $skipManifestFile = $true }
                    if ($manifestRelative.StartsWith('docs\superpowers\', [System.StringComparison]::OrdinalIgnoreCase)) { $skipManifestFile = $true }
                    if ($manifestSegments -contains '__pycache__' -or $manifestSegments -contains '.pytest_cache' -or $manifestSegments -contains '.mypy_cache' -or $manifestSegments -contains '.ruff_cache') { $skipManifestFile = $true }
                    if ($manifestName -eq '.env' -or ($manifestName.StartsWith('.env.') -and $manifestName -ne '.env.example')) { $skipManifestFile = $true }
                    if ($manifestName -in @('.DS_Store', 'Thumbs.db')) { $skipManifestFile = $true }
                    if ($manifestExtension -in $forbiddenDeliveryExtensions) { $skipManifestFile = $true }
                    if ($skipManifestFile) { continue }

                    $expectedDeliveryFiles[$manifestRelative.ToLowerInvariant()] = $manifestFile.FullName
                }
            }

            $actualDeliveryFiles = [ordered]@{}
            foreach ($deliveryFile in $deliveryFiles) {
                $deliveryRelative = $deliveryFile.FullName.Substring($deliveryRootPrefix.Length).Replace('/', '\')
                $actualDeliveryFiles[$deliveryRelative.ToLowerInvariant()] = $deliveryFile.FullName
            }
            foreach ($expectedKey in $expectedDeliveryFiles.Keys) {
                if (-not $actualDeliveryFiles.Contains($expectedKey)) {
                    $errors.Add("Delivery is missing an allowlisted file: $expectedKey")
                    continue
                }
                $sourceHash = (Get-FileHash -LiteralPath $expectedDeliveryFiles[$expectedKey] -Algorithm SHA256).Hash
                $deliveryHash = (Get-FileHash -LiteralPath $actualDeliveryFiles[$expectedKey] -Algorithm SHA256).Hash
                if ($sourceHash -ne $deliveryHash) {
                    $errors.Add("Delivery file differs from its allowlisted source: $expectedKey")
                }
            }
            foreach ($actualKey in $actualDeliveryFiles.Keys) {
                if (-not $expectedDeliveryFiles.Contains($actualKey)) {
                    $errors.Add("Delivery contains a file outside the allowlist: $actualKey")
                }
            }

            foreach ($deliveryDirectory in $deliveryDirectories) {
                if (($deliveryDirectory.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                    $errors.Add("Delivery contains a linked directory: $($deliveryDirectory.FullName)")
                }
            }

            foreach ($deliveryFile in $deliveryFiles) {
                if (($deliveryFile.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                    $errors.Add("Delivery contains a link or reparse point: $($deliveryFile.FullName)")
                    continue
                }
                $deliveryRelative = $deliveryFile.FullName.Substring($deliveryRootPrefix.Length).Replace('/', '\')
                $deliverySegments = @($deliveryRelative.Split('\'))
                $deliveryName = $deliveryFile.Name
                $deliveryExtension = $deliveryFile.Extension.ToLowerInvariant()

                if ($deliverySegments[0] -in $forbiddenDeliveryTop) {
                    $errors.Add("Delivery contains forbidden top-level content: $deliveryRelative")
                }
                if ($deliveryRelative -in @('START-HERE.md', 'AGENTS.md', $generalRulesFile)) {
                    $errors.Add("Delivery contains Agent control content: $deliveryRelative")
                }
                if ($deliverySegments -contains 'superpowers') {
                    $errors.Add("Delivery contains an internal workflow directory: $deliveryRelative")
                }
                if ($deliverySegments -contains '__pycache__' -or $deliverySegments -contains '.pytest_cache') {
                    $errors.Add("Delivery contains cache content: $deliveryRelative")
                }
                if ($deliveryName -eq '.env' -or ($deliveryName.StartsWith('.env.') -and $deliveryName -ne '.env.example')) {
                    $errors.Add("Delivery contains a real environment file: $deliveryRelative")
                }
                if ($deliveryExtension -in $forbiddenDeliveryExtensions) {
                    $errors.Add("Delivery contains generated or runtime data: $deliveryRelative")
                }

                if ($deliveryExtension -in $deliveryTextExtensions -or $deliveryName -eq '.env.example') {
                    try {
                        $deliveryContent = [System.IO.File]::ReadAllText(
                            $deliveryFile.FullName,
                            [System.Text.UTF8Encoding]::new($false, $true)
                        )
                        if ([regex]::IsMatch($deliveryContent, $deliveryLocalPathPattern)) {
                            $errors.Add("Delivery contains a source-machine path: $deliveryRelative")
                        }
                        foreach ($pattern in $deliverySecretPatterns) {
                            if ([regex]::IsMatch($deliveryContent, $pattern)) {
                                $errors.Add("Delivery contains a secret-like value: $deliveryRelative")
                                break
                            }
                        }
                    }
                    catch {
                        $errors.Add("Delivery text file is not strict UTF-8: $deliveryRelative")
                    }
                }
            }
        }
    }

    $taskDirectory = Join-Path $root '_loop\tasks'
    $taskFiles = @(Get-ChildItem -LiteralPath $taskDirectory -File | Where-Object { $_.Name -ne 'TASK-TEMPLATE.md' })
    if ($taskFiles.Count -eq 0) {
        $errors.Add('COMPLETE project has no instantiated task file.')
    }
}

if ($errors.Count -gt 0) {
    Write-Output ("VALIDATION_FAILED errors={0} root={1}" -f $errors.Count, $root)
    foreach ($validationError in $errors) {
        Write-Output ("ERROR: " + $validationError)
    }
    exit 1
}

if ($projectState -eq 'INTAKE' -and $requiredPlaceholderCount -gt 0) {
    Write-Output ("READY_TO_CONFIG placeholders={0} root={1}" -f $requiredPlaceholderCount, $root)
    exit 0
}

if ($projectState -eq 'COMPLETE') {
    Write-Output ("COMPLETE_VALIDATED root={0}" -f $root)
    exit 0
}

Write-Output ("STRUCTURE_VALID state={0} placeholders={1} root={2}" -f $projectState, $requiredPlaceholderCount, $root)
exit 0
