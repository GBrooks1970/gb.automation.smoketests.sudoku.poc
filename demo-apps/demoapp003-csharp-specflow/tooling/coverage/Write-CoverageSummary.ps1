param(
    [Parameter(Mandatory = $true)]
    [string]$CoverageDirectory,

    [ValidateRange(0, 100)]
    [double]$MinimumLinePercent = 0,

    [ValidateRange(0, 100)]
    [double]$MinimumBranchPercent = 0
)

$resolvedDirectory = Resolve-Path -LiteralPath $CoverageDirectory -ErrorAction Stop
$report = Get-ChildItem -LiteralPath $resolvedDirectory -Recurse -Filter 'coverage.cobertura.xml' |
    Sort-Object LastWriteTimeUtc |
    Select-Object -Last 1

if ($null -eq $report) {
    throw "No coverage.cobertura.xml report found under $resolvedDirectory"
}

if ($report.Length -eq 0) {
    throw "Empty coverage.cobertura.xml report: $($report.FullName)"
}

$rawContent = Get-Content -LiteralPath $report.FullName -Raw
if ([string]::IsNullOrWhiteSpace($rawContent)) {
    throw "Empty coverage.cobertura.xml report: $($report.FullName)"
}

[xml]$coverage = $rawContent
$summary = $coverage.DocumentElement
if ($null -eq $summary -or $summary.LocalName -ne 'coverage') {
    throw "Invalid Cobertura root element in $($report.FullName)"
}

foreach ($attr in @('lines-covered', 'lines-valid', 'branches-covered', 'branches-valid')) {
    $rawAttr = $summary.GetAttribute($attr)
    $parsedAttr = 0
    if ([string]::IsNullOrWhiteSpace($rawAttr) -or -not [int]::TryParse($rawAttr, [ref]$parsedAttr) -or $parsedAttr -lt 0) {
        throw "Missing or invalid Cobertura attribute '$attr' in $($report.FullName)"
    }
}

$linesCovered = [int]$summary.GetAttribute('lines-covered')
$linesValid = [int]$summary.GetAttribute('lines-valid')
$branchesCovered = [int]$summary.GetAttribute('branches-covered')
$branchesValid = [int]$summary.GetAttribute('branches-valid')

if ($linesValid -le 0) {
    throw "Cobertura report has zero valid lines in $($report.FullName)"
}

$linePercent = 100 * $linesCovered / $linesValid
$branchPercent = if ($branchesValid -eq 0) { 0 } else { 100 * $branchesCovered / $branchesValid }

Write-Output 'DEMOAPP003 component coverage policy'
Write-Output ("Lines: {0}/{1} ({2:F2}%)" -f $linesCovered, $linesValid, $linePercent)
Write-Output ("Branches: {0}/{1} ({2:F2}%)" -f $branchesCovered, $branchesValid, $branchPercent)
Write-Output ("Cobertura: {0}" -f $report.FullName)

if ($linePercent -lt $MinimumLinePercent) {
    throw ("Line coverage {0:F2}% is below the required {1:F2}% floor" -f $linePercent, $MinimumLinePercent)
}

if ($branchPercent -lt $MinimumBranchPercent) {
    throw ("Branch coverage {0:F2}% is below the required {1:F2}% floor" -f $branchPercent, $MinimumBranchPercent)
}

Write-Output ("Coverage floors satisfied: lines >= {0:F2}%, branches >= {1:F2}%" -f $MinimumLinePercent, $MinimumBranchPercent)
